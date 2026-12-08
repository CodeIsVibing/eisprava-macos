import SwiftUI
import UserNotifications
import WebKit

// MARK: - Checks on official sites

/// One check on a public official page, with data from the card in the reader. Same idea as the fines
/// register: the page runs unseen, the app fills it in and shows its own screen. When the page asks a
/// person to copy a picture (captcha), the app shows the picture and the person types it; the app never
/// answers it. Pages checked 08.12.2026.
struct WebCheck: Identifiable {
    enum Kind: String, CaseIterable { case voter, healthValid, doctor, insurance, parking }
    let kind: Kind
    var id: String { kind.rawValue }
    let title: String
    let summary: String
    let symbol: String
    let site: URL
    /// Text above the picture; nil when the page asks nothing (the check runs on its own).
    var question: String?
    /// Requests whose answer is the result (regex on the URL). Empty: the next page's new text is the result.
    var hook = ""
    /// Words in the next page's new text that mean the copied picture was wrong.
    var wrongWords: [String] = []
    /// Runs at the end of every page load: fills the page and defines `__eis.submit` and `__eis.newPicture`.
    let script: String
    let values: [String: String]

    /// The checks that fit the card. nil when the card lacks the data the page needs.
    static func all(for d: CardDocument) -> [WebCheck] {
        switch d.kind {
        case .id:
            let doc = d.value("Broj dokumenta").filter(\.isNumber)
            guard d.personalNumber.count == 13, doc.count == 9 else { return [] }
            return [voter(jmbg: d.personalNumber, document: doc)]
        case .medical:
            let lbo = d.value("LBO").filter(\.isNumber), bzk = d.value("Broj zdravstvene kartice").filter(\.isNumber)
            var out: [WebCheck] = []
            if !lbo.isEmpty, !bzk.isEmpty { out.append(healthValid(bzk: bzk, lbo: lbo)) }
            if !lbo.isEmpty, d.personalNumber.count == 13 { out.append(doctor(jmbg: d.personalNumber, lbo: lbo)) }
            return out
        case .vehicle:
            let plate = plateText(d.value("Registarska oznaka"))
            guard plate.count >= 5 else { return [] }
            return [insurance(plate: plate), parking(plate: plate)]
        default: return []
        }
    }

    /// "BG 123-AB" as the sites want it: letters and digits only, capitals.
    static func plateText(_ s: String) -> String { String(s.uppercased().filter { $0.isLetter || $0.isNumber }) }

    // Unified voter register of the Ministry of public administration (ASP.NET form, picture with letters).
    static func voter(jmbg: String, document: String) -> WebCheck {
        WebCheck(kind: .voter, title: "Birački spisak",
                 summary: "Da li ste upisani i gde glasate. Šalju se JMBG i broj lične karte.",
                 symbol: "checkmark.rectangle.stack", site: URL(string: "https://upit.birackispisak.gov.rs/")!,
                 question: "Prepišite tekst sa slike",
                 wrongWords: ["слик", "slik", "текст", "tekst", "captcha", "контрол"],
                 script: """
                 (function (E) {
                   var V = E.V;
                   function fill() {
                     var j = document.getElementById('JMBG'), d = document.getElementById('Document');
                     if (!j || !d) return false;
                     if (j.value !== V.jmbg) E.set(j, V.jmbg);
                     if (d.value !== V.doc) E.set(d, V.doc);
                     return true;
                   }
                   E.submit = function (a) {
                     var c = document.getElementById('Attempt'), b = document.getElementById('submit');
                     if (!fill() || !c || !b) return 'form';
                     E.set(c, a); E.remember(); b.click(); return 'ok';
                   };
                   E.newPicture = function () { var b = document.getElementById('-xcaptcha-refresh'); if (b) b.click(); };
                   if (fill()) E.watchImg('#-xcaptcha-image');
                 })(window.__eis);
                 """, values: ["jmbg": jmbg, "doc": document])
    }

    // RFZO home page: the same dialog a person opens with "Provera overe KZO", answered by api_overa.php.
    static func healthValid(bzk: String, lbo: String) -> WebCheck {
        WebCheck(kind: .healthValid, title: "Overa zdravstvene knjižice",
                 summary: "Do kada je knjižica overena, prema RFZO. Šalju se broj kartice i LBO.",
                 symbol: "cross.case", site: URL(string: "https://rfzo.rs/")!, hook: "api_overa\\.php",
                 script: rfzoScript(open: "proveraOvere", fields: ["kzo": "bzk", "lbo": "lbo"]), values: ["bzk": bzk, "lbo": lbo])
    }

