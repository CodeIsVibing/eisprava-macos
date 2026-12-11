import AppKit
import SwiftUI
import WebKit

// MARK: - MUP appointment for a new ID card or passport (eUprava eZakazivanje)

/// eUprava service 00005, "eZakazivanje termina za ličnu kartu i/ili pasoš". The official pages run
/// unseen (`HiddenPage`); the person sees only the app's screens. Login is the ID card in the reader:
/// the page asks for a client certificate and gets the one the app's card driver publishes, the PIN goes
/// through the driver. The flow was mapped with `--record-flow` (ROADMAP, "zakazivanje").
enum Booking {
    static let service = URL(string: "https://euprava.gov.rs/usluge/00005?isNew=True")!
    static let home = URL(string: "https://euprava.gov.rs/")!

    /// The three choices of the service, as the page writes them (Cyrillic, accusative).
    enum Document: String, Codable, CaseIterable, Identifiable {
        case id = "Личну карту", passport = "Пасош", both = "Личну карту и пасош"
        var id: String { rawValue }
        var title: String {
            switch self { case .id: "Lična karta"; case .passport: "Pasoš"; case .both: "Oba" }
        }
    }

    struct Person: Codable, Identifiable, Hashable {
        var id = UUID()
        var name: String
        var jmbg: String
        var document: Document = .id
        var included = true
    }

    struct Station: Identifiable, Hashable {
        let key: String
        let name: String
        var id: String { key }
    }

    struct Slot: Identifiable, Hashable {
        let day: Date
        let start: String   // HH:mm
        let end: String
        var id: String { "\(day.timeIntervalSince1970)-\(start)" }
        var label: String { "\(start)-\(end)" }
    }

    struct Day: Identifiable, Hashable {
        let date: Date
        let slots: [Slot]   // free ones only; empty means the day is full
        var id: Date { date }
    }

    /// Weeks start on Monday, whatever the Mac's region says. The time zone stays the Mac's own:
    /// eUprava's dates carry no zone and are read as local midnight.
    static let calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        return c
    }()

    static func monday(of d: Date) -> Date {
        calendar.dateInterval(of: .weekOfYear, for: d)?.start ?? calendar.startOfDay(for: d)
    }

    /// Monday to Friday of the week that starts on `monday`.
    static func workdays(from monday: Date) -> [Date] {
        (0..<5).compactMap { calendar.date(byAdding: .day, value: $0, to: monday) }
    }

    /// Search text in either script, with or without č, ć, š, ž, đ: "cacak", "Čačak" and "Чачак" all match.
    static func searchKey(_ s: String) -> String {
        Script.latin(s).lowercased().replacingOccurrences(of: "đ", with: "dj")
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "sr_Latn_RS"))
    }

    /// JMBG check digit (mod 11, as the register computes it).
    static func validJMBG(_ s: String) -> Bool {
        let d = s.compactMap(\.wholeNumberValue)
        guard s.count == 13, d.count == 13 else { return false }
        let w = [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]
        var k = 11 - (zip(d.prefix(12), w).map(*).reduce(0, +) % 11)
        if k > 9 { k = 0 }
        return k == d[12]
    }

    // MARK: Parsing what the service answers

    /// `GetSchedulingPoliceStations`: `smoValue` is JSON text, an array of {Key, Value}.
    static func stations(_ body: String) -> [Station] {
        guard let o = try? JSONSerialization.jsonObject(with: Data(body.utf8)) as? [String: Any],
              let inner = o["smoValue"] as? String,
              let list = try? JSONSerialization.jsonObject(with: Data(inner.utf8)) as? [[String: Any]] else { return [] }
        return list.compactMap {
            guard let k = $0["Key"].map({ "\($0)" }), let v = $0["Value"] as? String, !v.isEmpty else { return nil }
            return Station(key: k, name: v)
        }
    }

    /// `zakazivanje/api/Appointments?daySpan=…`: days with time slots.
    static func days(_ body: String) -> [Day] {
        guard let o = try? JSONSerialization.jsonObject(with: Data(body.utf8)) as? [String: Any],
              let days = o["days"] as? [[String: Any]] else { return [] }
        return days.compactMap { d in
            guard let ds = d["date"] as? String, let date = WebCheck.date(String(ds.prefix(19))) ?? WebCheck.date(String(ds.prefix(10))) else { return nil }
            let slots = (d["timeSlots"] as? [[String: Any]] ?? []).compactMap { s -> Slot? in
                guard s["isAvailable"] as? Bool == true, let a = s["startTime"] as? String, let b = s["endTime"] as? String else { return nil }
                return Slot(day: date, start: String(a.prefix(5)), end: String(b.prefix(5)))
            }
            return Day(date: date, slots: slots)
        }
    }

    /// `create-service-request`: problems the service found in the form, as text.
    static func validation(_ body: String) -> [String] {
        guard let o = try? JSONSerialization.jsonObject(with: Data(body.utf8)) as? [String: Any],
              let v = o["validation"] as? [String: Any], let details = v["details"] as? [Any] else { return [] }
        return details.map { d in
            if let s = d as? String { return s }
            if let m = d as? [String: Any] { return (m["message"] ?? m["Message"] ?? m["description"]).map { "\($0)" } ?? "\(m)" }
            return "\(d)"
        }
    }
}

// MARK: - Saved family members (free package)

@MainActor
final class BookingPeople: ObservableObject {
    static let shared = BookingPeople()
    @Published var people: [Booking.Person] { didSet { save() } }
    private static var file: URL { HistoryStore.dir.appendingPathComponent("zakazivanje-clanovi-porodice.json") }

