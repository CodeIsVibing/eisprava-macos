import SwiftUI
import WebKit

// ePorezi and eUprava inside the app: the eID login (ConsentID) and the portal page open in a panel,
// not in a browser. One eID login covers both portals until the app quits; nothing stays on the Mac.

enum Portal: String, CaseIterable, Identifiable {
    case ePorezi, eUprava
    var id: String { rawValue }

    var title: String { self == .ePorezi ? "Stanje poreza (ePorezi)" : "Staž i matični podaci (eUprava)" }
    var summary: String {
        self == .ePorezi ? "Poreska uprava: poreska kartica, rešenja i poresko sanduče."
                         : "Podaci iz javnih registara i staž osiguranja."
    }
    var symbol: String { self == .ePorezi ? "building.columns" : "person.text.rectangle" }
    var host: String { self == .ePorezi ? "eporezi.purs.gov.rs" : "euprava.gov.rs" }
    /// Where the login starts. ePorezi builds a fresh eID link on its login page; eUprava redirects straight to eID.
    var start: URL { URL(string: self == .ePorezi ? "https://eporezi.purs.gov.rs/user/login.html" : "https://euprava.gov.rs/ssologin")! }
    /// The page to open once logged in, when the portal lands elsewhere.
    var target: URL? { self == .ePorezi ? nil : URL(string: "https://euprava.gov.rs/moji-podaci") }
}

@MainActor
private final class PortalMessages: NSObject, WKScriptMessageHandler {
    weak var session: PortalSession?
    func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let d = message.body as? [String: Any] else { return }
        session?.receive(d)
    }
}

@MainActor
final class PortalSession: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate {
    enum Step: Equatable { case connecting, login, ready, failed(String) }

    static let eidHost = "prijava.eid.gov.rs"
    /// Shared by both portals for the eID single sign-on; in memory only, gone when the app quits.
    static let store = WKWebsiteDataStore.nonPersistent()
    static let usernameKey = "eidUsername"

    let portal: Portal
    let web: WKWebView
    @Published private(set) var step: Step = .connecting {
        didSet { if ProcessInfo.processInfo.environment["EIS_PORTAL_LOG"] != nil { FileHandle.standardError.write(Data("portal \(portal.rawValue) step=\(step)\n".utf8)) } }
    }
    private var sawEID = false
    private var timeout: Task<Void, Never>?