    static func doctor(jmbg: String, lbo: String) -> WebCheck {
        WebCheck(kind: .doctor, title: "Izabrani lekar",
                 summary: "Kod kog lekara i u kom domu zdravlja ste prijavljeni. Šalju se JMBG i LBO.",
                 symbol: "stethoscope", site: URL(string: "https://rfzo.rs/")!, hook: "api_ril\\.php",
                 script: rfzoScript(open: "proveraRil", fields: ["jmbg": "jmbg", "lbo": "lbo"]), values: ["jmbg": jmbg, "lbo": lbo])
    }

    /// Opens the site's own dialog, fills it and presses its button; the site sends the request itself.
    private static func rfzoScript(open: String, fields: [String: String]) -> String {
        let pairs = fields.map { "['\($0.key)', '\($0.value)']" }.joined(separator: ", ")
        return """
        (function (E) {
          var V = E.V, pairs = [\(pairs)];
          E.submit = function () {
            if (typeof \(open) !== 'function') return 'form';
            \(open)();
            var n = 0;
            (function fill() {
              var b = document.querySelector('.swal2-confirm');
              var els = pairs.map(function (p) { return document.getElementById(p[0]); });
              if (b && els.every(Boolean)) {
                els.forEach(function (e, i) { e.value = V[pairs[i][1]]; });
                b.click();
              } else if (++n < 50) setTimeout(fill, 100);
            })();
            return 'ok';
          };
          var n = 0;
          (function wait() {
            if (typeof \(open) === 'function' && window.Swal) E.post({ type: 'ready' });
            else if (++n < 80) setTimeout(wait, 250);
          })();
        })(window.__eis);
        """
    }

    // Association of Serbian insurers: which company insured the vehicle on a given day (today).
    static func insurance(plate: String, on day: Date = Date()) -> WebCheck {
        let p = "InfocenterBasicSearch1_"
        return WebCheck(kind: .insurance, title: "Polisa autoodgovornosti",
                        summary: "Da li je vozilo danas osigurano i kod koga, prema Udruženju osiguravača Srbije. Šalje se registarska oznaka.",
                        symbol: "shield.lefthalf.filled",
                        site: URL(string: "https://www.udruzenjeosiguravaca.rs:9595/webapp/IC/InfocenterBasicSearch.aspx?lang=cyr")!,
                        question: "Prepišite tekst sa slike",
                        wrongWords: ["контрол", "kontrol", "слик", "slik"],
                        script: """
                        (function (E) {
                          var V = E.V, $ = function (i) { return document.getElementById('\(p)' + i); };
                          function fill() {
                            var d = $('dBoxAccidentDate'), r = $('tbVehicleRegistrationNumber');
                            if (!d || !r) return false;
                            if (d.value !== V.date) E.set(d, V.date);
                            if (r.value !== V.plate) E.set(r, V.plate);
                            return true;
                          }
                          E.submit = function (a) {
                            var c = $('txtCaptcha'), b = $('Button1');
                            if (!fill() || !c || !b) return 'form';
                            E.set(c, a); E.remember(); b.click(); return 'ok';
                          };
                          E.newPicture = function () { location.href = location.href; };
                          if (fill()) E.watchImg('#\(p)imgCaptcha');
                        })(window.__eis);
                        """, values: ["plate": plate, "date": ContractText.date(day).trimmingCharacters(in: CharacterSet(charactersIn: "."))])
    }

    // JKP Parking servis Beograd, e-Dnevna parking karta. The page runs Cloudflare Turnstile on its own.
    static func parking(plate: String) -> WebCheck {
        WebCheck(kind: .parking, title: "Dnevne parking karte (Beograd)",
                 summary: "Neplaćene doplatne karte Parking servisa Beograd. Šalje se registarska oznaka.",
                 symbol: "parkingsign.circle", site: URL(string: "https://www.parking-servis.co.rs/edpk")!, hook: "/edpk",
                 script: """
                 (function (E) {
                   var V = E.V, box = function () { return document.querySelector('#edpk input[name=fine]'); };
                   E.submit = function () {
                     var i = box(), b = document.querySelector('#edpk button[type=submit]');
                     if (!i || !b) return 'form';
                     E.set(i, V.plate);
                     setTimeout(function () { b.click(); }, 150);
                     return 'ok';
                   };
                   var n = 0;
                   (function wait() {
                     if (box() && document.querySelector('#edpk button[type=submit]')) E.post({ type: 'ready' });
                     else if (++n < 80) setTimeout(wait, 250);
                   })();
                 })(window.__eis);
                 """, values: ["plate": plate])
    }

