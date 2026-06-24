import SwiftUI

/// Модальный bottom-sheet действий над статьёй (замена контекстного меню).
/// Два состояния: свёрнутое (шапка + пункты) и раскрытое (карусель новостей + пункты).
/// Подтверждения block/favorite — системные алерты поверх шита.
struct ArticleActionsSheet: View {
    /// Снапшот списка на момент открытия — чтобы block/unblock не «вырывал» статью из-под шита.
    @State private var articles: [Article]
    @ObservedObject var store: NewsStateStore
    let onShowInBrowser: (Article) -> Void

    @State private var focusedID: Article.ID?
    @State private var isExpanded = false
    @State private var confirmation: Confirmation?
    /// Текущая высота контента → задаёт высоту презентации (адаптивно под заголовок и раскрытие).
    @State private var contentHeight: CGFloat = 264

    init(
        articles: [Article],
        initialID: Article.ID,
        store: NewsStateStore,
        onShowInBrowser: @escaping (Article) -> Void
    ) {
        _articles = State(initialValue: articles)
        self.store = store
        self.onShowInBrowser = onShowInBrowser
        _focusedID = State(initialValue: initialID)
    }

    /// Текущая (сфокусированная) статья — в свёрнутом это исходная, в раскрытом — центр карусели.
    /// `articles` непустой (снапшот с исходной статьёй); при свайпе `focusedID` может кратко
    /// стать nil — тогда берём первую.
    private var article: Article {
        articles.first { $0.id == focusedID } ?? articles[0]
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, 16)
                .padding(.top, 16)
                // Анимируем смену высоты заголовка при перелистывании карусели —
                // трекер высоты плавно следует за ней.
                .animation(.smooth, value: focusedID)

            if isExpanded {
                GeometryReader { geo in
                    carousel(containerWidth: geo.size.width)
                }
                .frame(height: 207)
                .padding(.top, 26)
                .padding(.bottom, 16)
            } else {
                Spacer().frame(height: 10)
            }

