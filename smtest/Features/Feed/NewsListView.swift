import SwiftUI

struct NewsListView: View {
    @StateObject private var viewModel: NewsListViewModel

    // Навигация по добавочным блокам — отдельное состояние под каждый способ презентации.
    @State private var pushedBlock: NavigationBlock?
    @State private var modalBlock: NavigationBlock?
    @State private var fullScreenBlock: NavigationBlock?

    // Открытая статья (встроенный браузер).
    @State private var openedArticle: IdentifiedURL?

    // Action-sheet по тапу на «···» и отложенное открытие браузера после его закрытия.
    @State private var actionsArticle: Article?
    @State private var pendingBrowserURL: URL?

    init(viewModel: NewsListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                Text(AppStrings.appTitle)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(Color.appPrimary)
                    .padding(.leading, 16)
                    .padding(.top, 7.5)

                tabPicker
                    .padding(.top, 23.5)

                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.top, 16)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color.appBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $pushedBlock) { block in
                PushBlockView(block: block)
            }
        }
        .task { viewModel.onFirstAppear() }
        .sheet(item: $modalBlock) { block in
            BrowserView(
                content: .placeholder(
                    symbol: block.titleSymbol ?? "star.circle.fill",
                    title: block.title
                ),
                onClose: { modalBlock = nil }
            )
        }
        .fullScreenCover(item: $fullScreenBlock) { block in
            FullScreenBlockView(block: block) { fullScreenBlock = nil }
        }
        .sheet(item: $openedArticle) { item in
            BrowserView(content: .web(item.url), onClose: { openedArticle = nil })
        }
        .sheet(item: $actionsArticle, onDismiss: openPendingBrowser) { article in
            ArticleActionsSheet(
                articles: viewModel.displayedArticles,
                initialID: article.id,
                store: viewModel.store,
                onShowInBrowser: { selected in
                    pendingBrowserURL = selected.url
                    actionsArticle = nil
                }
            )
        }
        .alert(item: $viewModel.alert) { alert in
            Alert(
                title: Text(alert.title),
                message: alert.message.map(Text.init),
                dismissButton: .default(Text(AppStrings.ok))
            )
        }
    }

    /// Открывает браузер после закрытия action-sheet (нельзя презентовать второй sheet поверх).
    private func openPendingBrowser() {
        guard let url = pendingBrowserURL else { return }
        pendingBrowserURL = nil
        openedArticle = IdentifiedURL(url: url)
    }

    // MARK: - Subviews

    private var tabPicker: some View {
        Picker("", selection: $viewModel.selectedTab) {
            ForEach(NewsTab.allCases) { tab in
                Text(tab.title).tag(tab)
            }
        }
        .pickerStyle(.segmented)
        .frame(height: 32)
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .idle, .loading:
            FeedLoadingView()
        case .failed:
            FeedEmptyView(
                systemImage: "exclamationmark.circle.fill",
                title: AppStrings.Empty.noResults,
                refreshAction: { viewModel.reload() }
            )
        case .empty:
            emptyView
        case .loaded:
            feedList
        }
    }

    @ViewBuilder
    private var emptyView: some View {
        switch viewModel.selectedTab {
        case .all:
            FeedEmptyView(
                systemImage: "exclamationmark.circle.fill",
                title: AppStrings.Empty.noResults,
                refreshAction: { viewModel.reload() }
            )
        case .favorites:
            FeedEmptyView(systemImage: "heart.circle.fill", title: AppStrings.Empty.noFavorites)
        case .blocked:
            FeedEmptyView(systemImage: "nosign", title: AppStrings.Empty.noBlocked)
        }
    }

    private var feedList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(viewModel.feedItems) { item in
                    row(for: item)
                        .onAppear { viewModel.loadNextPageIfNeeded(currentItem: item) }
                }

                if viewModel.isLoadingNextPage {
                    FeedFooterLoader()
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .refreshable { await viewModel.refresh() }
    }

    @ViewBuilder
    private func row(for item: FeedItem) -> some View {
        switch item {
        case .article(let article):
            ArticleRowView(
                article: article,
                onOpen: { openedArticle = IdentifiedURL(url: article.url) },
                onMore: { actionsArticle = article }
            )
        case .block(let block, _):
            NavigationBlockView(block: block) { open(block) }
        }
    }

    // MARK: - Helpers

    private func open(_ block: NavigationBlock) {
        switch block.presentation {
        case .push: pushedBlock = block
        case .modal: modalBlock = block
        case .fullScreen: fullScreenBlock = block
        }
    }
}

/// Identifiable-обёртка над URL для презентации через `.sheet(item:)`.
struct IdentifiedURL: Identifiable {
    let id = UUID()
    let url: URL
}
