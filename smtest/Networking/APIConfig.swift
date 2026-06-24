import Foundation

/// Конфигурация сетевого слоя: базовый URL, авторизация, пагинация.
enum APIConfig {
    /// Значение Authorization header в формате firstname-lastname.
    static let authorization = "andrei-bogoslovskii"

    /// Живой Guardian Open Platform API. Формат ответа как в ТЗ (`response.results[]`).
    static let guardianBaseURL = URL(string: "https://content.guardianapis.com")!

    /// Личный developer-ключ Guardian (~5000 запросов/день, 1 запрос/сек).
    static let guardianAPIKey = "8958a855-4fcd-4b75-8650-344f78c63098"

    static let defaultPageSize = 10
}