    init(_ portal: Portal) {
        self.portal = portal
        let config = WKWebViewConfiguration()
        config.websiteDataStore = Self.store
        let messages = PortalMessages()
        config.userContentController.add(messages, name: "portal")
        let user = UserDefaults.standard.string(forKey: Self.usernameKey) ?? ""
        let saved = String(data: (try? JSONSerialization.data(withJSONObject: [user])) ?? Data("[\"\"]".utf8), encoding: .utf8) ?? "[\"\"]"
        config.userContentController.addUserScript(WKUserScript(source: "window.__eidUser=\(saved)[0];", injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController.addUserScript(WKUserScript(source: Self.script, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        web = WKWebView(frame: NSRect(x: 0, y: 0, width: 760, height: 620), configuration: config)
        super.init()
        messages.session = self
        web.navigationDelegate = self
        web.uiDelegate = self
        // A login in the other panel covers this one too: start again and eID lets it through
        NotificationCenter.default.addObserver(forName: Self.loggedIn, object: nil, queue: .main) { [weak self] n in
            MainActor.assumeIsolated { if let self, n.object as? PortalSession !== self, self.step == .login { self.load() } }
        }
        load()
    }

    static let loggedIn = Notification.Name("eIspravaEIDLoggedIn")

    func load() {
        sawEID = false
        step = .connecting
        web.load(URLRequest(url: portal.start))
        timeout?.cancel()
        timeout = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 30_000_000_000)
            guard let self, !Task.isCancelled, self.step == .connecting else { return }
            self.step = .failed("Portal se ne javlja. Proverite internet vezu.")
        }
    }

    /// Ends the eID login for both portals: the shared cookies are removed.
    static func logout() async {
        await store.removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast)
    }

    /// eID page: open the ConsentID tab, fill the saved username, send it once; remember the username the person sends.
    /// Portal pages: with EIS_PORTAL_LOG set, report the page structure (paths and table headings, never values).
    static let script = """
    (function(){
      var post=function(m){try{webkit.messageHandlers.portal.postMessage(m)}catch(e){}};
      if(location.hostname==='\(eidHost)'){
        var u=document.getElementById('usernameCid'); if(!u) return;
        var pane=u.closest('.tab-pane'); if(pane&&pane.id){var a=document.querySelector('a[href="#'+pane.id+'"]'); if(a) a.click();}
        var b=document.getElementById('aetButtonCID');
        if(b) b.addEventListener('click',function(){post({type:'user',value:u.value})},true);
        if(window.__eidUser&&!u.value){u.value=window.__eidUser; if(b&&!sessionStorage.__eisSent){sessionStorage.__eisSent='1'; b.click();}}
        return;
      }
      var links=[].slice.call(document.querySelectorAll('a[href]')).map(function(a){try{var x=new URL(a.href);return x.host===location.host?x.pathname:''}catch(e){return ''}}).filter(function(p,i,s){return p&&s.indexOf(p)===i}).slice(0,80);
      var th=[].slice.call(document.querySelectorAll('th')).map(function(e){return e.innerText.trim().slice(0,40)}).slice(0,40);
      post({type:'shape',path:location.pathname,title:document.title,links:links,tables:document.querySelectorAll('table').length,th:th,forms:document.forms.length});
    })();
    """

    fileprivate func receive(_ d: [String: Any]) {
        switch d["type"] as? String {
        case "user":
            let v = (d["value"] as? String ?? "").trimmingCharacters(in: .whitespaces)
            if !v.isEmpty { UserDefaults.standard.set(v, forKey: Self.usernameKey) }
        case "shape":
            guard ProcessInfo.processInfo.environment["EIS_PORTAL_LOG"] != nil else { return }
            // Long digit runs (JMBG, PIB, account numbers) are masked before anything is written
            func mask(_ s: Any?) -> String { "\(s ?? "")".replacingOccurrences(of: "[0-9]{5,}", with: "#", options: .regularExpression) }
            let links = (d["links"] as? [String] ?? []).map(mask).joined(separator: " ")
            let th = (d["th"] as? [String] ?? []).map(mask).joined(separator: " | ")
            FileHandle.standardError.write(Data("portal \(portal.rawValue) path=\(mask(d["path"])) title=\(mask(d["title"])) forms=\(d["forms"] ?? 0) tables=\(d["tables"] ?? 0)\n  th: \(th)\n  links: \(links)\n".utf8))
        default: break
        }
    }

    private func finished(_ url: URL?) {
        guard let url, let host = url.host else { return }
        if host == Self.eidHost {
            timeout?.cancel()
            step = .login
            return
        }
        guard host.hasSuffix(portal.host) else { return }
        let onLogin = url.path.lowercased().contains("login")
        if !sawEID {
            // ePorezi: follow the eID link the login page just built (it carries a fresh PKCE challenge)
            guard portal == .ePorezi, onLogin else { return }
            web.evaluateJavaScript("(document.querySelector('a[href*=\"\(Self.eidHost)/oauth2/authorize\"]')||{}).href||''") { [weak self] r, _ in
                MainActor.assumeIsolated {
                    guard let self else { return }
                    if let s = r as? String, let link = URL(string: s), link.host == Self.eidHost {
                        self.web.load(URLRequest(url: link))
                    } else {
                        self.step = .failed("ePorezi je promenio stranicu za prijavu, pa aplikacija ne nalazi prijavu preko eID.")
                    }
                }
            }
            return
        }
        if onLogin {
            step = .failed("Prijava nije uspela. Pokušajte ponovo.")
            return
        }
        timeout?.cancel()
        guard step != .ready else { return }
        // eID can send the page back without a login (expired or cancelled); eUprava then still offers its login link
        web.evaluateJavaScript("!!document.querySelector('a[href*=\"ssologin\"]')") { [weak self] r, _ in
            MainActor.assumeIsolated {
                guard let self, self.step != .ready else { return }
                if r as? Bool == true { self.step = .failed("Prijava nije završena. Pokušajte ponovo."); return }
                self.step = .ready
                NotificationCenter.default.post(name: Self.loggedIn, object: self)
                if let target = self.portal.target, url.path != target.path { self.web.load(URLRequest(url: target)) }
            }
        }
    }

    nonisolated func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
        await MainActor.run { if action.request.url?.host == Self.eidHost { sawEID = true } }
        return .allow
    }

    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        MainActor.assumeIsolated { finished(webView.url) }
    }

    nonisolated func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        let code = (error as NSError).code
        guard code != NSURLErrorCancelled else { return }
        MainActor.assumeIsolated { if step == .connecting { step = .failed("Portal se ne javlja. Proverite internet vezu.") } }
    }

    /// Links that open a new window open in the same panel.
    nonisolated func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                             for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        MainActor.assumeIsolated { if action.targetFrame == nil { webView.load(action.request) } }
        return nil
    }
}

