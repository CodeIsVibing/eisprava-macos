// eisprava-card-watcher
// Tiny background agent (LaunchAgent rs.eisprava.card-watcher).
// Opens "eIsprava" and brings it to the front when a card is inserted, also when the
// app already runs in the background, so people see right away that the card is being read.
// KVO on smart card slots, plus a 2 s check of the real slot state: a slot object can stop
// reporting changes after hours (the app has the same watchdog in CardMonitor). Turned off in Settings.
import AppKit
import CryptoTokenKit

// The helper lives in <App>.app/Contents/Helpers/
let appURL = URL(fileURLWithPath: CommandLine.arguments[0]).resolvingSymlinksInPath()
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

final class Watcher {
    private let manager = TKSmartCardSlotManager.default
    private var namesObs: NSKeyValueObservation?
    private var slotObs: [String: NSKeyValueObservation] = [:]
    private var lastState: [String: TKSmartCardSlot.State] = [:]

    func start() {
        guard let manager else { FileHandle.standardError.write(Data("no smart card access\n".utf8)); exit(1) }
        namesObs = manager.observe(\.slotNames, options: [.initial, .new]) { [weak self] m, _ in
            DispatchQueue.main.async { self?.sync(m.slotNames) }
        }
        Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in self?.check() }
    }

    /// Reads each slot fresh; a state the KVO missed is handled here and the fresh slot is observed instead.
    private func check() {
        guard let manager else { return }
        for name in manager.slotNames where slotObs[name] != nil {
            manager.getSlot(withName: name) { [weak self] slot in
                guard let slot else { return }
                let state = slot.state
                DispatchQueue.main.async {
                    guard let self, self.slotObs[name] != nil, self.lastState[name] != state else { return }
                    self.observe(name, slot)
                    self.changed(name, state)
                }
            }
        }
    }

    private func sync(_ names: [String]) {
        for gone in Set(slotObs.keys).subtracting(names) { slotObs[gone] = nil; lastState[gone] = nil }
        for name in names where slotObs[name] == nil {
            manager?.getSlot(withName: name) { [weak self] slot in
                guard let slot else { return }
                DispatchQueue.main.async { self?.watch(name, slot) }
            }
        }
    }

    private func watch(_ name: String, _ slot: TKSmartCardSlot) {
        lastState[name] = slot.state  // a card already inside at login does not open the app
        observe(name, slot)
    }

    private func observe(_ name: String, _ slot: TKSmartCardSlot) {
        slotObs[name] = slot.observe(\.state, options: [.new]) { [weak self] s, _ in
            let state = s.state
            DispatchQueue.main.async { self?.changed(name, state) }
        }
    }

    private func changed(_ name: String, _ state: TKSmartCardSlot.State) {
        let before = lastState[name]
        lastState[name] = state
        // muteCard too: the app then shows that the card cannot be read (often inserted the wrong way)
        guard state == .validCard || state == .probing || state == .muteCard, before == .empty || before == .missing else { return }
        // A running app gets a reopen event: SwiftUI shows its window again if it was closed.
        let cfg = NSWorkspace.OpenConfiguration()
        cfg.activates = true
        NSWorkspace.shared.openApplication(at: appURL, configuration: cfg)
    }
}

let watcher = Watcher()
watcher.start()
RunLoop.main.run()