    private init() {
        people = (try? Data(contentsOf: Self.file)).flatMap { try? JSONDecoder().decode([Booking.Person].self, from: $0) } ?? []
    }

    private func save() {
        guard !CommandLine.arguments.contains("--demo"), !CommandLine.arguments.contains("--self-test") else { return }
        try? FileManager.default.createDirectory(at: HistoryStore.dir, withIntermediateDirectories: true)
        guard let data = try? JSONEncoder().encode(people) else { return }
        try? data.write(to: Self.file, options: .atomic)
        try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: Self.file.path)
    }
}

// MARK: - The unseen session

@MainActor
private final class BookingMessages: NSObject, WKScriptMessageHandler {
    weak var session: BookingSession?
    func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let d = message.body as? [String: Any], let session else { return }
        session.xhr(method: d["method"] as? String ?? "", url: d["url"] as? String ?? "",
                    status: (d["status"] as? NSNumber)?.intValue ?? 0, body: d["body"] as? String ?? "")
    }
}

@MainActor
final class BookingSession: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate {
    enum Step: Equatable {
        case working(String)
        case form, calendar, review, done
        case failed(String)
    }

    let web: WKWebView
    @Published private(set) var step: Step = .working("Povezujem se sa eUpravom…")
    @Published private(set) var stations: [Booking.Station] = []
    /// Every day eUprava has answered for, by start of day; a day with no free slot is full.
    @Published private(set) var dayIndex: [Date: Booking.Day] = [:]
    @Published private(set) var weekStart = Booking.monday(of: Date())
    @Published private(set) var loadingDays = false
    /// Month the page's own calendar shows (year * 12 + month); its day buttons are clicked to reserve.
    private var pageMonth: Int?
    @Published var chosen: Booking.Slot?

    /// What the person chose, kept for the review and the result screens.
    private(set) var includeSelf = true
    private(set) var selfDocument = Booking.Document.id
    private(set) var members: [Booking.Person] = []
    private(set) var station: Booking.Station?
    private(set) var booked = false

    private var waiters: [Waiter] = []
    private var loggedIn = false
    private var loginStarted = false
    private var loginAttempts = 0
    private var serviceRequested = false
    private var serviceOpened = false
    private var task: Task<Void, Never>?
    /// Ends the abortable script call in flight: its page is gone.
    private var abortRun: ((String) -> Void)?
    /// Set while the draft is withdrawn: pages that load meanwhile are not driven.
    private var withdrawing = false
    private let dryRun: Bool
    private static let log = ProcessInfo.processInfo.environment["EIS_BOOKING_LOG"] != nil

    init(dryRun: Bool = false) {
        self.dryRun = dryRun
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()   // the login lives only as long as this session
        let messages = BookingMessages()
        config.userContentController.add(messages, name: "booking")
        config.userContentController.addUserScript(WKUserScript(source: BookingScript.source, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        // The page is never on screen: by default WebKit suspends such a page after a few seconds,
        // which froze the login while the person was typing the PIN.
        if #available(macOS 14.0, *) { config.preferences.inactiveSchedulingPolicy = .none }
        web = WKWebView(frame: NSRect(x: 0, y: 0, width: 1280, height: 1000), configuration: config)
        super.init()
        messages.session = self
        web.navigationDelegate = self
        web.uiDelegate = self
        if ProcessInfo.processInfo.environment["EIS_BOOKING_SHOW"] != nil { Self.showForDebugging(web) }
        web.load(URLRequest(url: Booking.home))
        armLoginTimer()
    }

    /// Restarted when the PIN is asked for, so typing it never counts against the login.
    private func armLoginTimer() {
        task?.cancel()
        task = Task { [weak self] in
            try? await Task.sleep(for: .seconds(120))
            guard let self, !Task.isCancelled, !self.loggedIn, case .working = self.step else { return }
            self.fail("Prijava na eUpravu nije uspela na vreme. Proverite da li je lična karta u čitaču i pokušajte ponovo.")
        }
    }

    /// Screenshots (--demo --show-booking=form|calendar|review|done): invented data, eUprava is never opened.
    init(demo: String) {
        dryRun = false
        web = WKWebView(frame: .zero)
        super.init()
        stations = ["Policijska stanica Novi Beograd", "Policijska stanica Zemun", "Policijska stanica Voždovac", "Policijska uprava Novi Sad", "Policijska uprava Niš"]
            .enumerated().map { Booking.Station(key: "\($0.offset + 1)", name: $0.element) }
        let cal = Booking.calendar
        weekStart = Booking.monday(of: cal.date(byAdding: .day, value: 14, to: Date())!)
        let week = Booking.workdays(from: weekStart).enumerated().map { i, d in
            let times = i == 2 ? [] : ["08:00", "08:30", "09:30", "10:00", "11:30", "13:00", "14:30"].dropFirst(i % 3)
            return Booking.Day(date: d, slots: times.map { t in
                let h = Int(t.prefix(2))!, m = Int(t.suffix(2))!
                let e = m == 30 ? String(format: "%02d:00", h + 1) : String(format: "%02d:30", h)
                return Booking.Slot(day: d, start: t, end: e)
            })
        }
        for d in week { dayIndex[cal.startOfDay(for: d.date)] = d }
        station = stations[1]
        members = [Booking.Person(name: "Ana Petrović", jmbg: "0101015710009", document: .passport)]
        chosen = week[0].slots[1]
        switch demo {
        case "calendar": step = .calendar
        case "review": step = .review
        case "done": step = .done; booked = true
        default: step = .form
        }
    }

    private static func showForDebugging(_ web: WKWebView) {
        let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1280, height: 1000), styleMask: [.titled, .resizable, .closable], backing: .buffered, defer: false)
        w.title = "eZakazivanje (EIS_BOOKING_SHOW)"
        w.isReleasedWhenClosed = false
        w.contentView = web
        w.makeKeyAndOrderFront(nil)
    }

