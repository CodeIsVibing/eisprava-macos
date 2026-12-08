import SwiftUI
import WebKit

/// MUP services on eUprava for traffic offences (checked 08.12.2026; without ?isNew=True the page is not found).
enum EUprava {
    static let offences = URL(string: "https://euprava.gov.rs/usluge/01038?isNew=True")!
    static let driverStatement = URL(string: "https://euprava.gov.rs/usluge/01019?isNew=True")!
}

/// Register of unpaid fines of the Ministry of Justice (rnk.sipres.sud.rs). The official page runs
/// unseen in a web view and the app shows its own screen. The register asks a person for a captcha
/// (the sum of two numbers), so the app shows that picture and the person types the answer; the app
/// never answers it. Name, surname and JMBG come from the card; the answer goes in through the page.
enum FinesRegister {
    static let url = URL(string: "https://rnk.sipres.sud.rs/")!

    /// Defines `__eisFill()` (fills name, surname, JMBG; true once the form exists) and keeps trying
    /// until the page (Angular) has drawn the form. Values go through JSON, so quotes in a name are safe.
    static func fillScript(first: String, last: String, jmbg: String) -> String {
        let data = (try? JSONSerialization.data(withJSONObject: [first, last, jmbg])) ?? Data("[]".utf8)
        let values = String(data: data, encoding: .utf8) ?? "[]"
        return """
        (function (v) {
          var ids = ['idFIRST_NAME', 'idLAST_NAME', 'idIDENTIFICATION_NUMBER'];
          var set = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set;
          window.__eisFill = function () {
            // The JMBG field is a masked-input component: the id sits on its wrapper, not on the input.
            var els = ids.map(function (i) {
              var e = document.getElementById(i);
              return e && (e.tagName === 'INPUT' ? e : e.querySelector('input'));
            });
            if (els.some(function (e) { return !e; })) return false;
            els.forEach(function (e, k) {
              if (e.value === v[k]) return;
              set.call(e, v[k]);
              ['input', 'change', 'blur'].forEach(function (t) { e.dispatchEvent(new Event(t, { bubbles: true })); });
            });
            return true;
          };
          var tries = 0;
          (function again() { if (!window.__eisFill() && ++tries < 120) setTimeout(again, 250); })();
        })(\(values));
        """
    }

    /// Types the answer into the page's captcha field and presses the page's search button.
    static func submitScript(_ answer: String) -> String {
        let data = (try? JSONSerialization.data(withJSONObject: [answer])) ?? Data("[\"\"]".utf8)
        let value = String(data: data, encoding: .utf8) ?? "[\"\"]"
        return """
        (function (a) {
          if (!window.__eisFill || !window.__eisFill()) return 'form';
          var c = document.querySelector('dnt-captcha input[type=text]');
          var b = document.querySelector('#idPRETRAGA button') || document.querySelector('form button[type=submit]');
          if (!c || !b) return 'form';
          Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set.call(c, a);
          ['input', 'change'].forEach(function (t) { c.dispatchEvent(new Event(t, { bubbles: true })); });
          b.click();
          return 'ok';
        })(\(value)[0]);
        """
    }

    static let newPictureScript = "var b = document.querySelector('dnt-captcha button'); if (b) b.click();"

    /// Runs from the start of every page load: passes the answer to the page's search request
    /// (XHR to api/Administration/RNKSearch) and every new captcha picture to the app.
    static let bridgeScript = """
    (function () {
      var post = function (m) { window.webkit.messageHandlers.fines.postMessage(m); };
      var open = XMLHttpRequest.prototype.open, send = XMLHttpRequest.prototype.send;
      XMLHttpRequest.prototype.open = function (m, u) { this.__rnk = /RNKSearch/.test(u); return open.apply(this, arguments); };
      XMLHttpRequest.prototype.send = function () {
        if (this.__rnk) this.addEventListener('loadend', function () {
          post({ type: 'search', status: this.status, body: this.responseText || '' });
        });
        return send.apply(this, arguments);
      };
      var last = '';
      setInterval(function () {
        var img = document.getElementById('dntCaptchaImg');
        if (!img || !img.complete || !img.naturalWidth || img.src === last) return;
        last = img.src;
        try {
          var c = document.createElement('canvas');
          c.width = img.naturalWidth; c.height = img.naturalHeight;
          c.getContext('2d').drawImage(img, 0, 0);
          post({ type: 'captcha', png: c.toDataURL('image/png') });
        } catch (e) { post({ type: 'captcha', error: String(e) }); }
      }, 300);
    })();
    """

