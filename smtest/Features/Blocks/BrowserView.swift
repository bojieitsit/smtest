import SwiftUI

/// Экран-браузер: chrome из кнопки закрытия (слева) и шеринга (справа) над контентом.
/// Контент — либо веб-страница статьи, либо плейсхолдер (иконка + заголовок) для блока.
struct BrowserView: View {
    enum Content {
        case web(URL)
        case placeholder(symbol: String, title: String)
    }

    let content: Content
    let onClose: () -> Void

    @State private var progress: Double = 0

    var body: some View {
        VStack(spacing: 0) {
            chrome
            contentView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color.appSurface.ignoresSafeArea())
        .overlay(alignment: .top) { progressBar }
        .presentationDragIndicator(.visible)
    }

    /// Тонкая полоса прогресса загрузки сайта в самом верху (только для веб-контента).
    @ViewBuilder
    private var progressBar: some View {
        if case .web = content, progress > 0, progress < 1 {
            GeometryReader { geo in
                Rectangle()
                    .fill(Color.appAccent)
                    .frame(width: geo.size.width * progress)
                    .animation(.easeOut(duration: 0.2), value: progress)
            }
            .frame(height: 3)
            .transition(.opacity)
        }
    }

    private var chrome: some View {
        HStack {
            CircleCloseButton(action: onClose)
            Spacer()
            shareButton
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private var contentView: some View {
        switch content {
        case .web(let url):
            WebView(url: url, progress: $progress)
        case .placeholder(let symbol, let title):
            VStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.system(size: 40))
                    .foregroundStyle(Color.appAccent)
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.appPrimary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 16)
        }
    }

    /// Синий круг со стрелкой вверх → системный лист шеринга.
    @ViewBuilder
    private var shareButton: some View {
        switch content {
        case .web(let url):
            ShareLink(item: url) { shareLabel }
        case .placeholder(_, let title):
            ShareLink(item: title) { shareLabel }
        }
    }

    private var shareLabel: some View {
        Image(systemName: "arrow.up")
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Color.appSurface)
            .frame(width: 44, height: 44)
            .background(Circle().fill(Color.appAccent))
    }
}
