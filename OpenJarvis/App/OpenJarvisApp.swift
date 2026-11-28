import SwiftUI
import WebKit

@main
struct OpenJarvisApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
        }
    }
}

/// Normalises whatever the user typed ("192.168.1.5:8000", "my-mac.local", full URL) into a URL.
func normalizeServerURL(_ raw: String) -> URL? {
    var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !s.isEmpty else { return nil }
    if !s.lowercased().hasPrefix("http://") && !s.lowercased().hasPrefix("https://") {
        s = "http://" + s
    }
    guard let url = URL(string: s), url.host != nil else { return nil }
    return url
}

struct RootView: View {
    @AppStorage("serverURL") private var serverURL: String = ""
    @State private var draft: String = ""
    @State private var reloadToken = 0

    var body: some View {
        if let url = normalizeServerURL(serverURL) {
            ZStack(alignment: .topTrailing) {
                WebContainer(url: url, reloadToken: reloadToken)
                    .ignoresSafeArea(edges: .bottom)
                Menu {
                    Button("Reload") { reloadToken += 1 }
                    Button("Change server…", role: .destructive) {
                        draft = serverURL
                        serverURL = ""
                    }
                } label: {
                    Image(systemName: "ellipsis.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(.white.opacity(0.55))
                        .padding(10)
                }
            }
            .background(Color(red: 0.086, green: 0.086, blue: 0.094).ignoresSafeArea())
        } else {
            SetupView(draft: $draft) { serverURL = draft }
        }
    }
}

struct SetupView: View {
    @Binding var draft: String
    var onConnect: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "waveform.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(.tint)
            Text("OpenJarvis").font(.largeTitle.bold())
            Text("Connect to your OpenJarvis server.\nOn your computer run:\n  jarvis serve --host 0.0.0.0\nthen enter its address below (for example 192.168.1.20:8000).")
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            TextField("http://192.168.1.20:8000", text: $draft)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.URL)
                .padding(12)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10))
                .submitLabel(.go)
                .onSubmit { if normalizeServerURL(draft) != nil { onConnect() } }
            Button(action: onConnect) {
                Text("Connect").frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .disabled(normalizeServerURL(draft) == nil)
            Spacer()
            Text("Unofficial iOS client for the open-source OpenJarvis project (Apache-2.0).")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(24)
    }
}

struct WebContainer: UIViewRepresentable {
    let url: URL
    let reloadToken: Int

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let cfg = WKWebViewConfiguration()
        cfg.allowsInlineMediaPlayback = true
        cfg.mediaTypesRequiringUserActionForPlayback = []
        cfg.websiteDataStore = .default()
        let web = WKWebView(frame: .zero, configuration: cfg)
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 0.086, green: 0.086, blue: 0.094, alpha: 1)
        web.scrollView.backgroundColor = web.backgroundColor
        web.allowsBackForwardNavigationGestures = true
        web.navigationDelegate = context.coordinator
        context.coordinator.lastToken = reloadToken
        web.load(URLRequest(url: url))
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        if context.coordinator.lastToken != reloadToken {
            context.coordinator.lastToken = reloadToken
            web.load(URLRequest(url: url))
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var lastToken = 0

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            let msg = error.localizedDescription
                .replacingOccurrences(of: "<", with: "&lt;")
            let html = """
            <html><head><meta name='viewport' content='width=device-width,initial-scale=1'></head>
            <body style='background:#161618;color:#ddd;font-family:-apple-system;padding:40px;text-align:center'>
            <h2>Can't reach server</h2><p>\(msg)</p>
            <p>Check that <code>jarvis serve --host 0.0.0.0</code> is running and the address is right,
            then use the ⋯ menu to reload or change server.</p></body></html>
            """
            webView.loadHTMLString(html, baseURL: nil)
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            // Open links to other hosts in Safari.
            if navigationAction.navigationType == .linkActivated,
               let u = navigationAction.request.url,
               let host = u.host, host != webView.url?.host {
                UIApplication.shared.open(u)
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }
    }
}
