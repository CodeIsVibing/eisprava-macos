import AppKit
import WebKit

// MARK: - Recording an official service before the app drives it unseen

/// `--record-flow [url]`: a visible web view for mapping an official service (eZakazivanje first) before
/// the app runs it as a hidden page. The person logs in and clicks through; the recorder writes what each
/// page holds (fields, buttons, headings) and the shape of every XHR/fetch answer, never the values:
/// strings and numbers become their type, digit runs and the card holder's name are masked.
/// Output: ~/Documents/eIsprava snimci tokova/<time>.jsonl, chmod 600. Login with the ID card works:
/// the page asks for a client certificate and gets the one the app's card driver publishes.
@MainActor
enum FlowRecorder {
    static let folder = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Documents/eIsprava snimci tokova", isDirectory: true)

    private static var keep: [AnyObject] = []

    static func run(url: URL) -> Never {
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        let log = FlowLog()
        let recorder = Recorder(log: log, names: holderNames())
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1200, height: 900),
                              styleMask: [.titled, .closable, .resizable, .miniaturizable], backing: .buffered, defer: false)
        window.title = "eIsprava · snimanje toka (bez vaših podataka, ništa se ne šalje)"
        window.contentView = recorder.web
        window.center()
        window.delegate = recorder
        window.makeKeyAndOrderFront(nil)
        keep = [log, recorder, window]
        print("Snimam u:", log.url.path)
        log.write(["type": "start", "url": recorder.redactURL(url.absoluteString)])
        recorder.web.load(URLRequest(url: url))
        app.activate(ignoringOtherApps: true)
        app.run()
        exit(0)
    }

    /// Words of the card holder's name from the login certificate, to mask them in page text.
    static func holderNames() -> [String] {
        guard let (identity, _) = CertificateAutoSelect.cardIdentity() else { return [] }
        var cert: SecCertificate?
        SecIdentityCopyCertificate(identity, &cert)
        guard let cert, let summary = SecCertificateCopySubjectSummary(cert) as String? else { return [] }
        let words = summary.split { !$0.isLetter }.map(String.init).filter { $0.count >= 3 }
        return Array(Set(words + words.map { Script.cyrillic($0) }))
    }
}

/// One JSON object per line, appended as it happens.
@MainActor
final class FlowLog {
    let url: URL
    private let handle: FileHandle?
    private let start = Date()

    init() {
        let fm = FileManager.default
        try? fm.createDirectory(at: FlowRecorder.folder, withIntermediateDirectories: true)
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd HH.mm.ss"
        url = FlowRecorder.folder.appendingPathComponent("tok \(f.string(from: Date())).jsonl")
        fm.createFile(atPath: url.path, contents: nil, attributes: [.posixPermissions: 0o600])
        handle = try? FileHandle(forWritingTo: url)
    }

    func write(_ entry: [String: Any]) {
        var e = entry
        e["ms"] = Int((Date().timeIntervalSince(start) * 1000).rounded())
        guard let data = try? JSONSerialization.data(withJSONObject: e, options: [.sortedKeys]) else { return }
        handle?.write(data + Data("\n".utf8))
    }
}

@MainActor
private final class Recorder: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler, NSWindowDelegate {
    let web: WKWebView
    private let log: FlowLog
    private var names: [String]

    init(log: FlowLog, names: [String]) {
        self.log = log
        self.names = names
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        config.userContentController.addUserScript(Self.script(names))
        web = WKWebView(frame: .zero, configuration: config)
        super.init()
        config.userContentController.add(self, name: "rec")
        web.navigationDelegate = self
        web.uiDelegate = self
    }

    private static func script(_ names: [String]) -> WKUserScript {
        let list = (try? JSONSerialization.data(withJSONObject: names)).map { String(decoding: $0, as: UTF8.self) } ?? "[]"
        return WKUserScript(source: "window.__eisNames = \(list);\n" + FlowRecorderScript.source, injectionTime: .atDocumentStart, forMainFrameOnly: false)
    }