    /// Runs first on every page: helpers, the request hook, and the new text of a page after a submit.
    var prelude: String {
        let data = (try? JSONSerialization.data(withJSONObject: values)) ?? Data("{}".utf8)
        let v = String(data: data, encoding: .utf8) ?? "{}"
        let hookJSON = String(data: (try? JSONSerialization.data(withJSONObject: [hook])) ?? Data("[\"\"]".utf8), encoding: .utf8) ?? "[\"\"]"
        return """
        (function (V, hook) {
          var E = window.__eis = { V: V };
          E.post = function (m) { try { window.webkit.messageHandlers.check.postMessage(m); } catch (e) {} };
          E.set = function (el, v) {
            var d = Object.getOwnPropertyDescriptor(Object.getPrototypeOf(el), 'value') || Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value');
            d.set.call(el, v);
            ['input', 'change', 'blur'].forEach(function (t) { el.dispatchEvent(new Event(t, { bubbles: true })); });
          };
          E.lines = function () {
            return (document.body ? document.body.innerText : '').split('\\n')
              .map(function (s) { return s.replace(/\\s+/g, ' ').trim(); }).filter(Boolean);
          };
          E.remember = function () { try { sessionStorage.__eisBase = JSON.stringify(E.lines()); } catch (e) {} };
          E.watchImg = function (sel) {
            var last = '';
            setInterval(function () {
              var img = document.querySelector(sel);
              if (!img || !img.complete || !img.naturalWidth || img.src + img.naturalWidth === last) return;
              last = img.src + img.naturalWidth;
              try {
                var c = document.createElement('canvas');
                c.width = img.naturalWidth; c.height = img.naturalHeight;
                c.getContext('2d').drawImage(img, 0, 0);
                E.post({ type: 'captcha', png: c.toDataURL('image/png') });
              } catch (e) { E.post({ type: 'error', text: 'slika se ne učitava' }); }
            }, 300);
          };
          if (hook) {
            var re = new RegExp(hook);
            var open = XMLHttpRequest.prototype.open, send = XMLHttpRequest.prototype.send;
            XMLHttpRequest.prototype.open = function (m, u) { this.__eis = re.test(String(u)); return open.apply(this, arguments); };
            XMLHttpRequest.prototype.send = function () {
              if (this.__eis) this.addEventListener('loadend', function () { E.post({ type: 'response', status: this.status, body: this.responseText || '' }); });
              return send.apply(this, arguments);
            };
            var f = window.fetch;
            if (f) window.fetch = function (i) {
              var u = typeof i === 'string' ? i : (i && i.url) || '';
              var p = f.apply(this, arguments);
              if (re.test(u)) p.then(function (r) { r.clone().text().then(function (b) { E.post({ type: 'response', status: r.status, body: b }); }); },
                                     function (e) { E.post({ type: 'error', text: String(e) }); });
              return p;
            };
          } else {
            window.addEventListener('load', function () {
              var base; try { base = sessionStorage.__eisBase; delete sessionStorage.__eisBase; } catch (e) {}
              if (!base) return;
              var seen = {}; JSON.parse(base).forEach(function (s) { seen[s] = 1; });
              E.post({ type: 'page', lines: E.lines().filter(function (s) { return !seen[s]; }) });
            });
          }
        })(\(v), \(hookJSON)[0]);
        """
    }
}

/// What a check found, in the app's words.
struct CheckResult: Equatable {
    enum Tone: Equatable { case good, bad, note }
    var tone: Tone
    var title: String
    var text = ""
    var rows: [String] = []
    /// The site, for what the app cannot do (payment slips, a check the site wants done in a browser).
    var link: String?
}

