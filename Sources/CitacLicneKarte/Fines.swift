import SwiftUI
import WebKit

/// Register of unpaid fines of the Ministry of Justice (rnk.sipres.sud.rs). The site asks for a
/// captcha, so the app never searches on its own: after the card PIN it fills name, surname and
/// JMBG into the site's form, and the person types the captcha and starts the search.
/// MUP services on eUprava for traffic offences (checked 08.12.2026; without ?isNew=True the page is not found).
enum EUprava {
    static let offences = URL(string: "https://euprava.gov.rs/usluge/01038?isNew=True")!
    static let driverStatement = URL(string: "https://euprava.gov.rs/usluge/01019?isNew=True")!
}

enum FinesRegister {
    static let url = URL(string: "https://rnk.sipres.sud.rs/")!

    /// Fills the search form once the site (Angular) has drawn it, then puts the cursor in the captcha field.
    /// Values go through JSON, so quotes or backslashes in a name cannot break the script.
    static func fillScript(first: String, last: String, jmbg: String) -> String {
        let data = (try? JSONSerialization.data(withJSONObject: [first, last, jmbg])) ?? Data("[]".utf8)
        let values = String(data: data, encoding: .utf8) ?? "[]"
        return """
        (function (v) {
          var ids = ['idFIRST_NAME', 'idLAST_NAME', 'idIDENTIFICATION_NUMBER'];
          var set = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set;
          var tries = 0;
          (function fill() {
            // The JMBG field is a masked-input component: the id sits on its wrapper, not on the input.
            var els = ids.map(function (i) {
              var e = document.getElementById(i);
              return e && (e.tagName === 'INPUT' ? e : e.querySelector('input'));
            });
            if (els.some(function (e) { return !e; })) { if (++tries < 60) setTimeout(fill, 250); return; }
            els.forEach(function (e, k) {
              e.focus(); set.call(e, v[k]);
              ['input', 'change', 'blur'].forEach(function (t) { e.dispatchEvent(new Event(t, { bubbles: true })); });
            });
            var c = document.querySelector('dnt-captcha input[type=text]');
            if (c) { c.focus(); c.scrollIntoView({ block: 'center' }); }
          })();
        })(\(values));
        """
    }
}

/// Holds the web view, so the screen's buttons (fill again, print, back) can reach it.
@MainActor
final class FinesBrowser: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate {
    let web: WKWebView
    @Published var loading = true
    @Published var failed: String?
    /// The script runs after every page load, so "Nazad" and reloads keep the data filled in.
    var script = ""

    override init() {
        let config = WKWebViewConfiguration()
        // Nothing from the search stays on the Mac: no cookies, no cache.
        config.websiteDataStore = .nonPersistent()
        web = WKWebView(frame: .zero, configuration: config)
        super.init()
        web.navigationDelegate = self
        web.uiDelegate = self
        web.load(URLRequest(url: FinesRegister.url))
    }

    func fill() { web.evaluateJavaScript(script) }

    func reload() { failed = nil; loading = true; web.load(URLRequest(url: FinesRegister.url)) }

    /// The site's own print button calls window.print(), which a web view ignores; this prints the visible page.
    func print() {
        let info = NSPrintInfo.shared.copy() as! NSPrintInfo
        info.horizontalPagination = .fit
        info.verticalPagination = .automatic
        let op = web.printOperation(with: info)
        op.view?.frame = web.bounds
        if let w = web.window { op.runModal(for: w, delegate: nil, didRun: nil, contextInfo: nil) } else { op.run() }
    }

    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        MainActor.assumeIsolated { loading = false; fill() }
    }

    nonisolated func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        MainActor.assumeIsolated { loading = false; failed = error.localizedDescription }
    }

    /// Links that open a new window (instructions, infographic) go to the default browser.
    nonisolated func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                             for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = navigationAction.request.url { MainActor.assumeIsolated { _ = NSWorkspace.shared.open(url) } }
        return nil
    }
}

private struct FinesWebView: NSViewRepresentable {
    let browser: FinesBrowser
    func makeNSView(context: Context) -> WKWebView { browser.web }
    func updateNSView(_ nsView: WKWebView, context: Context) {}
}