    private let started = Date()
    private func trace(_ s: String) {
        guard Self.log else { return }
        FileHandle.standardError.write(Data(String(format: "booking %5.1fs: %@\n", Date().timeIntervalSince(started), s).utf8))
    }

    // MARK: Page driving

    /// Runs one helper of `BookingScript` in the page and returns its answer as text.
    /// A page that navigates away mid-call (the service form signs in by itself) can leave the call without
    /// any answer: after `timeout` seconds it counts as "error", so the step is retried on the new page.
    /// `abortable`: a page that loads meanwhile ends the call at once (see `abortRun`).
    private func run(_ js: String, _ args: [String: Any] = [:], timeout: Double = 90, abortable: Bool = false) async -> String {
        final class Once { var done = false }
        let once = Once()
        return await withCheckedContinuation { (c: CheckedContinuation<String, Never>) in
            let finish = { (r: String) in
                guard !once.done else { return }
                once.done = true
                c.resume(returning: r)
            }
            if abortable { abortRun = finish }
            web.callAsyncJavaScript(js, arguments: args, in: nil, in: .page) { [weak self] result in
                switch result {
                case .success(let v): finish((v as? String) ?? "\(v)")
                case .failure(let e): self?.trace("js error \(e.localizedDescription)"); finish("error")
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + timeout) { [weak self] in
                if !once.done { self?.trace("js timeout") }
                finish("error")
            }
        }
    }

    /// An XHR answer the session waits for. Registered before the click that causes it, so it is never missed.
    private final class Waiter {
        let match: (String, String) -> Bool
        var result: (Int, String)?
        var cont: CheckedContinuation<(Int, String), Never>?
        init(_ match: @escaping (String, String) -> Bool) { self.match = match }
    }

    private func expect(_ match: @escaping (String, String) -> Bool) -> Waiter {
        let w = Waiter(match)
        waiters.append(w)
        return w
    }

    /// The answer, or status 0 after the timeout.
    private func wait(_ w: Waiter, timeout: Double = 30) async -> (Int, String) {
        if let r = w.result { return r }
        return await withCheckedContinuation { c in
            w.cont = c
            Task { [weak self] in
                try? await Task.sleep(for: .seconds(timeout))
                self?.resolve(w, (0, ""))
            }
        }
    }

    private func resolve(_ w: Waiter, _ r: (Int, String)) {
        guard w.result == nil else { return }
        w.result = r
        waiters.removeAll { $0 === w }
        w.cont?.resume(returning: r)
        w.cont = nil
    }

    fileprivate func xhr(method: String, url: String, status: Int, body: String) {
        trace("\(method) \(status) \(URLComponents(string: url)?.path ?? "")")
        if url.contains("GetSchedulingPoliceStations"), stations.isEmpty {
            stations = Booking.stations(body)
        }
        if url.contains("/zakazivanje/api/Appointments"), method == "GET" {
            for d in Booking.days(body) { dayIndex[Booking.calendar.startOfDay(for: d.date)] = d }
        }
        for w in waiters where w.match(method, url) { resolve(w, (status, body)) }
    }

    // MARK: Navigation: login and opening the service

    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        MainActor.assumeIsolated { _ = Task { await self.advance() } }
    }

    private func advance() async {
        guard let url = web.url, let host = url.host else { return }
        trace("page \(host)\(url.path)")
        guard !withdrawing else { return }
        if host == "prijava.eid.gov.rs", url.path.contains("login.do") {
            loginAttempts += 1
            // A second login page means the first try did not pass (wrong PIN, card removed): stop, never loop on the PIN.
            guard loginAttempts <= 2 else { fail("Prijava ličnom kartom nije uspela. Proverite PIN i da li je kartica u čitaču, pa pokušajte ponovo."); return }
            step = .working("Prijava ličnom kartom: upišite PIN kada ga sistem zatraži.")
            let r = await run("return await window.__eisBook.chooseCertificateLogin();")
            trace("certificate login \(r)")
            if r != "ok" && r != "error" { fail("Stranica za prijavu na eUpravu se promenila, pa aplikacija ne može da izabere prijavu ličnom kartom.") }
            return
        }
        if host == "euprava.gov.rs" {
            let r = await run("return await window.__eisBook.loginState();")
            trace("login state \(r)")
            if r == "in" {
                loggedIn = true
                if url.path.hasPrefix("/usluge/00005") {
                    guard !serviceOpened else { return }
                    serviceOpened = true
                    step = .working("Otvaram zakazivanje termina…")
                    await openService()
                } else if !serviceRequested {
                    serviceRequested = true
                    step = .working("Otvaram zakazivanje termina…")
                    web.load(URLRequest(url: Booking.service))
                }
            } else if r == "out", !loginStarted {
                loginStarted = true
                let c = await run("return await window.__eisBook.startLogin();")
                trace("start login \(c)")
                if c != "ok" && c != "error" { fail("Dugme za prijavu na eUpravi nije pronađeno.") }
            }
            return
        }
        // The service form is an Angular app that signs in by itself (signin-oidc) and then changes its route.
        if host == "servicegenerator.euprava.gov.rs", url.path.hasPrefix("/usluga") || url.path.hasPrefix("/signin-oidc") {
            // The form signs in by itself and reloads under a running acceptTerms: retry on the new page now.
            if termsDone { abortRun?("error"); return }
            await acceptTerms()
        }
    }