extension WebCheck {
    /// Outcome of an answer: a result, or nil for "the picture was copied wrong, ask again".
    static func parse(_ kind: Kind, status: Int, body: String) -> CheckResult? {
        let obj = try? JSONSerialization.jsonObject(with: Data(body.utf8), options: [.fragmentsAllowed])
        let text = { (r: [String: Any], k: String) in (r[k] as? String ?? (r[k] as? NSNumber)?.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
        if status == 429 { return CheckResult(tone: .note, title: "Previše provera za kratko vreme", text: "Sačekajte minut pa proverite ponovo.") }
        switch kind {
        case .healthValid:
            guard (200..<300).contains(status), let rows = obj as? [[String: Any]] else { return failed(status) }
            guard let r = rows.first, !text(r, "overena_do_poslednja").isEmpty else {
                return CheckResult(tone: .note, title: "RFZO nema podatke o overi", text: "Za ovu karticu RFZO nije vratio datum overe. Proverite u filijali RFZO ili kod poslodavca.")
            }
            let until = text(r, "overena_do_poslednja"), branch = text(r, "ustanova_naziv")
            let expired = date(until).map { $0 < Calendar.current.startOfDay(for: Date()) } ?? false
            return CheckResult(tone: expired ? .bad : .good,
                               title: expired ? "Knjižica nije overena" : "Knjižica je overena do \(shown(until))",
                               text: expired ? "Overa je važila do \(shown(until)). Za lekara i apoteku overa mora da važi." : "Overa važi za lekara i apoteku.",
                               rows: branch.isEmpty ? [] : ["Filijala: \(branch)"])
        case .doctor:
            guard (200..<300).contains(status) else { return failed(status) }
            // Unknown JMBG and LBO: the site answers with its home page instead of a list
            let rows = obj as? [[String: Any]] ?? []
            let doctors = rows.compactMap { r -> String? in
                let name = [text(r, "imeLekara"), text(r, "prezimeLekara")].filter { !$0.isEmpty }.joined(separator: " ")
                guard !name.isEmpty else { return nil }
                return [name, text(r, "nazivs"), text(r, "ustanova")].filter { !$0.isEmpty }.joined(separator: " · ")
            }
            if doctors.isEmpty { return CheckResult(tone: .note, title: "Izabrani lekar nije pronađen", text: "RFZO nema izabranog lekara za ove podatke. Lekara birate u domu zdravlja, uz knjižicu.") }
            return CheckResult(tone: .good, title: doctors.count == 1 ? "Izabrani lekar" : "Izabrani lekari: \(doctors.count)", rows: doctors)
        case .parking:
            if status == 422 {
                if body.contains("captcha_failed") {
                    return CheckResult(tone: .note, title: "Parking servis traži proveru u pregledaču",
                                       text: "Zaštita sajta ovog puta nije propustila proveru iz aplikacije. Otvorite sajt i upišite registarsku oznaku.",
                                       link: "https://www.parking-servis.co.rs/edpk")
                }
                return CheckResult(tone: .note, title: "Parking servis ne prima ovu oznaku", text: "Registarska oznaka sa kartice nije u obliku koji sajt prima (npr. BG0123WĐ).")
            }
            guard (200..<300).contains(status), let d = obj as? [String: Any] else { return failed(status) }
            let fines = d["fines"] as? [[String: Any]] ?? []
            if fines.isEmpty { return CheckResult(tone: .good, title: "Nema dnevnih parking karata", text: "Parking servis Beograd nema neplaćenih karata za ovo vozilo.") }
            return CheckResult(tone: .bad, title: "Neplaćene dnevne karte: \(fines.count)",
                               text: "Platiti možete na sajtu Parking servisa, karticom ili IPS QR kodom.",
                               rows: fines.map { f in
                                   [[text(f, "zone"), [text(f, "street"), text(f, "streetNumber")].filter { !$0.isEmpty }.joined(separator: " ")].filter { !$0.isEmpty }.joined(separator: ", "),
                                    text(f, "price").isEmpty ? "" : text(f, "price") + " RSD",
                                    text(f, "paymentDeadline").isEmpty ? "" : "rok " + text(f, "paymentDeadline")].filter { !$0.isEmpty }.joined(separator: " · ")
                               },
                               link: "https://www.parking-servis.co.rs/edpk")
        case .voter, .insurance:
            return failed(status)
        }
    }

    /// A page that answers with a new page (voter register, insurers): its new lines are the answer.
    static func page(_ c: WebCheck, lines: [String]) -> CheckResult? {
        let low = lines.map { $0.lowercased() }
        if lines.isEmpty || (lines.count <= 3 && low.contains { l in c.wrongWords.contains { l.contains($0) } }) { return nil }
        let negative = ["није", "nije", "нема", "nema", "не постоји", "ne postoji", "nisu", "нису"]
        let bad = low.contains { l in negative.contains { l.contains($0) } }
        let title = switch c.kind {
        case .voter: bad ? "Birački spisak nema podatke" : "Odgovor biračkog spiska"
        default: bad ? "Polisa nije pronađena" : "Odgovor Udruženja osiguravača"
        }
        return CheckResult(tone: bad ? .note : .good, title: title, rows: Array(lines.prefix(14)), link: bad ? c.site.absoluteString : nil)
    }

    private static func failed(_ status: Int) -> CheckResult {
        CheckResult(tone: .note, title: "Provera nije uspela", text: "Sajt je odgovorio greškom \(status). Pokušajte kasnije.")
    }

    /// "2027-03-31", "31.03.2027." or "2027-03-31T00:00:00".
    static func date(_ s: String) -> Date? {
        let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX")
        for p in ["yyyy-MM-dd'T'HH:mm:ss", "yyyy-MM-dd", "dd.MM.yyyy.", "dd.MM.yyyy"] {
            f.dateFormat = p
            if let d = f.date(from: s) { return d }
        }
        return nil
    }

    private static func shown(_ s: String) -> String { date(s).map(ContractText.date) ?? s }
}

private struct WebShown: NSViewRepresentable {
    let web: WKWebView
    func makeNSView(context: Context) -> WKWebView { web }
    func updateNSView(_ nsView: WKWebView, context: Context) {}
}

// MARK: - Session

@MainActor
private final class CheckMessages: NSObject, WKScriptMessageHandler {
    weak var session: CheckSession?
    func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let d = message.body as? [String: Any], let session else { return }
        session.receive(d)
    }
}

/// One check: the unseen page and what the screen shows.
@MainActor
final class CheckSession: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate {
    enum Step: Equatable { case connecting, question, checking, done(CheckResult) }