    struct Case: Equatable {
        var court = "", number = "", event = "", date = ""
    }

    enum Result: Equatable {
        case clean
        case found(count: Int, courts: [String], cases: [Case])
        case wrongCaptcha, tooMany
        case failed(String)
    }

    /// The site's own handling: "Disallowed" means a wrong captcha, `data` holds the unpaid items,
    /// `dataOrders` the court cases behind them, 429 is too many searches.
    static func parse(status: Int, body: String) -> Result {
        if status == 429 { return .tooMany }
        let obj = try? JSONSerialization.jsonObject(with: Data(body.utf8), options: [.fragmentsAllowed])
        guard (200..<300).contains(status) else {
            return .failed((obj as? [String: Any])?["Message"] as? String ?? "registar je odgovorio greškom \(status)")
        }
        if let s = obj as? String { return s == "Disallowed" ? .wrongCaptcha : .failed(s) }
        guard let d = obj as? [String: Any] else { return .failed("registar je poslao nepoznat odgovor") }
        let rows = d["data"] as? [[String: Any]] ?? []
        if rows.isEmpty { return .clean }
        let text = { (r: [String: Any], k: String) in (r[k] as? String ?? (r[k] as? NSNumber)?.stringValue ?? "").trimmingCharacters(in: .whitespaces) }
        let courts = Set(rows.map { text($0, "COURT_CASE_ADDED_NAME") }.filter { !$0.isEmpty })
        let cases = (d["dataOrders"] as? [[String: Any]] ?? []).map {
            Case(court: text($0, "COURT_NAME"), number: text($0, "CASE_NUMBER"), event: text($0, "EVENT_NAME"), date: text($0, "DATE_CREATED"))
        }
        return .found(count: rows.count, courts: courts.sorted(), cases: cases)
    }
}

/// The content controller keeps its handlers strongly; this keeps the session free to go when the screen resets.
@MainActor
private final class FinesMessages: NSObject, WKScriptMessageHandler {
    weak var session: FinesSession?
    func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let d = message.body as? [String: Any], let session else { return }
        switch d["type"] as? String {
        case "search":
            session.finish(FinesRegister.parse(status: (d["status"] as? NSNumber)?.intValue ?? 0, body: d["body"] as? String ?? ""))
        case "captcha":
            if let s = d["png"] as? String, let comma = s.firstIndex(of: ","),
               let data = Data(base64Encoded: String(s[s.index(after: comma)...])), let img = NSImage(data: data) {
                session.picture(img)
            } else {
                session.finish(.failed("slika sa zbirom se ne učitava"))
            }
        default: break
        }
    }
}

/// One check for one card: the unseen official page and what the screen shows.
@MainActor
final class FinesSession: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate {
    enum Step: Equatable { case connecting, question, checking, done(FinesRegister.Result) }

    let web: WKWebView
    @Published private(set) var step: Step = .connecting
    @Published private(set) var captcha: NSImage?
    /// The last answer was wrong; the register already gave a new picture.
    @Published private(set) var wrongAnswer = false
    private var timeout: Task<Void, Never>?