struct PortalView: NSViewRepresentable {
    let web: WKWebView
    func makeNSView(context: Context) -> WKWebView { web }
    func updateNSView(_ nsView: WKWebView, context: Context) {}
}

/// One portal on the checks screen: the login and then the portal page, inside the app.
struct PortalRow: View {
    let portal: Portal
    @State private var session: PortalSession?

    var body: some View {
        Panel {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: portal.symbol).font(.title3).foregroundStyle(Color.brand).frame(width: 24)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(t(portal.title)).fontWeight(.medium)
                        Text(t(portal.summary)).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    if session == nil {
                        Button(t("Prijavi se")) { session = PortalSession(portal) }
                            .buttonStyle(SoftButtonStyle(prominent: true))
                            .help(t("Prijava preko eID portala, aplikacijom ConsentID na telefonu."))
                    } else {
                        Button(t("Zatvori")) { session = nil }.buttonStyle(SoftButtonStyle())
                    }
                }
                .padding(.horizontal, 14).padding(.vertical, 12)
                if let session {
                    Divider()
                    PortalPanel(session: session).padding(16)
                        .transition(.opacity.combined(with: .scale(scale: 0.98, anchor: .top)))
                }
            }
        }
        .animation(.easeOut(duration: 0.22), value: session == nil)
        .onAppear { if CommandLine.arguments.contains("--open-\(portal.rawValue.lowercased())") { session = PortalSession(portal) } }
    }
}

private struct PortalPanel: View {
    @ObservedObject var session: PortalSession

    private var visible: Bool { session.step == .login || session.step == .ready }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch session.step {
            case .connecting:
                HStack(spacing: 10) { ProgressView().controlSize(.small); Text(t("Otvaram prijavu…")).foregroundStyle(.secondary) }
            case .login:
                Label(t("Izaberite ConsentID, upišite korisničko ime za eID i odobrite prijavu na telefonu. Aplikacija pamti korisničko ime za sledeći put."),
                      systemImage: "iphone.radiowaves.left.and.right")
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            case .ready:
                Label(t("Prijavljeni ste. Prijava važi dok je aplikacija otvorena."), systemImage: "checkmark.seal")
                    .font(.callout).foregroundStyle(.secondary)
            case .failed(let message):
                Label(t(message), systemImage: "exclamationmark.triangle").foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                Button(t("Pokušaj ponovo")) { session.load() }.buttonStyle(SoftButtonStyle())
            }
            PortalView(web: session.web)
                .frame(height: visible ? 560 : 1)
                .opacity(visible ? 1 : 0)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay { if visible { RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(.separator) } }
                .allowsHitTesting(visible)
                .accessibilityHidden(!visible)
            if session.step == .ready {
                Button(t("Odjavi se sa eID")) { Task { await PortalSession.logout(); session.load() } }
                    .buttonStyle(SoftButtonStyle())
                    .help(t("Briše prijavu za ePorezi i eUpravu iz memorije aplikacije."))
            }
        }
        .animation(.easeOut(duration: 0.22), value: session.step)
    }
}