    let check: WebCheck
    let web: WKWebView
    @Published private(set) var step: Step = .connecting
    @Published private(set) var captcha: NSImage?
    @Published private(set) var wrongAnswer = false
    private var timeout: Task<Void, Never>?

    init(_ check: WebCheck) {
        self.check = check
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()   // nothing stays on the Mac
        let messages = CheckMessages()
        config.userContentController.add(messages, name: "check")
        config.userContentController.addUserScript(WKUserScript(source: check.prelude, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController.addUserScript(WKUserScript(source: check.script, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        web = WKWebView(frame: NSRect(x: 0, y: 0, width: 1024, height: 900), configuration: config)
        super.init()
        messages.session = self
        web.navigationDelegate = self
        web.uiDelegate = self
        load()
    }

    private func load() {
        captcha = nil; wrongAnswer = false; step = .connecting
        web.load(URLRequest(url: check.site))
        armTimeout("sajt se ne javlja. Proverite internet vezu.")
    }

    func again() { load() }

    func ask(_ answer: String) {
        let a = answer.trimmingCharacters(in: .whitespaces)
        guard step == .question, !a.isEmpty else { return }
        submit(a)
    }

    func newPicture() { web.evaluateJavaScript("window.__eis && window.__eis.newPicture && window.__eis.newPicture()") }

    private func submit(_ a: String) {
        step = .checking
        wrongAnswer = false
        let arg = String(data: (try? JSONSerialization.data(withJSONObject: [a])) ?? Data("[\"\"]".utf8), encoding: .utf8) ?? "[\"\"]"
        web.evaluateJavaScript("window.__eis && window.__eis.submit ? window.__eis.submit(\(arg)[0]) : 'form'") { [weak self] r, _ in
            MainActor.assumeIsolated {
                if r as? String != "ok" { self?.finish(.init(tone: .note, title: "Provera nije uspela", text: "Sajt se promenio, pa aplikacija ne može da upiše podatke.", link: self?.check.site.absoluteString)) }
            }
        }
        armTimeout("sajt nije odgovorio na vreme.")
    }

    fileprivate func receive(_ d: [String: Any]) {
        if ProcessInfo.processInfo.environment["EIS_CHECK_LOG"] != nil, d["type"] as? String != "captcha" { FileHandle.standardError.write(Data("check \(check.id) \(String(describing: d).prefix(400))\n".utf8)) }
        switch d["type"] as? String {
        case "ready":
            if check.question == nil, step == .connecting { submit("") }
        case "captcha":
            guard let s = d["png"] as? String, let comma = s.firstIndex(of: ","),
                  let data = Data(base64Encoded: String(s[s.index(after: comma)...])), let img = NSImage(data: data) else { return }
            captcha = img
            if step == .connecting { step = .question; timeout?.cancel() }
        case "response":
            guard step == .checking else { return }
            if let r = WebCheck.parse(check.kind, status: (d["status"] as? NSNumber)?.intValue ?? 0, body: d["body"] as? String ?? "") { finish(r) }
            else { wrong() }
        case "page":
            guard step == .checking else { return }
            if let r = WebCheck.page(check, lines: d["lines"] as? [String] ?? []) { finish(r) } else { wrong() }
        case "error":
            finish(.init(tone: .note, title: "Provera nije uspela", text: (d["text"] as? String ?? "").capitalizedFirst))
        default: break
        }
    }

    private func wrong() {
        timeout?.cancel()
        wrongAnswer = true
        step = .question
    }

    private func finish(_ r: CheckResult) { timeout?.cancel(); step = .done(r) }

    /// Screenshots: a result without asking the site.
    func show(_ r: CheckResult) { timeout?.cancel(); step = .done(r) }

    private func armTimeout(_ why: String) {
        timeout?.cancel()
        timeout = Task { [weak self] in
            try? await Task.sleep(for: .seconds(30))
            guard !Task.isCancelled, let self, self.step == .connecting || self.step == .checking else { return }
            self.step = .done(.init(tone: .note, title: "Provera nije uspela", text: why.capitalizedFirst, link: self.check.site.absoluteString))
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        MainActor.assumeIsolated { finish(.init(tone: .note, title: "Provera nije uspela", text: error.localizedDescription)) }
    }

    nonisolated func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                             for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        nil
    }
}

private extension String {
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}

// MARK: - Screen

struct ChecksView: View {
    @EnvironmentObject var monitor: CardMonitor
    /// The person states the card (or vehicle) is theirs. A new card asks again.
    @State private var own = false
    @State private var sessions: [String: CheckSession] = [:]

    private var isDemo: Bool { CommandLine.arguments.contains("--demo") }
    private var card: CardDocument? {
        guard let d = monitor.current else { return nil }
        if isDemo { return d }
        if case .read = monitor.state { return d }
        return nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(t("Provere")).font(.system(size: 26, weight: .semibold)).tracking(-0.3)
                    Text(t("Javni državni registri, sa podacima sa kartice koja je u čitaču. Aplikacija sama popunjava sajt i pokazuje odgovor."))
                        .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                if let card {
                    ownPanel(card)
                    let checks = WebCheck.all(for: card)
                    if card.kind == .id { finesRow }
                    ForEach(checks) { c in row(c) }
                    ForEach(Array(sessions.values).filter { s in !checks.contains { $0.id == s.check.id } }, id: \.check.id) { s in row(s.check) }
                    if checks.isEmpty && card.kind != .id {
                        note("Na ovoj kartici nema podataka koje registri traže.")
                    }
                    extras(card)
                } else {
                    note("Ubacite ličnu kartu, zdravstvenu knjižicu ili saobraćajnu dozvolu.")
                }
            }
            .padding(28).frame(maxWidth: 620, alignment: .leading).frame(maxWidth: .infinity)
            .animation(.easeOut(duration: 0.25), value: own)
            .animation(.easeOut(duration: 0.25), value: Array(sessions.keys).sorted())
        }
        .background {
            if let only = ProcessInfo.processInfo.environment["EIS_CHECK_SHOW"], let s = sessions[only] {
                WebShown(web: s.web).frame(width: 700, height: 600)   // debugging a check: the page in sight
            } else {
                ZStack { ForEach(Array(sessions.values), id: \.check.id) { HiddenPage(web: $0.web).frame(width: 1, height: 1) } }
                    .allowsHitTesting(false).accessibilityHidden(true)
            }
        }
        .onChangeOf(card?.id) { _, _ in own = false; sessions = [:] }
        .onChangeOf(own) { _, on in if !on { sessions = [:] } }
        .task { await demo() }
    }

    private func note(_ s: String) -> some View {
        Panel {
            Label(t(s), systemImage: "creditcard").foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func ownPanel(_ card: CardDocument) -> some View {
        Panel {
            HStack(spacing: 14) {
                Image(systemName: card.kind.symbol).font(.system(size: 24)).foregroundStyle(.secondary).frame(width: 44, height: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text(t(card.shownName)).font(.headline)
                    Text(t(card.kind.rawValue)).font(.callout).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            Divider()
            Toggle(isOn: $own) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(t(card.kind == .vehicle ? "Ovo vozilo je moje ili ga ja koristim" : "Ovo je moja kartica"))
                    Text(t("Provera tuđih podataka je kažnjiva.")).font(.caption).foregroundStyle(.secondary)
                }
            }
            .toggleStyle(.checkbox)
            .padding(.horizontal, 16).padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func header(_ symbol: String, _ title: String, _ summary: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).font(.title3).foregroundStyle(Color.brand).frame(width: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text(t(title)).fontWeight(.medium)
                Text(t(summary)).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
        }
    }

    private var finesRow: some View {
        Panel {
            HStack(alignment: .top) {
                header("banknote", "Neplaćene kazne", "Registar neplaćenih kazni Ministarstva pravde.")
                Button(t("Otvori")) { monitor.route = .fines }.buttonStyle(SoftButtonStyle())
            }
            .padding(.horizontal, 14).padding(.vertical, 12)
        }
    }

    private func row(_ c: WebCheck) -> some View {
        Panel {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    header(c.symbol, c.title, c.summary)
                    if sessions[c.id] == nil {
                        Button(t("Proveri")) { sessions[c.id] = CheckSession(c) }
                            .buttonStyle(SoftButtonStyle(prominent: own))
                            .disabled(!own)
                            .help(t(own ? "Pokreće proveru na zvaničnom sajtu." : "Prvo potvrdite da je kartica vaša."))
                    }
                }
                .padding(.horizontal, 14).padding(.vertical, 12)
                if let s = sessions[c.id] {
                    Divider()
                    CheckPanel(session: s).padding(16)
                        .transition(.opacity.combined(with: .scale(scale: 0.98, anchor: .top)))
                }
            }
        }
    }

    @ViewBuilder private func extras(_ card: CardDocument) -> some View {
        switch card.kind {
        case .id:
            ExpiryReminderRow(doc: card)
            Panel {
                VStack(alignment: .leading, spacing: 10) {
                    header("person.badge.key", "Porez, staž i drugi lični podaci",
                           "Traže prijavu ličnom kartom ili aplikacijom ConsentID, pa se otvaraju u pregledaču.")
                    HStack(spacing: 8) {
                        Button(t("Stanje poreza (ePorezi)")) { NSWorkspace.shared.open(URL(string: "https://eporezi.purs.gov.rs/")!) }
                        Button(t("Staž i matični podaci (eUprava)")) { NSWorkspace.shared.open(URL(string: "https://euprava.gov.rs/moji-podaci")!) }
                    }
                    .buttonStyle(SoftButtonStyle()).padding(.leading, 36)
                }
                .padding(.horizontal, 14).padding(.vertical, 12)
            }
        case .vehicle:
            Panel {
                VStack(alignment: .leading, spacing: 10) {
                    header("calendar.badge.clock", "Podsetnik za registraciju", "macOS podseća 30 i 7 dana pre isteka i na dan isteka.")
                    RegistrationRow(doc: card).padding(.leading, 36)
                }
                .padding(.horizontal, 14).padding(.vertical, 12)
            }
        default: EmptyView()
        }
    }

    /// --demo --show-checks [--demo-vehicle | --demo-medical] --show-check-results: every row with a sample answer.
    private func demo() async {
        let args = CommandLine.arguments
        // --start-checks: tests on the live sites. With --demo --check-sample the values are zeros, never a real person.
        if args.contains("--start-checks") {
            for _ in 0..<30 where card == nil { try? await Task.sleep(for: .milliseconds(500)) }
            guard let card else { return }
            own = true
            let list = isDemo && args.contains("--check-sample")
                ? [WebCheck.healthValid(bzk: "00000000000", lbo: "00000000000"), WebCheck.doctor(jmbg: "0000000000000", lbo: "00000000000"),
                   WebCheck.parking(plate: "BG000AA"), WebCheck.insurance(plate: "BG000AA")]
                : WebCheck.all(for: card)
            for c in list { sessions[c.id] = CheckSession(c) }
            return
        }
        guard isDemo, args.contains("--show-check-results"), let card else { return }
        own = true
        try? await Task.sleep(for: .milliseconds(300))
        for c in WebCheck.all(for: card) {
            let s = CheckSession(c)
            sessions[c.id] = s
            s.show(Self.sample(c.kind))
        }
    }

    static func sample(_ k: WebCheck.Kind) -> CheckResult {
        switch k {
        case .voter: CheckResult(tone: .good, title: "Odgovor biračkog spiska", rows: ["Upisani ste u birački spisak", "Biračko mesto: OŠ „Vladislav Ribnikar“, Krunska 8"])
        case .healthValid: CheckResult(tone: .good, title: "Knjižica je overena do 31.12.2027.", text: "Overa važi za lekara i apoteku.", rows: ["Filijala: Beograd"])
        case .doctor: CheckResult(tone: .good, title: "Izabrani lekari: 2", rows: ["Ana Marković · Opšta medicina · DZ Vračar", "Ivan Ilić · Stomatologija · DZ Vračar"])
        case .insurance: CheckResult(tone: .good, title: "Odgovor Udruženja osiguravača", rows: ["Osiguravač: Dunav osiguranje", "Polisa važi do 10.03.2027."])
        case .parking: CheckResult(tone: .bad, title: "Neplaćene dnevne karte: 1", text: "Platiti možete na sajtu Parking servisa, karticom ili IPS QR kodom.",
                                   rows: ["Zona 2, Krunska 12 · 3.400 RSD · rok 15.12.2026."], link: "https://www.parking-servis.co.rs/edpk")
        }
    }
}

/// The question (copy the picture) and the answer, in the app's own look.
private struct CheckPanel: View {
    @ObservedObject var session: CheckSession
    @State private var answer = ""
    @FocusState private var focused: Bool

    var body: some View {
        Group {
            switch session.step {
            case .connecting: waiting("Povezujem se sa sajtom…")
            case .question: question
            case .checking: waiting("Proveravam…")
            case .done(let r): result(r)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(.easeOut(duration: 0.2), value: session.step)
    }

    private func waiting(_ text: String) -> some View {
        HStack(spacing: 10) {
            ProgressView().controlSize(.small)
            Text(t(text)).foregroundStyle(.secondary)
        }
        .frame(minHeight: 36)
    }

    private var question: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(t(session.check.question ?? "")).font(.headline)
            HStack(spacing: 12) {
                if let img = session.captcha {
                    Image(nsImage: img).resizable().interpolation(.high).aspectRatio(contentMode: .fit)
                        .frame(height: 56)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.separator, lineWidth: 0.5))
                        .accessibilityLabel(t("Slika sa tekstom koji treba prepisati"))
                }
                Button { answer = ""; session.newPicture() } label: { Image(systemName: "arrow.clockwise") }
                    .buttonStyle(SoftButtonStyle())
                    .help(t("Druga slika, ako se tekst ne vidi dobro"))
            }
            HStack(spacing: 10) {
                TextField(t("Tekst sa slike"), text: $answer)
                    .textFieldStyle(.roundedBorder).font(.title3.monospaced()).frame(width: 170)
                    .focused($focused)
                    .onSubmit(send)
                Button(t("Proveri"), action: send)
                    .buttonStyle(SoftButtonStyle(prominent: true))
                    .disabled(answer.trimmingCharacters(in: .whitespaces).isEmpty)
                    .keyboardShortcut(.defaultAction)
            }
            if session.wrongAnswer {
                Label(t("Tekst nije tačan. Sajt je dao novu sliku, pokušajte ponovo."), systemImage: "exclamationmark.triangle.fill")
                    .font(.callout).foregroundStyle(.orange)
            }
        }
        .onAppear { focused = true }
        .onChangeOf(session.wrongAnswer) { _, wrong in if wrong { answer = ""; focused = true } }
    }

    private func send() {
        guard !answer.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        session.ask(answer)
        answer = ""
    }

    private func result(_ r: CheckResult) -> some View {
        let (symbol, color): (String, Color) = switch r.tone {
        case .good: ("checkmark.seal.fill", .green)
        case .bad: ("exclamationmark.octagon.fill", .red)
        case .note: ("exclamationmark.triangle.fill", .orange)
        }
        return HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol).font(.system(size: 30)).foregroundStyle(color)
            VStack(alignment: .leading, spacing: 6) {
                Text(t(r.title)).font(.title3.weight(.semibold))
                if !r.text.isEmpty { Text(t(r.text)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
                if !r.rows.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(r.rows.enumerated()), id: \.offset) { _, line in
                            Text(t(line)).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.top, 2)
                }
                HStack(spacing: 14) {
                    if let l = r.link, let url = URL(string: l) {
                        Button(t("Otvori sajt")) { NSWorkspace.shared.open(url) }.buttonStyle(SoftButtonStyle(prominent: r.tone == .bad))
                    }
                    Button(t("Proveri ponovo")) { session.again() }.buttonStyle(.link)
                }
                .padding(.top, 4)
            }
            Spacer(minLength: 0)
        }
    }
}

