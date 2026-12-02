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
        let quotedKey = key.jsQuoted

        let js = """
        (() => {
          const key = \(quotedKey);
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

          const keyboardEvent = new KeyboardEvent(eventType, {
            key: key,
            code: codeMap[key] || key,
            bubbles: true,
            cancelable: true
          });

          document.dispatchEvent(keyboardEvent);

          const activeElement = document.activeElement;
          if (activeElement && activeElement !== document) {
            activeElement.dispatchEvent(new KeyboardEvent(eventType, {
              key: key,
              code: codeMap[key] || key,
              bubbles: true,
              cancelable: true
            }));
          }
        })();
        """

        webView.evaluateJavaScript(js, completionHandler: nil)
    }
}

private extension String {
    var jsQuoted: String {
        let data = try? JSONSerialization.data(withJSONObject: [self], options: [])
        let array = data.flatMap { String(data: $0, encoding: .utf8) } ?? "[\"\"]"
        return String(array.dropFirst().dropLast())
    }
}

struct GameWebView: UIViewRepresentable {
    @Binding var webView: WKWebView?

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView(frame: .zero)
        view.isOpaque = false
        view.backgroundColor = .black
        view.scrollView.isScrollEnabled = true
        view.configuration.preferences.javaScriptCanOpenWindowsAutomatically = true
        view.load(URLRequest(url: URL(string: "https://www.helmet-heroes.com/")!))
        DispatchQueue.main.async { webView = view }
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
