import Foundation
import Combine

/// Реальная реализация поверх HTTP. Готова к включению, когда бэкенд станет доступен.
final class LiveNewsService: NewsServicing {
    private let client: HTTPClient

    init(client: HTTPClient = URLSessionHTTPClient()) {
        self.client = client
    }

    func fetchArticles(page: Int, pageSize: Int) -> AnyPublisher<ArticlePage, APIError> {
        guard var components = URLComponents(
            url: APIConfig.guardianBaseURL.appendingPathComponent("search"),
            resolvingAgainstBaseURL: false
        ) else {
            return Fail(error: .invalidURL).eraseToAnyPublisher()
        }
        components.queryItems = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "page-size", value: String(pageSize)),
            URLQueryItem(name: "api-key", value: APIConfig.guardianAPIKey)
        ]
        guard let url = components.url else {
            return Fail(error: .invalidURL).eraseToAnyPublisher()
        }

        return client.get(url, as: GuardianResponseDTO.self)
            .map { dto in
                ArticlePage(
                    articles: dto.response.results.compactMap { $0.toDomain() },
                    currentPage: dto.response.currentPage,
                    totalPages: dto.response.pages
                )
            }
            .eraseToAnyPublisher()
    }
}