    init(first: String, last: String, jmbg: String) {
        let config = WKWebViewConfiguration()
        // Nothing from the check stays on the Mac: no cookies, no cache.
        config.websiteDataStore = .nonPersistent()
        let messages = FinesMessages()
        let ucc = config.userContentController
        ucc.add(messages, name: "fines")
        ucc.addUserScript(WKUserScript(source: FinesRegister.bridgeScript, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        ucc.addUserScript(WKUserScript(source: FinesRegister.fillScript(first: first, last: last, jmbg: jmbg), injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        web = WKWebView(frame: NSRect(x: 0, y: 0, width: 1024, height: 900), configuration: config)
        super.init()
        messages.session = self
        web.navigationDelegate = self
        web.uiDelegate = self
        web.load(URLRequest(url: FinesRegister.url))
        armTimeout("registar se ne javlja. Proverite internet vezu.")
    }

    func ask(_ answer: String) {
        let a = answer.filter(\.isNumber)
        guard !a.isEmpty, step == .question else { return }
        step = .checking
        wrongAnswer = false
        web.evaluateJavaScript(FinesRegister.submitScript(a)) { [weak self] r, _ in
            MainActor.assumeIsolated {
                if r as? String != "ok" { self?.finish(.failed("stranica registra se promenila, pa aplikacija ne može da upiše podatke")) }
            }
        }
        armTimeout("registar nije odgovorio na vreme.")
    }

    func newPicture() { web.evaluateJavaScript(FinesRegister.newPictureScript) }

    func again() {
        captcha = nil
        wrongAnswer = false
        step = .connecting
        web.load(URLRequest(url: FinesRegister.url))
        armTimeout("registar se ne javlja. Proverite internet vezu.")
    }

    fileprivate func picture(_ img: NSImage) {
        captcha = img
        if step == .connecting || step == .question { step = .question; timeout?.cancel() }
    }

    fileprivate func finish(_ r: FinesRegister.Result) {
        timeout?.cancel()
        // A wrong answer is not an end: the register gives a new picture and the question stays.
        if r == .wrongCaptcha { wrongAnswer = true; step = .question; return }
        step = .done(r)
    }

    /// Screenshots: a result without asking the register.
    func show(_ r: FinesRegister.Result) { timeout?.cancel(); step = .done(r) }

    private func armTimeout(_ why: String) {
        timeout?.cancel()
        timeout = Task { [weak self] in
            try? await Task.sleep(for: .seconds(30))
            guard !Task.isCancelled, let self, self.step == .connecting || self.step == .checking else { return }
            self.step = .done(.failed(why))
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        MainActor.assumeIsolated { finish(.failed(error.localizedDescription)) }
    }

    /// The page never opens windows of its own here; links go to the default browser.
    nonisolated func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                             for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = navigationAction.request.url { MainActor.assumeIsolated { _ = NSWorkspace.shared.open(url) } }
        return nil
    }
}

/// The page stays in the window (a web view outside one can be paused), invisible and out of reach.
private struct HiddenPage: NSViewRepresentable {
    let web: WKWebView
    func makeNSView(context: Context) -> NSView {
        let box = NSView(frame: NSRect(x: 0, y: 0, width: 1, height: 1))
        box.alphaValue = 0
        box.addSubview(web)
        return box
    }
    func updateNSView(_ nsView: NSView, context: Context) {}
}

// MARK: - Screen

struct FinesView: View {
    @EnvironmentObject var monitor: CardMonitor
    /// The person states that the card in the reader is theirs. A new card asks again.
    @State private var ownCard = false
    @State private var session: FinesSession?

    private var isDemo: Bool { CommandLine.arguments.contains("--demo") }
    /// Only a Serbian ID card: the register finds foreigners by passport number, which the card does not hold.
    private var card: CardDocument? {
        guard let d = monitor.current, d.kind == .id, !d.personalNumber.isEmpty else { return nil }
        if isDemo { return d }
        switch monitor.state { case .read: return d; default: return nil }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(t("Provera kazni")).font(.system(size: 26, weight: .semibold)).tracking(-0.3)
                    Text(t("Registar neplaćenih kazni Ministarstva pravde. Podatke sa lične karte aplikacija šalje sama."))
                        .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }

                if let card {
                    cardPanel(card)
                    if ownCard, let session {
                        FinesCheck(session: session, name: card.fullName)
                            .transition(.opacity.combined(with: .scale(scale: 0.98, anchor: .top)))
                    }
                } else {
                    Panel {
                        Label(t(monitor.current.map { $0.kind == .id } == false
                                ? "Provera radi sa ličnom kartom građanina Srbije. Strana lica registar traži po broju pasoša."
                                : "Ubacite svoju ličnu kartu u čitač."), systemImage: "creditcard")
                            .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                traffic
            }
            .padding(28).frame(maxWidth: 620, alignment: .leading).frame(maxWidth: .infinity)
            .animation(.easeOut(duration: 0.25), value: ownCard)
        }
        .background { if let session { HiddenPage(web: session.web).frame(width: 1, height: 1).allowsHitTesting(false).accessibilityHidden(true) } }
        // Another card, or none: the check starts over and asks again.
        .onChangeOf(card?.personalNumber) { _, _ in ownCard = false; session = nil }
        .onChangeOf(ownCard) { _, on in start(on) }
        .task { await demo() }
    }

    private func cardPanel(_ card: CardDocument) -> some View {
        Panel {
            HStack(spacing: 14) {
                Group {
                    if let p = card.photo, let img = NSImage(data: p) {
                        Image(nsImage: img).resizable().aspectRatio(contentMode: .fill)
                    } else {
                        Image(systemName: "person.crop.square").font(.system(size: 28)).foregroundStyle(.secondary)
                    }
                }
                .frame(width: 44, height: 56).clipShape(RoundedRectangle(cornerRadius: 6))
                VStack(alignment: .leading, spacing: 3) {
                    Text(t(card.fullName)).font(.headline)
                    Text(t("JMBG ") + String(repeating: "•", count: max(0, card.personalNumber.count - 4)) + card.personalNumber.suffix(4))
                        .font(.callout.monospacedDigit()).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            Divider()
            Toggle(isOn: $ownCard) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(t("Ovo je moja lična karta"))
                    Text(t("Provera tuđih podataka je kažnjiva."))
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .toggleStyle(.checkbox)
            .padding(.horizontal, 16).padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Traffic offences stay with the police (MUP) until a case reaches a court, so the register does not hold them.
    private var traffic: some View {
        Panel {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "car").font(.title3).foregroundStyle(.secondary).frame(width: 20)
                VStack(alignment: .leading, spacing: 3) {
                    Text(t("Saobraćajni prekršaji i kazneni poeni")).fontWeight(.medium)
                    Text(t("Vode se kod MUP-a i vide se na eUpravi, posle prijave aplikacijom ConsentID ili ličnom kartom. Kazne za parking vodi gradski parking servis."))
                        .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Button(t("Otvori eUpravu")) { NSWorkspace.shared.open(EUprava.offences) }
                    .buttonStyle(SoftButtonStyle())
                    .help(t("eUprava, usluga MUP-a „Pregled saobraćajnih prekršaja“"))
            }
            .padding(.horizontal, 14).padding(.vertical, 12)
        }
    }

    private func start(_ on: Bool) {
        guard on, let card else { session = nil; return }
        // Names as written on the card: the register found nothing different between Latin and Cyrillic.
        session = FinesSession(first: card.givenName, last: card.surname, jmbg: card.personalNumber)
    }

    /// --demo --show-fines-result=question|clean|found: screenshots. "question" loads the register (only
    /// the picture, nothing is searched); clean and found show a result without asking the register.
    private func demo() async {
        guard isDemo, let a = CommandLine.arguments.first(where: { $0.hasPrefix("--show-fines-result=") }), card != nil else { return }
        ownCard = true   // starts the session through onChange
        if a.hasSuffix("question") { return }
        try? await Task.sleep(for: .milliseconds(300))
        session?.show(a.hasSuffix("found")
            ? .found(count: 2, courts: ["Prekršajni sud u Novom Sadu"], cases: [
                .init(court: "Prekršajni sud u Novom Sadu", number: "PR 1234/25", event: "Pravosnažna odluka", date: "12.03.2025."),
                .init(court: "Prekršajni sud u Novom Sadu", number: "PR 5678/25", event: "Pravosnažna odluka", date: "02.06.2025.")])
            : .clean)
    }
}

/// The question (sum from the picture) and the answer, in the app's own look.
private struct FinesCheck: View {
    @ObservedObject var session: FinesSession
    let name: String
    @State private var answer = ""
    @FocusState private var focused: Bool

    var body: some View {
        Panel {
            Group {
                switch session.step {
                case .connecting: waiting("Povezujem se sa registrom…")
                case .question: question
                case .checking: waiting("Proveravam u registru…")
                case .done(let r): result(r)
                }
            }
            .padding(20).frame(maxWidth: .infinity, alignment: .leading)
        }
        .animation(.easeOut(duration: 0.2), value: session.step)
    }

    private func waiting(_ text: String) -> some View {
        HStack(spacing: 10) {
            ProgressView().controlSize(.small)
            Text(t(text)).foregroundStyle(.secondary)
        }
        .frame(minHeight: 44)
    }

    private var question: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(t("Koliko je zbir brojeva na slici?")).font(.headline)
            HStack(spacing: 12) {
                if let img = session.captcha {
                    Image(nsImage: img).resizable().interpolation(.high).aspectRatio(contentMode: .fit)
                        .frame(height: 64)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.separator, lineWidth: 0.5))
                        .accessibilityLabel(t("Slika sa dva broja koje treba sabrati"))
                }
                Button { answer = ""; session.newPicture() } label: { Image(systemName: "arrow.clockwise") }
                    .buttonStyle(SoftButtonStyle())
                    .help(t("Druga slika, ako se brojevi ne vide dobro"))
            }
            HStack(spacing: 10) {
                TextField(t("Zbir"), text: $answer)
                    .textFieldStyle(.roundedBorder).font(.title3.monospacedDigit()).frame(width: 110)
                    .focused($focused)
                    .onChangeOf(answer) { _, v in
                        let digits = String(v.filter(\.isNumber).prefix(4))
                        if digits != v { answer = digits }
                    }
                    .onSubmit(send)
                Button(t("Proveri"), action: send)
                    .buttonStyle(SoftButtonStyle(prominent: true))
                    .disabled(answer.isEmpty)
                    .keyboardShortcut(.defaultAction)
            }
            if session.wrongAnswer {
                Label(t("Zbir nije tačan. Registar je dao novu sliku, pokušajte ponovo."), systemImage: "exclamationmark.triangle.fill")
                    .font(.callout).foregroundStyle(.orange)
            }
            Text(t("Registar ovo pitanje postavlja svakom ko proverava, da bi sprečio automatske upite."))
                .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .onAppear { focused = true }
        .onChangeOf(session.wrongAnswer) { _, wrong in if wrong { answer = ""; focused = true } }
    }

    private func send() {
        guard !answer.isEmpty else { return }
        session.ask(answer)
        answer = ""
    }

    @ViewBuilder private func result(_ r: FinesRegister.Result) -> some View {
        switch r {
        case .clean:
            outcome("checkmark.seal.fill", .green, "Nemate neplaćenih kazni",
                    "Registar neplaćenih kazni nema dugovanja za \(name).")
        case let .found(n, courts, cases):
            VStack(alignment: .leading, spacing: 16) {
                outcome("exclamationmark.octagon.fill", .red, "Neplaćene kazne: \(n)",
                        courts.isEmpty ? "Registar ima dugovanja za \(name)." : "Sud: \(courts.joined(separator: ", ")).")
                if !cases.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(cases.enumerated()), id: \.offset) { i, c in
                            if i > 0 { Divider() }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(t([c.number, c.court].filter { !$0.isEmpty }.joined(separator: " · "))).fontWeight(.medium)
                                Text(t([c.event, c.date].filter { !$0.isEmpty }.joined(separator: " · ")))
                                    .font(.callout).foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 8)
                        }
                    }
                }
                Button(t("Uplatnice na sajtu registra")) { NSWorkspace.shared.open(FinesRegister.url) }
                    .buttonStyle(SoftButtonStyle(prominent: true))
                    .help(t("Uplatnice za svaku kaznu, sa iznosom i pozivom na broj, daje sam registar."))
            }
        case .tooMany:
            outcome("hourglass", .orange, "Previše provera za kratko vreme", "Sačekajte nekoliko minuta pa proverite ponovo.")
        case .wrongCaptcha:
            outcome("exclamationmark.triangle.fill", .orange, "Zbir nije tačan", "Proverite ponovo.")
        case let .failed(m):
            outcome("exclamationmark.triangle.fill", .orange, "Provera nije uspela", m.prefix(1).uppercased() + m.dropFirst())
        }
    }

    private func outcome(_ symbol: String, _ color: Color, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol).font(.system(size: 34)).foregroundStyle(color)
            VStack(alignment: .leading, spacing: 4) {
                Text(t(title)).font(.title3.weight(.semibold))
                Text(t(text)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                Button(t("Proveri ponovo")) { session.again() }
                    .buttonStyle(.link).padding(.top, 4)
            }
            Spacer(minLength: 0)
        }
    }
}