    func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
        guard var d = message.body as? [String: Any] else { return }
        d["frame"] = message.frameInfo.isMainFrame ? "main" : (message.frameInfo.request.url?.host ?? "frame")
        log.write(d)
    }

    /// Path digits masked, query values dropped: ids in addresses can be personal.
    func redactURL(_ s: String) -> String {
        guard var c = URLComponents(string: s) else { return "?" }
        c.path = c.path.replacingOccurrences(of: #"\d{3,}"#, with: "#", options: .regularExpression)
        c.queryItems = c.queryItems?.map { URLQueryItem(name: $0.name, value: $0.value == nil ? nil : "…") }
        c.fragment = c.fragment.map { $0.replacingOccurrences(of: #"\d{3,}"#, with: "#", options: .regularExpression) }
        return c.string ?? "?"
    }

    func webView(_ webView: WKWebView, respondTo challenge: URLAuthenticationChallenge) async
        -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        let space = challenge.protectionSpace
        guard space.authenticationMethod == NSURLAuthenticationMethodClientCertificate else { return (.performDefaultHandling, nil) }
        let card = CertificateAutoSelect.cardIdentity()
        log.write(["type": "client-certificate", "host": space.host, "card": card != nil])
        // At start the card may not have been ready: take the name now, for every page after the login.
        if names.isEmpty, card != nil {
            names = FlowRecorder.holderNames()
            let ucc = web.configuration.userContentController
            ucc.removeAllUserScripts()
            ucc.addUserScript(Self.script(names))
        }
        guard let card else { return (.performDefaultHandling, nil) }
        return (.useCredential, URLCredential(identity: card.identity, certificates: nil, persistence: .forSession))
    }

    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        MainActor.assumeIsolated { log.write(["type": "loaded", "url": redactURL(webView.url?.absoluteString ?? "")]) }
    }

    nonisolated func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        MainActor.assumeIsolated { log.write(["type": "error", "error": (error as NSError).domain + " \((error as NSError).code)"]) }
    }

    func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse) async -> WKNavigationResponsePolicy {
        log.write(["type": "navigation", "url": redactURL(response.response.url?.absoluteString ?? ""),
                   "status": (response.response as? HTTPURLResponse)?.statusCode ?? 0, "main": response.isForMainFrame])
        return .allow
    }

    /// Windows the page opens load here, so the flow stays in one place.
    nonisolated func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                             for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        MainActor.assumeIsolated {
            log.write(["type": "popup", "url": redactURL(navigationAction.request.url?.absoluteString ?? "")])
            webView.load(navigationAction.request)
        }
        return nil
    }

    func windowWillClose(_ notification: Notification) {
        log.write(["type": "end"])
        print("Gotovo:", log.url.path)
        exit(0)
    }
}

