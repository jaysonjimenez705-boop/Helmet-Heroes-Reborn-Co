import SwiftUI
import WebKit

struct ContentView: View {
    @State private var webView: WKWebView?

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                GameWebView(webView: $webView)
                    .ignoresSafeArea(edges: [.top, .bottom])

                TouchController { key, isDown in
                    sendKey(key, isDown: isDown)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, max(geometry.safeAreaInsets.bottom, 12) + 12)
            }
            .background(Color.black)
        }
        .preferredColorScheme(.dark)
    }

    private func sendKey(_ key: String, isDown: Bool) {
        guard let webView else { return }

        let eventType = isDown ? "keydown" : "keyup"

        let js = """
        (() => {
            const key = \(key.jsQuoted);
            const eventType = "\(eventType)";
            const codeMap = {
                ArrowUp: "ArrowUp",
                ArrowDown: "ArrowDown",
                ArrowLeft: "ArrowLeft",
                ArrowRight: "ArrowRight",
                " ": "Space",
                z: "KeyZ",
                x: "KeyX"
            };

            document.dispatchEvent(new KeyboardEvent(eventType, {
                key: key,
                code: codeMap[key] || key,
                bubbles: true,
                cancelable: true
            }));
        })();
        """

        webView.evaluateJavaScript(js, completionHandler: nil)
    }
}

private extension String {
    var jsQuoted: String {
        let data = try? JSONSerialization.data(withJSONObject: [self])
        let array = data.flatMap {
            String(data: $0, encoding: .utf8)
        } ?? "[\"\"]"

        return String(array.dropFirst().dropLast())
    }
}

struct GameWebView: UIViewRepresentable {
    @Binding var webView: WKWebView?

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView(frame: .zero)

        view.isOpaque = false
        view.backgroundColor = .black
        view.scrollView.isScrollEnabled = true

        view.navigationDelegate = context.coordinator
        view.uiDelegate = context.coordinator

        context.coordinator.webView = view

        view.load(URLRequest(
            url: URL(string: "https://www.helmet-heroes.com/")!
        ))

        DispatchQueue.main.async {
            webView = view
        }

        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        weak var webView: WKWebView?

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {

            if navigationAction.targetFrame == nil {
                webView.load(navigationAction.request)
            }

            return nil
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            decisionHandler(.allow)
        }
    }
}
