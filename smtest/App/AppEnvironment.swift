import Foundation

/// Композиционный корень: выбор реализаций сервисов.
///
/// Новости — живой Guardian API (эндпоинт из ТЗ мёртв, формат идентичен).
/// Навигационные блоки — локальные: реального эндпоинта под них нет,
/// это статичный конфиг из ТЗ.
enum AppEnvironment {
    static func makeNewsService() -> NewsServicing {
        LiveNewsService()
    }

    static func makeNavigationService() -> NavigationServicing {
        MockNavigationService()
    }
}