/// The page, or what went wrong. Separate views, so they follow the browser's published state.
private struct FinesPage: View {
    @ObservedObject var browser: FinesBrowser
    var body: some View {
        if let failed = browser.failed {
            VStack(spacing: 12) {
                Label(t("Registar se ne otvara: \(failed)"), systemImage: "wifi.exclamationmark").foregroundStyle(.orange)
                Button(t("Pokušaj ponovo")) { browser.reload() }.buttonStyle(SoftButtonStyle(prominent: true))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            FinesWebView(browser: browser)
        }
    }
}

private struct FinesSpinner: View {
    @ObservedObject var browser: FinesBrowser
    var body: some View {
        if browser.loading { ProgressView().controlSize(.small) }
    }
}

struct FinesView: View {
    @EnvironmentObject var monitor: CardMonitor
    @State private var pin = ""
    @State private var working = false
    @State private var message: String?
    /// JMBG of the card whose PIN was confirmed. Another card in the reader locks the search again.
    @State private var unlockedFor: String?
    @State private var browser: FinesBrowser?
    @AppStorage("finesCyrillic") private var cyrillic = false

    private var isDemo: Bool { CommandLine.arguments.contains("--demo") }
    /// Only a Serbian ID card: the register finds foreigners by passport number, which the card does not hold.
    private var card: CardDocument? {
        guard let d = monitor.current, d.kind == .id, !d.personalNumber.isEmpty else { return nil }
        if isDemo { return d }
        switch monitor.state { case .read: return d; default: return nil }
    }
    private var unlocked: Bool { card != nil && unlockedFor == card?.personalNumber }

    var body: some View {
        if unlocked, let browser, let card { search(browser, card) } else { gate }
    }

    // MARK: Before the PIN

    private var gate: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(t("Provera kazni")).font(.system(size: 26, weight: .semibold)).tracking(-0.3)
                    Text(t("Registar neplaćenih kazni Ministarstva pravde: kazne, troškovi postupka i drugi iznosi po odlukama prekršajnih sudova. Aplikacija upisuje vaše ime, prezime i JMBG sa lične karte, a vi samo upišete odgovor sa slike."))
                        .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }

                if card == nil {
                    Label(t(monitor.current.map { $0.kind == .id } == false
                            ? "Provera radi samo sa ličnom kartom građanina Srbije. Strana lica registar pretražuje po broju pasoša."
                            : "Ubacite svoju ličnu kartu u čitač."),
                          systemImage: "creditcard").foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true)
                } else if let card {
                    Panel {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(t("Potvrdite da je kartica vaša")).font(.headline)
                            Text(t("Pretraga za drugu osobu je kažnjiva, a korišćenje tuđeg JMBG-a za pretragu je krivično delo. Zato aplikacija upisuje podatke tek posle PIN-a kartice \(card.fullName)."))
                                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                            if let n = monitor.pinTries, n < 3 {
                                Label(t(n == 0 ? "PIN je zaključan." : "Preostalo pokušaja: \(n) od 3"), systemImage: "exclamationmark.lock")
                                    .foregroundStyle(n == 0 ? Color.red : Color.orange)
                            }
                            HStack(spacing: 12) {
                                SecureField(t("PIN"), text: $pin)
                                    .textFieldStyle(.roundedBorder).font(.title3.monospacedDigit()).frame(width: 160)
                                    .onChangeOf(pin) { _, v in
                                        let digits = String(v.filter(\.isNumber).prefix(8))
                                        if digits != v { pin = digits }
                                    }
                                    .onSubmit { Task { await unlock() } }
                                Button(t("Potvrdi i otvori registar")) { Task { await unlock() } }
                                    .buttonStyle(SoftButtonStyle(prominent: true))
                                    .disabled(!CardReader.validPIN(pin) || working)
                                    .help(t("Proverava PIN na kartici. Tačan PIN vraća brojač pokušaja na 3."))
                                if working { ProgressView().controlSize(.small) }
                            }
                            if let message {
                                Label(t(message), systemImage: "exclamationmark.triangle.fill")
                                    .foregroundStyle(.red).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                Button(t("Otvori registar u pregledaču")) { NSWorkspace.shared.open(FinesRegister.url) }
                    .buttonStyle(SoftButtonStyle())
                    .help(t("Bez PIN-a: podatke upisujete sami, u svom pregledaču."))

                otherChecks
            }
            .padding(28).frame(maxWidth: 720, alignment: .leading).frame(maxWidth: .infinity)
        }
        // Screenshots: --demo --show-fines-search opens the search as if the PIN was confirmed
        .task {
            if isDemo && CommandLine.arguments.contains("--show-fines-search") { pin = "1234"; await unlock() }
        }
    }

    /// Traffic offences are kept by the police (MUP) until a case reaches a court; parking fines by city services.
    private var otherChecks: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(t("Saobraćajni prekršaji i parking")).font(.headline)
            Panel {
                info("car", "Saobraćajni prekršaji",
                     "Pregled na eUpravi: svi prekršaji iz evidencije MUP-a, aktuelni i završeni, sa iznosom i rokom za uplatu, kaznenim poenima i zabranom upravljanja vozilom. Prijava ličnom kartom (deo Prijava na portale) ili aplikacijom ConsentID.") {
                    Button(t("Otvori pregled")) { NSWorkspace.shared.open(EUprava.offences) }
                        .buttonStyle(SoftButtonStyle())
                        .help(t("eUprava, usluga MUP-a „Pregled saobraćajnih prekršaja“"))
                }
                Divider().padding(.leading, 44)
                info("person.fill.questionmark", "Ko je vozio",
                     "Kada MUP traži da se vlasnik vozila izjasni ko je vozio u vreme prekršaja, poziv stiže u eSanduče na eUpravi. Odgovor se daje na eUpravi i potpisuje elektronski.") {
                    Button(t("Otvori izjašnjenje")) { NSWorkspace.shared.open(EUprava.driverStatement) }
                        .buttonStyle(SoftButtonStyle())
                        .help(t("eUprava, usluga MUP-a „Izjašnjenje o upravljanju vozilom u vreme saobraćajnog prekršaja“"))
                }
                Divider().padding(.leading, 44)
                info("clock.badge.checkmark", "Pola kazne u roku od 8 dana",
                     "Ko u roku od 8 dana od prijema prekršajnog naloga plati polovinu kazne, prihvatio je odgovornost i postupak je završen (član 173 Zakona o prekršajima). Poziv za plaćanje i uputstvo stižu u eSanduče.") { EmptyView() }
                Divider().padding(.leading, 44)
                info("parkingsign", "Kazne za parking",
                     "Vode se po registarskoj oznaci vozila, kod parking servisa grada gde je kazna izdata.") { EmptyView() }
            }
        }
    }

    private func info<B: View>(_ symbol: String, _ title: String, _ text: String, @ViewBuilder button: () -> B) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).font(.title3).foregroundStyle(.secondary).frame(width: 20)
            VStack(alignment: .leading, spacing: 3) {
                Text(t(title)).fontWeight(.medium)
                Text(t(text)).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            button()
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
    }

    // MARK: After the PIN

    private func search(_ browser: FinesBrowser, _ card: CardDocument) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(t("Provera kazni: \(card.fullName)")).font(.headline)
                    Text(t("Upišite odgovor sa slike (zbir dva broja) i kliknite Pretraga. Ako nema neplaćenih kazni, registar javlja da nema rezultata."))
                        .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                FinesSpinner(browser: browser)
                Picker(t("Pismo imena"), selection: $cyrillic) {
                    Text(t("Latinica")).tag(false)
                    Text(t("Ćirilica")).tag(true)
                }
                .pickerStyle(.segmented).labelsHidden().fixedSize().tint(Color.brand)
                .help(t("Kojim pismom se upisuju ime i prezime. Ako pretraga ne nađe ništa, probajte drugo pismo."))
                Button { browser.fill() } label: { Image(systemName: "arrow.uturn.backward") }
                    .buttonStyle(SoftButtonStyle()).help(t("Upiši podatke ponovo"))
                Button { browser.print() } label: { Image(systemName: "printer") }
                    .buttonStyle(SoftButtonStyle()).help(t("Štampaj stranicu (rezultat ili uplatnice)"))
                Button(t("Zaključaj")) { lock() }
                    .buttonStyle(SoftButtonStyle()).help(t("Zatvara pretragu. Za novu pretragu ponovo se traži PIN."))
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
            Divider()
            FinesPage(browser: browser)
        }
        .onChangeOf(cyrillic) { _, _ in prepare(browser, card); browser.fill() }
        // Card taken out or replaced: close the search right away.
        .onChangeOf(monitor.current?.personalNumber) { _, _ in lock() }
    }

    private func prepare(_ b: FinesBrowser, _ card: CardDocument) {
        let s: (String) -> String = cyrillic ? Script.cyrillic : Script.latin
        b.script = FinesRegister.fillScript(first: s(card.givenName), last: s(card.surname), jmbg: card.personalNumber)
    }

    private func unlock() async {
        guard let card, CardReader.validPIN(pin) else { return }
        working = true
        defer { working = false }
        do {
            if !isDemo { try await monitor.withCard { try await $0.verifyPIN(pin) } }
            pin = ""; message = nil
            let b = FinesBrowser()
            prepare(b, card)
            browser = b
            unlockedFor = card.personalNumber
        } catch {
            message = error.localizedDescription
        }
        if !isDemo { monitor.pinTries = try? await monitor.withCard { try await $0.pinTriesLeft() } }
    }

    private func lock() { unlockedFor = nil; browser = nil; pin = "" }
}
