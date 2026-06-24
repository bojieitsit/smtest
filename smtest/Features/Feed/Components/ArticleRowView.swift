import SwiftUI

/// Ячейка статьи: плейсхолдер 86×86, заголовок, «секция • дата» и кнопка контекстного меню.
struct ArticleRowView: View {
    let article: Article
    let onOpen: () -> Void
    let onMore: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            thumbnail

            VStack(alignment: .leading, spacing: 4) {
                Text(article.title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.appPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(article.subtitle)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.appSecondary)
            }

            Spacer(minLength: 8)

            menuButton
        }
        .padding(12)
        .background(Color.appSurface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture(perform: onOpen)
    }

    /// Плейсхолдер изображения. Картинок в API нет — показываем символ по центру.
    private var thumbnail: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(Color.appBackground)
            .frame(width: 86, height: 86)
            .overlay(
                Image(systemName: "newspaper")
                    .font(.system(size: 17))
                    .foregroundStyle(Color.appAccent)
            )
    }

    private var menuButton: some View {
        Button(action: onMore) {
            Image(systemName: "ellipsis")
                .font(.system(size: 20))
                .foregroundStyle(Color.appSecondary)
                .frame(width: 28, height: 28)
                .overlay(Circle().stroke(Color.appSeparator, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
