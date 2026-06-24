import Foundation

/// DTO ответа Guardian API. Маппится в доменную `Article`.
struct GuardianResponseDTO: Decodable {
    let response: Payload

    struct Payload: Decodable {
        let currentPage: Int
        let pages: Int
        let pageSize: Int
        let total: Int
        let results: [ArticleDTO]
    }
}

struct ArticleDTO: Decodable {
    let id: String
    let sectionName: String
    let webPublicationDate: Date
    let webTitle: String
    let webUrl: String

    /// Возвращает `nil`, если url невалиден — такие записи отбрасываем.
    func toDomain() -> Article? {
        guard let url = URL(string: webUrl) else { return nil }
        return Article(
            id: id,
            title: webTitle,
            sectionName: sectionName,
            publicationDate: webPublicationDate,
            url: url
        )
    }
}
