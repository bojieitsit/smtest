import SwiftUI

/// Полноэкранный индикатор первичной загрузки.
struct FeedLoadingView: View {
    var body: some View {
        ProgressView()
            .controlSize(.large)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Пустое состояние по единому паттерну: символ 40 `#007AFF`, текст 17/700 на 8 ниже
/// и опциональная кнопка Refresh на 16 ниже (тот же glass-капсульный паттерн).
struct FeedEmptyView: View {
    let systemImage: String
    let title: String
    var refreshAction: (() -> Void)?

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: systemImage)
                .font(.system(size: 40))
                .foregroundStyle(Color.appAccent)

            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.appPrimary)
                .padding(.top, 8)

            if let refreshAction {
                Button(action: refreshAction) {
                    ZStack {
                        Text(AppStrings.Empty.refresh)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(Color.appSurface)

                        HStack {
                            Spacer()
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 20))
                                .foregroundStyle(Color.appSurface)
                        }
                        .padding(.trailing, 12)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .accentGlassCapsule()
                }
                .buttonStyle(.plain)
                .padding(.top, 16)
                .padding(.horizontal, 16)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Индикатор подгрузки следующей страницы (внизу ленты).
struct FeedFooterLoader: View {
    var body: some View {
        ProgressView()
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
    }
}