    private func openService() async {
        let r = await run("return await window.__eisBook.clickExecute();")
        trace("execute \(r)")
        if r != "ok" { fail("Usluga zakazivanja na eUpravi trenutno nije dostupna.") }
    }

    private var termsDone = false
    private func acceptTerms() async {
        guard !termsDone else { return }
        termsDone = true
        step = .working("Pripremam zahtev…")
        var r = "error"
        // The page may still be signing in and reload under the script: try again on the new page.
        for _ in 0..<4 {
            r = await run("return await window.__eisBook.acceptTerms();", abortable: true)
            abortRun = nil
            trace("terms \(r)")
            if r != "error" { break }
            try? await Task.sleep(for: .seconds(2))
        }
        guard r == "ok" else { fail("Prvi korak zahteva na eUpravi se promenio (\(r))."); return }
        // The form step: the station list arrives with it.
        for _ in 0..<40 where stations.isEmpty { try? await Task.sleep(for: .milliseconds(250)) }
        if stations.isEmpty { fail("eUprava nije poslala spisak policijskih stanica."); return }
        task?.cancel()
        step = .form
        if dryRun { await dryRunForm() }
    }

    /// Popups (the service opens its form in a new window) load here instead.
    nonisolated func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                             for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        MainActor.assumeIsolated { _ = webView.load(navigationAction.request) }
        return nil
    }

    func webView(_ webView: WKWebView, respondTo challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodClientCertificate else { return (.performDefaultHandling, nil) }
        // A card put in just now needs a few seconds before its driver publishes the identity.
        var identity = CertificateAutoSelect.cardIdentity()
        for _ in 0..<30 where identity == nil {
            try? await Task.sleep(for: .milliseconds(500))
            identity = CertificateAutoSelect.cardIdentity()
        }
        guard let card = identity else {
            trace("client certificate \(challenge.protectionSpace.host): no card identity")
            fail("Sertifikat sa lične karte nije pronađen. Ubacite ličnu kartu u čitač, sačekajte par sekundi i pokušajte ponovo.")
            return (.cancelAuthenticationChallenge, nil)
        }
        trace("client certificate \(challenge.protectionSpace.host): card identity given")
        armLoginTimer()
        step = .working("Upišite PIN lične karte u prozoru koji se pojavio.")
        return (.useCredential, URLCredential(identity: card.identity, certificates: nil, persistence: .forSession))
    }

    nonisolated func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        let e = error as NSError
        MainActor.assumeIsolated {
            trace("navigation failed \(e.domain) \(e.code)")
            guard e.code != NSURLErrorCancelled else { return }
            fail("eUprava se ne javlja: \(e.localizedDescription)")
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        let e = error as NSError
        MainActor.assumeIsolated { trace("page failed \(e.domain) \(e.code)") }
    }

    func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse) async -> WKNavigationResponsePolicy {
        if response.isForMainFrame, let u = response.response.url {
            trace("response \((response.response as? HTTPURLResponse)?.statusCode ?? 0) \(u.host ?? "")\(u.path)")
        }
        return .allow
    }

    nonisolated func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        MainActor.assumeIsolated { fail("Stranica eUprave se neočekivano zatvorila. Pokušajte ponovo.") }
    }

    // MARK: Steps the person starts

    /// Fills the request (who, which document, which station), sends it as a draft and opens the calendar.
    func submitForm(includeSelf: Bool, selfDocument: Booking.Document, members: [Booking.Person], station: Booking.Station) {
        self.includeSelf = includeSelf
        self.selfDocument = selfDocument
        self.members = members
        self.station = station
        UserDefaults.standard.set(station.key, forKey: "bookingStation")
        step = .working("Šaljem zahtev eUpravi…")
        Task {
            let people: [[String: String]] = members.map { ["name": $0.name, "jmbg": $0.jmbg, "doc": $0.document.rawValue] }
            let args: [String: Any] = ["station": station.name, "self": includeSelf, "selfDoc": selfDocument.rawValue, "members": people]
            let draft = expect { m, u in m == "POST" && u.contains("create-service-request") }
            let r = await run("return await window.__eisBook.fillForm(station, self, selfDoc, members);", args)
            trace("fill \(r)")
            guard r == "ok" else {
                resolve(draft, (0, ""))
                fail(r.hasPrefix("invalid:") ? String(r.dropFirst(8)) : "Obrazac na eUpravi se promenio (\(r)).")
                return
            }
            let (status, body) = await wait(draft)
            let problems = Booking.validation(body)
            guard (200..<300).contains(status), problems.isEmpty else {
                fail(problems.isEmpty ? "eUprava nije prihvatila zahtev (\(status))." : problems.joined(separator: " "))
                return
            }
            step = .working("Učitavam slobodne termine…")
            loadingDays = true
            let slots = expect { m, u in m == "GET" && u.contains("/zakazivanje/api/Appointments") }
            let o = await run("return await window.__eisBook.openCalendar();")
            trace("calendar \(o)")
            let (s, firstDays) = await wait(slots, timeout: 40)
            guard s == 200 else { fail("eUprava nije poslala slobodne termine."); return }
            // The page opens its calendar on the first free day: that is the month its day buttons show.
            let first = Booking.days(firstDays).first { !$0.slots.isEmpty }?.date ?? Date()
            let c = Booking.calendar.dateComponents([.year, .month], from: first)
            pageMonth = (c.year ?? 0) * 12 + (c.month ?? 0)
            await loadWeek(Booking.monday(of: first))
            step = .calendar
            if dryRun { await dryRunCalendar() }
        }
    }

    /// Shows Monday to Friday of the week starting on `monday`. Asks eUprava directly, the way the page does,
    /// so a week of full days loads too and the page's own calendar stays where it is.
    func showWeek(_ monday: Date) {
        let start = Booking.monday(of: monday)
        guard start >= Booking.monday(of: Date()), !(loadingDays && start == weekStart) else { return }
        weekStart = start
        loadingDays = true   // set now: a second call in the same moment (the date picker sends two) is dropped
        Task { await loadWeek(start) }
    }

    private func loadWeek(_ monday: Date) async {
        weekStart = monday
        loadingDays = true
        defer { loadingDays = false }
        let f = DateFormatter()
        f.calendar = Booking.calendar
        f.timeZone = Booking.calendar.timeZone
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        let w = expect { m, u in m == "GET" && u.contains("/zakazivanje/api/Appointments") }
        let r = await run("return await window.__eisBook.fetchDays(date);", ["date": f.string(from: monday)])
        trace("week \(f.string(from: monday)) \(r)")
        if r != "ok" { resolve(w, (0, "")); return }
        let (status, _) = await wait(w, timeout: 20)
        if status != 200 { trace("week status \(status)") }
    }

    func choose(_ slot: Booking.Slot) { chosen = slot; step = .review }
    func backToCalendar() { chosen = nil; step = .calendar }

    /// Reserves the slot and submits the request: both happen only after the person confirms.
    func book() {
        guard let slot = chosen else { return }
        step = .working("Zakazujem termin…")
        Task {
            if dryRun { step = .done; return }
            // The page shows the slots of the day clicked in its own month calendar.
            let cal = Booking.calendar
            let c = cal.dateComponents([.year, .month, .day], from: slot.day)
            let target = (c.year ?? 0) * 12 + (c.month ?? 0)
            let w = expect { m, u in m == "GET" && u.contains("/zakazivanje/api/Appointments") }
            let d = await run("return await window.__eisBook.clickDay(day, month, year, delta);",
                              ["day": c.day ?? 1, "month": c.month ?? 1, "year": c.year ?? 2000, "delta": target - (pageMonth ?? target)])
            trace("day \(d)")
            guard d.hasPrefix("ok") else { resolve(w, (0, "")); fail("Kalendar na eUpravi se promenio, pa termin nije zakazan (\(d))."); return }
            pageMonth = target
            let (_, shown) = await wait(w)
            // The page loaded the slots around the day clicked: the chosen slot must be among them and still free.
            guard Booking.days(shown).contains(where: { cal.isDate($0.date, inSameDayAs: slot.day) && $0.slots.contains { $0.start == slot.start } }) else {
                fail("Termin \(slot.label) više nije slobodan na eUpravi, pa nije zakazan. Izaberite drugi.")
                return
            }
            let reserved = expect { m, u in m == "POST" && u.contains("/zakazivanje/api/Appointments") }
            let f = DateFormatter()
            f.calendar = cal
            f.locale = Locale(identifier: "en_US_POSIX")
            f.dateFormat = "yyyy-MM-dd"
            let r = await run("return await window.__eisBook.reserve(label, day, start);", ["label": slot.label, "day": f.string(from: slot.day), "start": slot.start])
            trace("reserve \(r)")
            guard r == "ok" else {
                resolve(reserved, (0, ""))
                fail("Na eUpravi termin \(slot.label) nije pronađen, pa nije zakazan. Izaberite drugi termin ili pokušajte ponovo.")
                return
            }
            let (status, answer) = await wait(reserved)
            if status == 0, answer.hasPrefix("blocked") {
                trace("reservation \(answer)")
                fail("Rezervacija je zaustavljena pre slanja: eUprava bi zakazala drugo vreme ili dan. Ništa nije zakazano.")
                return
            }
            guard status == 201 || status == 200 else { fail("eUprava nije rezervisala termin (\(status)). Izaberite drugi."); return }
            booked = true
            step = .working("Podnosim zahtev…")
            // After the reservation eUprava loads the request page again (zahtev-za-uslugu): the old page and any
            // script on it are gone, so the next step waits for the new page.
            for _ in 0..<60 {
                try? await Task.sleep(for: .milliseconds(500))
                if !web.isLoading, web.url?.path.hasPrefix("/zahtev-za-uslugu") == true { break }
            }
            trace("request page \(web.url?.path ?? "none") loading=\(web.isLoading)")
            let sent = expect { m, u in m == "POST" && u.contains("/send-request") }
            let s = await run("return await window.__eisBook.submit();")
            trace("submit \(s)")
            let (ss, _) = await wait(sent, timeout: 45)
            if (200..<300).contains(ss) { step = .done; return }
            fail("Termin je rezervisan, ali zahtev nije podnet. Otvorite eUpravu, „Moje aktivnosti“, i proverite zahtev.")
        }
    }

    /// Leaving without booking: the draft request is withdrawn, so nothing stays on eUprava.
    func discard() {
        guard !booked else { return }
        let keep = self
        Task { _ = await keep.withdrawDraft() }
    }

    /// "Odustani" exists only on the service form, not on the calendar: step back to the form first.
    private func withdrawDraft() async -> String {
        withdrawing = true
        if web.url?.path.hasPrefix("/zakazivanje") == true, web.canGoBack {
            web.goBack()
            for _ in 0..<30 {
                try? await Task.sleep(for: .milliseconds(500))
                if !web.isLoading, web.url?.path.hasPrefix("/zakazivanje") == false { break }
            }
        }
        let r = await run("return await window.__eisBook.discard();")
        trace("withdraw draft \(r)")
        return r
    }

    private func fail(_ why: String) {
        task?.cancel()
        trace("failed: \(why)")
        step = .failed(why)
        if dryRun { print("DRY RUN FAILED:", why); exit(1) }
    }

    // MARK: --booking-dry-run: login, the form for oneself, the calendar; nothing is reserved

    private func dryRunForm() async {
        print("stations:", stations.count)
        let want = ProcessInfo.processInfo.environment["EIS_BOOKING_STATION"]
        let s = stations.first { want != nil && $0.name.localizedCaseInsensitiveContains(want!) } ?? stations[0]
        submitForm(includeSelf: true, selfDocument: .id, members: [], station: s)
    }

    private func dryRunCalendar() async {
        let week = Booking.workdays(from: weekStart).map { dayIndex[Booking.calendar.startOfDay(for: $0)]?.slots.count ?? -1 }
        print("week Mon-Fri free slots (-1 = no answer):", week)
        let r = await withdrawDraft()
        print("draft withdrawn:", r)
        exit(0)
    }
}