// MARK: - ID card expiry reminder

/// macOS reminds 60 and 14 days before the ID card expires (a new card takes a few weeks), also with the app closed.
struct ExpiryReminderRow: View {
    let doc: CardDocument
    @ObservedObject private var license = License.shared
    @State private var on = false
    @State private var message: String?

    static let days = [60, 14]
    private var expiry: Date? { WebCheck.date(doc.expiry) }
    /// "31.07.2035." with exactly one period at the end, so it can close a sentence.
    private var until: String { doc.expiry.hasSuffix(".") ? doc.expiry : doc.expiry + "." }
    private func id(_ days: Int) -> String { "id-expiry-\(doc.personalNumber.suffix(4))-\(doc.expiry)-\(days)" }

    var body: some View {
        Panel {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "calendar.badge.clock").font(.title3).foregroundStyle(Color.brand).frame(width: 24)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(t("Podsetnik pre isteka lične karte")).fontWeight(.medium)
                            Text(t(on ? "Uključen: 60 i 14 dana pre \(until)" : "Lična karta važi do \(until) macOS vas podseća 60 i 14 dana ranije."))
                                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                            if let message { Text(t(message)).font(.callout).foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true) }
                        }
                    }
                }
                Spacer(minLength: 8)
                if !license.allows(.reminder) {
                    Label(t("Paket Lični"), systemImage: "lock").font(.callout).foregroundStyle(.secondary)
                } else if on {
                    Image(systemName: "bell.fill").foregroundStyle(.green).padding(.top, 2)
                } else if expiry != nil {
                    Button(t("Podseti me")) { Task { await set() } }.buttonStyle(SoftButtonStyle())
                }
            }
            .padding(.horizontal, 14).padding(.vertical, 12)
        }
        .task(id: doc.expiry) { await load() }
    }

    private var canNotify: Bool { Bundle.main.bundleIdentifier != nil }

    private func load() async {
        guard canNotify else { return }
        let ids = Set(await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier))
        on = Self.days.contains { ids.contains(id($0)) }
    }

    private func set() async {
        guard canNotify, let expiry else { return }
        let center = UNUserNotificationCenter.current()
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else {
            message = "Obaveštenja su isključena. Uključite ih u System Settings › Notifications › eIsprava."
            return
        }
        var added = 0
        for days in Self.days {
            guard let day = Calendar.current.date(byAdding: .day, value: -days, to: expiry), day > Date() else { continue }
            var when = Calendar.current.dateComponents([.year, .month, .day], from: day)
            when.hour = 10
            let c = UNMutableNotificationContent()
            c.title = t("Lična karta ističe za \(days) dana")
            c.body = t("\(doc.fullName): lična karta važi do \(until) Zakažite novu na eUpravi ili u policijskoj upravi.")
            c.sound = .default
            try? await center.add(UNNotificationRequest(identifier: id(days), content: c, trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false)))
            added += 1
        }
        if added == 0 { message = "Lična karta ističe za manje od 14 dana. Zakažite novu što pre." }
        await load()
    }
}
