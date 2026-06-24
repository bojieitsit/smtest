import SwiftUI
import WebKit

/// Обёртка над WKWebView. Отдаёт прогресс загрузки (`estimatedProgress`) через биндинг.
struct WebView: UIViewRepresentable {
    let url: URL
    @Binding var progress: Double

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        context.coordinator.bind(webView) { value in
            progress = value
        }
        // Откладываем load на следующий runloop: внутри makeUIView он синхронно бампает
        // estimatedProgress, и KVO мутировал бы @State во время апдейта вью.
        DispatchQueue.main.async { webView.load(URLRequest(url: url)) }
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    final class Coordinator {
        private var observation: NSKeyValueObservation?

        func bind(_ webView: WKWebView, onChange: @escaping (Double) -> Void) {
            // Только .new (без .initial — стартовое значение и так 0). Колбэки приходят на
            // main; синхронный бамп при load вынесен из апдейта вью (см. makeUIView).
            observation = webView.observe(\.estimatedProgress, options: [.new]) { webView, _ in
                onChange(webView.estimatedProgress)
            }
        }
    }
}