// MARK: - Script in the page

enum BookingScript {
    static let source = #"""
(() => {
  if (window.__eisBook) return;
  const post = (m) => { try { window.webkit.messageHandlers.booking.postMessage(m); } catch (e) {} };
  const watch = /GetSchedulingPoliceStations|RegistryData|create-service-request|send-request|\/zakazivanje\/api\/Appointments/;
  const ofetch = window.fetch;
  if (ofetch) window.fetch = function (input, init) {
    const url = typeof input === 'string' ? input : (input && input.url) || '';
    const method = (init && init.method) || (input && input.method) || 'GET';
    return ofetch.apply(this, arguments).then(r => {
      if (watch.test(url)) r.clone().text().then(t => post({ method: method.toUpperCase(), url: new URL(url, location.href).href, status: r.status, body: t.slice(0, 400000) })).catch(() => {});
      return r;
    });
  };
  const XO = XMLHttpRequest.prototype.open, XS = XMLHttpRequest.prototype.send;
  const XH = XMLHttpRequest.prototype.setRequestHeader;
  XMLHttpRequest.prototype.open = function (m, u) { this.__eis = { method: String(m).toUpperCase(), url: u, headers: {} }; return XO.apply(this, arguments); };
  XMLHttpRequest.prototype.setRequestHeader = function (k, v) { if (this.__eis) this.__eis.headers[k] = v; return XH.apply(this, arguments); };
  // The reservation is checked before it leaves: a request for another time or day than the person chose
  // is never sent. Dates arrive as a number: epoch milliseconds or seconds, or yyyymmdd.
  const dayOf = (v) => {
    if (typeof v === 'string' && /^\d{4}-\d{2}-\d{2}/.test(v)) return v.slice(0, 10);
    const n = +v; if (!isFinite(n) || n <= 0) return null;
    const pad = (x) => String(x).padStart(2, '0');
    if (n >= 19000101 && n <= 21001231) return String(n).slice(0, 4) + '-' + String(n).slice(4, 6) + '-' + String(n).slice(6, 8);
    const d = new Date(n > 1e11 ? n : n * 1000);
    return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
  };
  XMLHttpRequest.prototype.send = function (payload) {
    const i = this.__eis || {};
    if (i.method === 'POST' && /\/zakazivanje\/api\/Appointments(\?|$)/.test(i.url || '') && window.__eisExpect) {
      const e = window.__eisExpect;
      let b = null; try { b = JSON.parse(payload); } catch (x) {}
      const time = b && String(b.appointmentTime || '');
      const day = b && dayOf(b.appointmentDate);
      if (!b || !time.startsWith(e.start) || day !== e.day) {
        post({ method: 'POST', url: new URL(i.url, location.href).href, status: 0,
               body: 'blocked time=' + time + ' want=' + e.start + ' day=' + day + ' want=' + e.day + ' dateType=' + (b ? typeof b.appointmentDate + String(b.appointmentDate).length : 'none') });
        return;
      }
    }
    // The page's own request for free slots: fetchDays repeats it for another week, with the same headers.
    if (i.method === 'GET' && /\/zakazivanje\/api\/Appointments\?/.test(i.url || '') && !i.own) window.__eisAppt = { url: new URL(i.url, location.href).href, headers: i.headers };
    if (watch.test(i.url || '')) this.addEventListener('loadend', () => {
      let t = ''; try { t = (this.responseType === '' || this.responseType === 'text') ? this.responseText : ''; } catch (e) {}
      post({ method: i.method, url: new URL(i.url, location.href).href, status: this.status, body: (t || '').slice(0, 400000) });
    });
    return XS.apply(this, arguments);
  };

  const sleep = (ms) => new Promise(r => setTimeout(r, ms));
  const norm = (s) => (s || '').replace(/\s+/g, ' ').trim();
  const visible = (e) => !!(e && (e.offsetWidth || e.offsetHeight || e.getClientRects().length));
  const waitFor = async (fn, ms = 20000) => {
    const t0 = Date.now();
    while (Date.now() - t0 < ms) { try { const v = fn(); if (v) return v; } catch (e) {} await sleep(150); }
    return null;
  };
  const anyText = (sel, texts) => [...document.querySelectorAll(sel)].find(e => texts.includes(norm(e.textContent)));
  const byText = (sel, texts) => [...document.querySelectorAll(sel)].find(e => visible(e) && texts.includes(norm(e.innerText || e.value)));
  const click = (e) => {
    e.scrollIntoView({ block: 'center' });
    for (const t of ['pointerdown', 'mousedown', 'pointerup', 'mouseup']) e.dispatchEvent(new MouseEvent(t, { bubbles: true, cancelable: true }));
    e.click();
  };
  const setInput = (e, v) => {
    const proto = e.tagName === 'TEXTAREA' ? HTMLTextAreaElement.prototype : HTMLInputElement.prototype;
    e.focus();
    Object.getOwnPropertyDescriptor(proto, 'value').set.call(e, v);
    e.dispatchEvent(new Event('input', { bubbles: true }));
    e.dispatchEvent(new Event('change', { bubbles: true }));
    e.dispatchEvent(new Event('blur', { bubbles: true }));
  };
  const dismiss = () => {
    const a = document.querySelector('#accept'); if (visible(a)) click(a);
    for (const c of document.querySelectorAll('a.close')) if (visible(c)) click(c);
  };
  // ng-select: open, type to filter, pick the option with the text.
  const ngSelect = async (box, text) => {
    if (!box) return false;
    const c = box.querySelector('.ng-select-container') || box;
    c.dispatchEvent(new MouseEvent('mousedown', { bubbles: true, cancelable: true }));
    const input = box.querySelector('.ng-input input');
    if (input) setInput(input, text);
    const opt = await waitFor(() => {
      const all = [...document.querySelectorAll('.ng-dropdown-panel .ng-option')].filter(visible);
      return all.find(o => norm(o.innerText) === text) || all.find(o => norm(o.innerText).includes(text));
    }, 6000);
    if (!opt) return false;
    click(opt);
    await sleep(250);
    return true;
  };
  const selects = () => [...document.querySelectorAll('ng-select')].filter(visible);
  const next = () => byText('button', ['Следећи корак', 'Sledeći korak']);

  window.__eisBook = {
    async loginState() {
      await waitFor(() => document.body && document.readyState !== 'loading', 10000);
      dismiss();
      const user = await waitFor(() => document.querySelector('.egov-user') || anyText('a', ['Пријава', 'Prijava']), 15000);
      return user && user.classList && user.classList.contains('egov-user') ? 'in' : 'out';
    },
    async startLogin() {
      dismiss();
      // The login link sits in the "Moja eUprava" dropdown: open it, or click the hidden link directly.
      const login = ['Пријава', 'Prijava'];
      let a = byText('a', login);
      if (!a) {
        const menu = await waitFor(() => byText('a, button', ['Моја еУправа', 'Moja eUprava']), 10000);
        if (menu) { click(menu); a = await waitFor(() => byText('a', login), 4000); }
      }
      a = a || anyText('a', login);
      if (!a) return 'no-login-link';
      click(a); return 'ok';
    },
    async chooseCertificateLogin() {
      const tab = await waitFor(() => byText('a', ['Квалификовани електронски сертификат', 'Kvalifikovani elektronski sertifikat']), 15000);
      if (!tab) return 'no-certificate-tab';
      click(tab);
      // Only the certificate tab's button: the username form's "Prijavite se" is also an a.aetButton and stays
      // visible for a moment after the tab switch; clicking it posts an empty form and reloads the login page.
      const go = await waitFor(() => { const e = document.querySelector('#icon-3'); return visible(e) ? e : null; }, 8000);
      if (!go) return 'no-login-button';
      click(go); return 'ok';
    },
    async clickExecute() {
      dismiss();
      const b = await waitFor(() => document.querySelector('#execute_service'), 15000);
      if (!b) return 'no-execute';
      click(b); return 'ok';
    },
    async acceptTerms() {
      const box = await waitFor(() => [...document.querySelectorAll('input.mdc-checkbox__native-control, input[type=checkbox]')].find(visible), 25000);
      if (!box) return 'no-terms';
      if (!box.checked) click(box);
      const n = await waitFor(() => next(), 5000);
      if (!n) return 'no-next';
      click(n);
      const s = await waitFor(() => selects().length > 0, 20000);
      return s ? 'ok' : 'no-form';
    },
    async fillForm(station, self, selfDoc, members) {
      if (!await ngSelect(selects()[0], station)) return 'station';
      const own = [...document.querySelectorAll('input[type=checkbox]')].find(i => /за себе|za sebe/i.test(norm((i.closest('label, mat-checkbox, .mdc-form-field, div') || {}).innerText)));
      if (own && own.checked !== self) { click(own); await sleep(300); }
      if (self && !await ngSelect(selects()[1], selfDoc)) return 'own-document';
      for (const m of members) {
        const add = byText('button', ['Додај', 'Dodaj']);
        if (!add) return 'no-add';
        const before = document.querySelectorAll('input.eid-form--field').length;
        click(add);
        await waitFor(() => document.querySelectorAll('input.eid-form--field').length > before, 5000);
        const fields = [...document.querySelectorAll('input.eid-form--field')].filter(visible);
        const [name, jmbg] = fields.slice(-2);
        if (!name || !jmbg) return 'member-fields';
        setInput(name, m.name); setInput(jmbg, m.jmbg);
        await sleep(200);
        if (!await ngSelect(selects()[selects().length - 1], m.doc)) return 'member-document';
      }
      const n = next(); if (!n) return 'no-next';
      click(n);
      await sleep(1500);
      const bad = [...document.querySelectorAll('.form-not-valid-message')].filter(visible).map(e => norm(e.innerText));
      if (bad.length) return 'invalid:' + [...new Set(bad)].join(' ');
      return 'ok';
    },
    async openCalendar() {
      const b = await waitFor(() => document.querySelector('button.schedule-button') || byText('button', ['Закажи термин', 'Zakaži termin']), 20000);
      if (!b) return 'no-schedule';
      click(b); return 'ok';
    },
    async fetchDays(date) {
      const a = await waitFor(() => window.__eisAppt, 10000);
      if (!a) return 'no-request';
      const u = new URL(a.url);
      const old = u.searchParams.get('date') || '';
      u.searchParams.set('date', /^\d{4}-\d{2}-\d{2}/.test(old) ? date + old.slice(10) : date);
      u.searchParams.delete('goToFirstAvailable');
      const x = new XMLHttpRequest();
      x.open('GET', u.href);
      x.__eis.own = true;
      for (const [k, v] of Object.entries(a.headers || {})) x.setRequestHeader(k, v);
      x.send();
      return 'ok';
    },
    // Moves the page's month calendar to month/year (its title, or `delta` months when no title is found) and clicks the day.
    async clickDay(day, month, year, delta) {
      const names = [['јануар','januar','january'],['фебруар','februar','february'],['март','mart','march'],['април','april','april'],['мај','maj','may'],['јун','jun','june'],
                     ['јул','jul','july'],['август','avgust','august'],['септембар','septembar','september'],['октобар','oktobar','october'],['новембар','novembar','november'],['децембар','decembar','december']];
      const shown = () => {
        for (const e of document.querySelectorAll('h1,h2,h3,h4,h5,span,div,p,strong,b')) {
          if (e.children.length || !visible(e)) continue;
          const t = norm(e.innerText).toLowerCase();
          const m = t.match(/^([a-zа-шђјљњћџčćšžđ]+)[ ,.]+(\d{4})\.?$/);
          if (!m) continue;
          const i = names.findIndex(n => n.includes(m[1]));
          if (i >= 0) return (+m[2]) * 12 + i + 1;
        }
        return null;
      };
      const now = shown();
      const steps = now ? year * 12 + month - now : delta;
      const nav = () => steps > 0
        ? document.querySelector('.month-navigation-btn-next, [class*=month-navigation][class*=next]')
        : document.querySelector('.month-navigation-btn-prev, .month-navigation-btn-previous, [class*=month-navigation][class*=prev]');
      for (let i = 0; i < Math.abs(steps); i++) { const n = nav(); if (!n) return 'no-month-nav'; click(n); await sleep(700); }
      const all = [...document.querySelectorAll('button.day')].filter(visible);
      const first = all.findIndex(b => norm(b.innerText) === '1');
      const b = all.slice(Math.max(0, first)).find(b => norm(b.innerText) === String(day) && !b.disabled);
      if (!b) return 'no-day';
      click(b); return (now ? 'ok' : 'ok-by-count') + ' shown=' + now + ' steps=' + steps;
    },
    async reserve(label, day, start) {
      window.__eisExpect = { day, start };
      // "10:30-10:45", "10:30 - 10:45" and "10:30–10:45" are the same slot.
      const key = (t) => norm(t).replace(/[\u2010-\u2015]/g, '-').replace(/\s+/g, '');
      const want = key(label);
      // Two layouts seen: a list of p.duration ("08:00-08:30") for the day clicked, and a time grid
      // (div.hour-cell rows, .slot-cell cells whose text "Закажи 08:30-09:00" shows on hover). The grid starts
      // with the day clicked, so the cell is the leftmost one with this time; the request check above
      // stops anything else.
      const find = () => {
        const list = [...document.querySelectorAll('p.duration')].find(e => visible(e) && key(e.innerText) === want);
        if (list) return list;
        const cells = [...document.querySelectorAll('[class*=slot-cell]')]
          .filter(e => visible(e) && /available/.test(e.className) && key(e.textContent).endsWith(want));
        cells.sort((x, y) => x.getBoundingClientRect().left - y.getBoundingClientRect().left || x.getBoundingClientRect().top - y.getBoundingClientRect().top);
        return cells[0] || null;
      };
      const p = await waitFor(find, 12000);
      if (!p) {
        // Times and class names only, for the log.
        const all = [...document.querySelectorAll('[class*=slot-cell]')].filter(visible);
        const av = all.filter(e => /available/.test(e.className));
        const kinds = {};
        for (const e of all) { const k = String(e.className).trim().replace(/\s+/g, '.'); kinds[k] = (kinds[k] || 0) + 1; }
        const sample = av.slice(0, 3).map(e => key(e.textContent).replace(/[^\d:\-]/g, '')).join(',');
        const days = [...document.querySelectorAll('button.day')].filter(b => visible(b) && /activ|select/i.test(b.className)).map(b => norm(b.innerText)).join(',');
        return 'no-slot day=' + (days || 'none') + ' cells=' + all.length + ' available=' + av.length + ' kinds=' + JSON.stringify(kinds).slice(0, 400) + ' sample=' + sample;
      }
      click(p);   // the element the person clicks in the recordings; the click bubbles to its handler
      const z = await waitFor(() => document.querySelector('button.green-button') || byText('button', ['Закажи', 'Zakaži']), 8000);
      if (!z) return 'no-confirm';
      click(z); return 'ok';
    },
    async submit() {
      const n = await waitFor(() => byText('button', ['Измени термин', 'Izmeni termin']) && next(), 30000);
      if (!n) return 'no-next';
      click(n);
      const s = await waitFor(() => byText('button', ['Поднеси захтев', 'Podnesi zahtev']), 20000);
      if (!s) return 'no-submit';
      click(s);
      const ok = await waitFor(() => /успешно поднет|uspešno podnet/i.test(document.body.innerText), 30000);
      return ok ? 'ok' : 'no-confirmation';
    },
    async discard() {
      const cancel = await waitFor(() => byText('button', ['Одустани', 'Odustani']), 8000);
      if (!cancel) return 'nothing';
      click(cancel);
      const yes = await waitFor(() => byText('button', ['Да', 'Da']), 6000);
      if (yes) { click(yes); return 'ok'; }
      return 'no-confirm';
    },
  };
})();
"""#
}