            menuList
        }
        .padding(.bottom, 16)
        .background(heightReader)
        // Только .height-детент (без .large) — фон-материал остаётся как в компактном виде,
        // меняется лишь высота презентации.
        .presentationDetents([.height(contentHeight)])
        .presentationDragIndicator(.visible)
        .alert(
            confirmation?.title ?? "",
            isPresented: confirmationBinding,
            presenting: confirmation
        ) { item in
            Button(AppStrings.cancel, role: .cancel) {}
            Button(item.confirmTitle, role: item.isDestructive ? .destructive : nil) {
                item.action()
            }
        }
    }

    /// Измеряет интринсик-высоту контента и прокидывает её в `contentHeight`.
    private var heightReader: some View {
        GeometryReader { geo in
            Color.clear
                .onAppear { contentHeight = geo.size.height }
                .onChange(of: geo.size.height) { _, newValue in
                    // Без отдельной анимации: высота трекает анимируемый контент по кадрам — синхронно.
                    contentHeight = newValue
                }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top, spacing: 16) {
            if !isExpanded { thumbnail }

            VStack(alignment: .leading, spacing: isExpanded ? 4 : 2) {
                Text(article.title)
                    .font(.system(size: isExpanded ? 28 : 20, weight: isExpanded ? .bold : .semibold))
                    .foregroundStyle(Color.appAccent)
                    .fixedSize(horizontal: false, vertical: true)
                Text(article.subtitle)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.appSecondary)
            }

            Spacer(minLength: 8)

            expandButton
        }
    }

    private var thumbnail: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(Color.appSurface)
            .frame(width: 44, height: 44)
            .overlay(
                Image(systemName: "newspaper")
                    .font(.system(size: 17))
                    .foregroundStyle(Color.appAccent)
            )
    }

    private var expandButton: some View {
        Button {
            withAnimation(.snappy) { isExpanded.toggle() }
        } label: {
            Image(systemName: isExpanded
                  ? "arrow.up.right.and.arrow.down.left.square"
                  : "arrow.down.left.and.arrow.up.right.square")
                .font(.system(size: 17))
                .foregroundStyle(.primary)
                .frame(width: 44, height: 44)
                .background(Color.black.opacity(0.05), in: Circle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Carousel (expanded)

    private func carousel(containerWidth: CGFloat) -> some View {
        // Слот фиксированной ширины 207 для всех карточек — снап-точки стабильны,
        // фокусная всегда центрируется. Разница размеров — через scaleEffect (вне лейаута).
        let sideInset = max(0, (containerWidth - 207) / 2)
        return ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(articles) { item in
                        carouselCard(isFocused: item.id == focusedID)
                            .id(item.id)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $focusedID, anchor: .center)
            .scrollIndicators(.hidden)
            .contentMargins(.horizontal, sideInset, for: .scrollContent)
            .onAppear {
                // Гарантированно центрируем исходную статью при раскрытии.
                DispatchQueue.main.async {
                    proxy.scrollTo(focusedID, anchor: .center)
                }
            }
        }
    }

    private func carouselCard(isFocused: Bool) -> some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(Color.appBackground)
            .frame(width: 207, height: 207)
            .overlay(
                Image(systemName: "newspaper")
                    .font(.system(size: 40))
                    .foregroundStyle(Color.appAccent)
                    .opacity(isFocused ? 1 : 0)
            )
            .scaleEffect(isFocused ? 1 : 140.0 / 207.0)
            .animation(.snappy, value: isFocused)
    }

    // MARK: - Menu

    private var menuList: some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                if index > 0 { divider }
                Button(action: row.action) {
                    HStack(spacing: 12) {
                        Image(systemName: row.icon)
                            .font(.system(size: 17))
                            .frame(width: 20)
                            .contentTransition(.symbolEffect(.replace))
                        Text(row.title)
                            .font(.system(size: 16, weight: .regular))
                            .contentTransition(.opacity)
                        Spacer()
                    }
                    .foregroundStyle(row.isDestructive ? Color(hex: "#FF0000") : Color(hex: "#000000F2"))
                    .frame(height: 48)
                    .padding(.horizontal, 16)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Color(hex: "#0000000D"))
            .frame(height: 1)
            .padding(.horizontal, 16)
    }

    // MARK: - Rows model

    /// Стабильные id строк — чтобы при смене состояния менялись иконка/текст внутри той же строки (анимируемо).
    private enum RowKind { case browser, favorite, block }

    private struct ActionRow: Identifiable {
        let id: RowKind
        let icon: String
        let title: String
        let isDestructive: Bool
        let action: () -> Void
    }

    private var rows: [ActionRow] {
        [
            ActionRow(id: .browser, icon: "arrow.up.right", title: AppStrings.Action.showInBrowser, isDestructive: false) {
                onShowInBrowser(article)
            },
            favoriteRow,
            blockRow
        ]
    }

    private var favoriteRow: ActionRow {
        if store.isFavorite(article.id) {
            return ActionRow(id: .favorite, icon: "heart.slash", title: AppStrings.Action.removeFromFavorite, isDestructive: false) {
                ask(AppStrings.Confirm.removeFavoriteTitle, confirm: AppStrings.Confirm.removeFavoriteButton, destructive: true) {
                    store.removeFromFavorites(article.id)
                }
            }
        } else {
            return ActionRow(id: .favorite, icon: "heart", title: AppStrings.Action.addToFavorite, isDestructive: false) {
                ask(AppStrings.Confirm.addFavoriteTitle, confirm: AppStrings.Confirm.addFavoriteButton, destructive: false) {
                    store.addToFavorites(article)
                }
            }
        }
    }

    private var blockRow: ActionRow {
        if store.isBlocked(article.id) {
            return ActionRow(id: .block, icon: "lock.open", title: AppStrings.Action.unblock, isDestructive: true) {
                ask(AppStrings.Confirm.unblockTitle, confirm: AppStrings.Confirm.unblockButton, destructive: false) {
                    store.unblock(article.id)
                }
            }
        } else {
            return ActionRow(id: .block, icon: "nosign", title: AppStrings.Action.block, isDestructive: true) {
                ask(AppStrings.Confirm.blockTitle, confirm: AppStrings.Confirm.blockButton, destructive: true) {
                    store.block(article)
                }
            }
        }
    }

    // MARK: - Confirmation helpers

    private func ask(_ title: String, confirm: String, destructive: Bool, action: @escaping () -> Void) {
        confirmation = Confirmation(
            title: title,
            confirmTitle: confirm,
            isDestructive: destructive,
            // Шит не закрываем — с анимацией обновляем иконку/текст соответствующей строки.
            action: { withAnimation(.snappy) { action() } }
        )
    }

    private var confirmationBinding: Binding<Bool> {
        Binding(
            get: { confirmation != nil },
            set: { if !$0 { confirmation = nil } }
        )
    }
}
