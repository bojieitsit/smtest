import Foundation
import Combine

@MainActor
final class NewsListViewModel: ObservableObject {
    // MARK: - Output

    @Published var selectedTab: NewsTab = .all
    @Published private(set) var phase: ListPhase = .idle
    @Published private(set) var feedItems: [FeedItem] = []
    @Published private(set) var isLoadingNextPage = false

    /// Информационный алерт (ошибки сети).
    @Published var alert: AppAlert?

    /// Статьи, отображаемые на активной вкладке (без добавочных блоков) — для карусели в action-sheet.
    var displayedArticles: [Article] {
        feedItems.compactMap { item in
            if case .article(let article) = item { return article }
            return nil
        }
    }

    // MARK: - Dependencies

    private let newsService: NewsServicing
    private let navigationService: NavigationServicing
    let store: NewsStateStore

    /// Через сколько статей вставлять очередной добавочный блок.
    private let blockInterval: Int

    // MARK: - State

    private var articles: [Article] = []
    private var blocks: [NavigationBlock] = []
    private var currentPage = 0
    private var totalPages = 1
    private var cancellables = Set<AnyCancellable>()
    /// Один слот под текущую загрузку статей — новый запрос заменяет (и отменяет) предыдущий,
    /// поэтому подписки не копятся, а память остаётся плоской.
    private var articlesLoad: AnyCancellable?

    private var hasMorePages: Bool { currentPage < totalPages }

    // MARK: - Init

    init(
        newsService: NewsServicing,
        navigationService: NavigationServicing,
        store: NewsStateStore,
        blockInterval: Int = 2
    ) {
        self.newsService = newsService
        self.navigationService = navigationService
        self.store = store
        self.blockInterval = blockInterval

        // Перестраиваем ленту при смене вкладки и при изменениях избранного/заблокированного.
        Publishers.Merge3(
            $selectedTab.map { _ in () },
            store.$favorites.map { _ in () },
            store.$blocked.map { _ in () }
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] in self?.rebuildFeed() }
        .store(in: &cancellables)
    }

    // MARK: - Loading

    func onFirstAppear() {
        guard case .idle = phase else { return }
        loadBlocks()
        reload()
    }

    /// Первичная загрузка (и повтор после ошибки).
    func reload() {
        currentPage = 0
        totalPages = 1
        if articles.isEmpty {
            phase = .loading
        }
        loadPage(1, replacingExisting: true)
    }

    /// Pull-to-refresh: ждёт завершения загрузки первой страницы (для системного индикатора).
    func refresh() async {
        currentPage = 0
        totalPages = 1
        await withCheckedContinuation { continuation in
            loadPage(1, replacingExisting: true) {
                continuation.resume()
            }
        }
    }

    func loadNextPageIfNeeded(currentItem: FeedItem) {
        guard selectedTab == .all, hasMorePages, !isLoadingNextPage,
              currentItem.id == lastArticleID else {
            return
        }
        loadNextPage()
    }

    private func loadNextPage() {
        guard hasMorePages, !isLoadingNextPage else { return }
        isLoadingNextPage = true
        loadPage(currentPage + 1, replacingExisting: false)
    }

    private func loadPage(_ page: Int, replacingExisting: Bool, onFinished: (() -> Void)? = nil) {
        articlesLoad = newsService.fetchArticles(page: page, pageSize: APIConfig.defaultPageSize)
            .sink(
                receiveCompletion: { [weak self] completion in
                    guard let self else { return }
                    self.isLoadingNextPage = false
                    if case .failure(let error) = completion {
                        self.handle(error, hadData: !self.articles.isEmpty)
                    }
                    onFinished?()
                },
                receiveValue: { [weak self] page in
                    guard let self else { return }
                    self.isLoadingNextPage = false
                    self.currentPage = page.currentPage
                    self.totalPages = page.totalPages
                    if replacingExisting {
                        self.articles = page.articles
                    } else {
                        let existingIDs = Set(self.articles.map(\.id))
                        self.articles.append(contentsOf: page.articles.filter { !existingIDs.contains($0.id) })
                    }
                    self.rebuildFeed()
                }
            )
    }

    private func loadBlocks() {
        navigationService.fetchBlocks()
            .catch { _ in Just([]).setFailureType(to: Never.self) } // блоки не критичны для ленты
            .sink { [weak self] blocks in
                self?.blocks = blocks
                self?.rebuildFeed()
            }
            .store(in: &cancellables)
    }

    // MARK: - Error handling

    private func handle(_ error: APIError, hadData: Bool) {
        // Если данные уже есть — показываем алерт поверх, фид не ломаем.
        // Если данных нет — переводим список в failed-состояние (экран с Refresh).
        if hadData {
            alert = error.alert
        } else {
            phase = .failed(error)
            alert = error.alert
        }
    }

    // MARK: - Feed building

    private func rebuildFeed() {
        switch selectedTab {
        case .all:
            let visible = articles.filter { !store.isBlocked($0.id) }
            feedItems = Self.interleave(visible, with: blocks, every: blockInterval)
        case .favorites:
            feedItems = store.favorites.map(FeedItem.article)
        case .blocked:
            feedItems = store.blocked.map(FeedItem.article)
        }
        updatePhaseAfterRebuild()
    }

    private func updatePhaseAfterRebuild() {
        switch phase {
        case .loading, .failed:
            // Эти состояния держим до завершения загрузки; не перетираем здесь.
            if case .loading = phase, !articles.isEmpty {
                phase = feedItems.isEmpty ? .empty : .loaded
            }
        case .idle, .loaded, .empty:
            phase = feedItems.isEmpty ? .empty : .loaded
        }
    }

    /// id последнего элемента-статьи в ленте — точка триггера пагинации.
    private var lastArticleID: String? {
        for item in feedItems.reversed() {
            if case .article = item { return item.id }
        }
        return nil
    }

    /// Равномерно вставляет блоки в список статей: после каждых `n` статей — очередной блок (циклически).
    static func interleave(_ articles: [Article], with blocks: [NavigationBlock], every n: Int) -> [FeedItem] {
        guard !blocks.isEmpty, n > 0 else { return articles.map(FeedItem.article) }
        var result: [FeedItem] = []
        var blockIndex = 0
        for (offset, article) in articles.enumerated() {
            result.append(.article(article))
            let isInterval = (offset + 1) % n == 0
            let isLast = offset == articles.count - 1
            if isInterval && !isLast {
                result.append(.block(blocks[blockIndex % blocks.count], occurrence: blockIndex))
                blockIndex += 1
            }
        }
        return result
    }
}
