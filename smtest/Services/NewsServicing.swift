import Combine

/// Страница статей с метаданными пагинации.
struct ArticlePage: Equatable {
    let articles: [Article]
    let currentPage: Int
    let totalPages: Int
}

protocol NewsServicing {
    func fetchArticles(page: Int, pageSize: Int) -> AnyPublisher<ArticlePage, APIError>
}

protocol NavigationServicing {
    func fetchBlocks() -> AnyPublisher<[NavigationBlock], APIError>
}