/// Runs in every frame from document start. Posts page structure and XHR/fetch shapes to the app.
enum FlowRecorderScript {
    static let source = #"""
(() => {
  if (window.__eisRec) return; window.__eisRec = true;
  const noise = /google-analytics|analytics\.google|googletagmanager|doubleclick|hotjar|clarity\.ms/;
  const post = (m) => { if (m.type === 'xhr' && noise.test(m.url)) return; try { window.webkit.messageHandlers.rec.postMessage(m); } catch (e) {} };
  const names = (window.__eisNames || []).filter(n => n.length >= 3);
  const esc = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  const red = (s) => {
    if (s == null) return null;
    let t = String(s).replace(/\s+/g, ' ').trim().slice(0, 120);
    t = t.replace(/[\w.+-]+@[\w-]+\.[\w.]+/g, '@').replace(/\d{3,}/g, '#');
    for (const n of names) t = t.replace(new RegExp(esc(n), 'gi'), 'IME');
    return t;
  };
  const redUrl = (u) => {
    try {
      const x = new URL(u, location.href);
      const q = [...x.searchParams.keys()].map(k => k + '=…').join('&');
      return x.origin + x.pathname.replace(/\d{3,}/g, '#') + (q ? '?' + q : '');
    } catch (e) { return '?'; }
  };
  // Values never leave: only types, counts and keys.
  const shape = (v, d = 0) => {
    if (v === null) return null;
    if (typeof v === 'boolean') return 'bool';
    if (typeof v === 'number') return 'num';
    if (typeof v === 'string') {
      // Some services send JSON inside a string (station lists, form configuration): shape it too.
      if (v.length > 20 && /^\s*[\[{]/.test(v)) { try { return { jsonString: shape(JSON.parse(v), d + 1) }; } catch (e) {} }
      return 'str' + (v.length ? ':' + v.length : ':0');
    }
    if (d > 6) return '…';
    if (Array.isArray(v)) return v.length ? { array: v.length, item: shape(v[0], d + 1) } : { array: 0 };
    if (typeof v === 'object') { const o = {}; for (const k of Object.keys(v).slice(0, 60)) o[red(k)] = shape(v[k], d + 1); return o; }
    return typeof v;
  };
  const bodyShape = (b) => {
    if (b == null) return null;
    if (typeof b === 'string') {
      try { return { json: shape(JSON.parse(b)) }; } catch (e) {}
      if (/^[\w%.\-\[\]]+=/.test(b)) return { form: b.split('&').map(p => red(decodeURIComponent(p.split('=')[0]))) };
      return 'text:' + b.length;
    }
    if (b instanceof URLSearchParams) return { form: [...b.keys()].map(red) };
    if (typeof FormData !== 'undefined' && b instanceof FormData) return { form: [...b.keys()].map(red) };
    return typeof b;
  };
  const answerShape = (text, type) => {
    if (/json/i.test(type || '') || /^\s*[\[{"]/.test(text || '')) { try { return { json: shape(JSON.parse(text)) }; } catch (e) {} }
    return (type || 'text').split(';')[0] + ':' + (text || '').length;
  };

  const ofetch = window.fetch;
  if (ofetch) window.fetch = function (input, init) {
    const url = typeof input === 'string' ? input : (input && input.url) || '';
    const method = (init && init.method) || (input && input.method) || 'GET';
    const sent = bodyShape(init && init.body);
    return ofetch.apply(this, arguments).then(r => {
      r.clone().text().then(t => post({ type: 'xhr', via: 'fetch', method, url: redUrl(url), status: r.status,
        request: sent, answer: answerShape(t, r.headers.get('content-type')) })).catch(() => {});
      return r;
    });
  };
  const XO = XMLHttpRequest.prototype.open, XS = XMLHttpRequest.prototype.send;
  XMLHttpRequest.prototype.open = function (m, u) { this.__eis = { method: m, url: u }; return XO.apply(this, arguments); };
  XMLHttpRequest.prototype.send = function (b) {
    const info = this.__eis || {}; const sent = bodyShape(b);
    this.addEventListener('loadend', () => {
      let text = ''; try { text = (this.responseType === '' || this.responseType === 'text') ? this.responseText : ''; } catch (e) {}
      post({ type: 'xhr', via: 'xhr', method: info.method, url: redUrl(info.url || ''), status: this.status,
        request: sent, answer: answerShape(text, this.getResponseHeader('content-type')) });
    });
    return XS.apply(this, arguments);
  };

  const labelOf = (el) => {
    if (el.id) { const l = document.querySelector('label[for="' + CSS.escape(el.id) + '"]'); if (l) return red(l.innerText); }
    const p = el.closest('label'); return p ? red(p.innerText) : null;
  };
  const visible = (el) => !!(el.offsetWidth || el.offsetHeight || el.getClientRects().length);
  let last = '';
  const snapshot = () => {
    if (!document.body) return;
    const all = (sel) => [...document.querySelectorAll(sel)].slice(0, 120);
    const page = {
      type: 'page', url: redUrl(location.href), title: red(document.title),
      headings: all('h1,h2,h3,legend').filter(visible).map(h => red(h.innerText)).filter(Boolean),
      fields: all('input,textarea').filter(e => e.type !== 'hidden').map(e => ({
        tag: e.tagName.toLowerCase(), type: e.type || null, name: e.name || null, id: e.id || null,
        placeholder: red(e.placeholder) || null, label: labelOf(e), aria: red(e.getAttribute('aria-label')),
        required: e.required || undefined, visible: visible(e) })),
      hidden: all('input[type=hidden]').map(e => e.name || e.id).filter(Boolean),
      selects: all('select').map(e => ({ name: e.name || null, id: e.id || null, label: labelOf(e), options: e.options.length, visible: visible(e) })),
      buttons: all('button,input[type=submit],input[type=button],[role=button]').filter(visible).map(b => ({
        text: red(b.innerText || b.value || b.getAttribute('aria-label')), id: b.id || null, type: b.type || null })),
      links: all('a[href]').filter(visible).map(a => ({ text: a.closest('.egov-user') ? 'IME' : red(a.innerText), href: redUrl(a.getAttribute('href')) })).filter(a => a.text).slice(0, 60),
      captcha: all('img').filter(i => /captcha/i.test(i.id + ' ' + i.className + ' ' + i.src)).map(i => i.id || i.className || 'img').slice(0, 5),
      iframes: all('iframe').map(f => redUrl(f.src || '')),
    };
    const sig = JSON.stringify(page);
    if (sig !== last) { last = sig; post(page); }
  };
  let timer = null;
  const later = () => { clearTimeout(timer); timer = setTimeout(snapshot, 1200); };
  document.addEventListener('DOMContentLoaded', () => { snapshot(); new MutationObserver(later).observe(document.body, { childList: true, subtree: true, attributes: false }); });
  window.addEventListener('load', later);
  document.addEventListener('click', (e) => {
    const t = e.target.closest('button,a,input,select,label,[role=button],[role=option],li,td') || e.target;
    // What a person typed or picked is a value: input and select clicks keep only their name.
    const account = !!t.closest('.egov-user, [class*=user-name], [class*=username]');
    const typed = account || t.tagName === 'SELECT' || t.tagName === 'TEXTAREA' || (t.tagName === 'INPUT' && !/^(submit|button)$/i.test(t.type));
    post({ type: 'click', tag: t.tagName.toLowerCase(), id: t.id || null, name: t.getAttribute('name'),
      text: typed ? null : red((t.innerText || t.value || '').slice(0, 60)), cls: (t.className && String(t.className).slice(0, 80)) || null });
  }, true);
})();
"""#
}
