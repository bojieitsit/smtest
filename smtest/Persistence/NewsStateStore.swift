import Foundation
import Combine

/// Локальное хранилище состояний пользователя: избранное и заблокированное.
/// Хранит снапшоты `Article` целиком и персистит их в UserDefaults (JSON),
/// поэтому вкладки восстанавливаются между запусками независимо от фида.
final class NewsStateStore: ObservableObject {
    @Published private(set) var favorites: [Article] = []
    @Published private(set) var blocked: [Article] = []

    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private enum Keys {
        static let favorites = "store.favorites"
        static let blocked = "store.blocked"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        favorites = load(Keys.favorites)
        blocked = load(Keys.blocked)
    }

    // MARK: - Queries

    func isFavorite(_ id: String) -> Bool { favorites.contains { $0.id == id } }
    func isBlocked(_ id: String) -> Bool { blocked.contains { $0.id == id } }

    // MARK: - Favorites

    func addToFavorites(_ article: Article) {
        guard !isFavorite(article.id) else { return }
        favorites.insert(article, at: 0)
        persist(favorites, for: Keys.favorites)
    }

    func removeFromFavorites(_ id: String) {
        favorites.removeAll { $0.id == id }
        persist(favorites, for: Keys.favorites)
    }

    // MARK: - Blocked

    /// Блокировка убирает статью из избранного (взаимоисключающие состояния).
    func block(_ article: Article) {
        guard !isBlocked(article.id) else { return }
        blocked.insert(article, at: 0)
        favorites.removeAll { $0.id == article.id }
        persist(blocked, for: Keys.blocked)
        persist(favorites, for: Keys.favorites)
    }

    func unblock(_ id: String) {
        blocked.removeAll { $0.id == id }
        persist(blocked, for: Keys.blocked)
    }

    // MARK: - Persistence

    private func load(_ key: String) -> [Article] {
        guard let data = defaults.data(forKey: key),
              let value = try? decoder.decode([Article].self, from: data) else {
            return []
        }
        return value
    }

    private func persist(_ value: [Article], for key: String) {
        guard let data = try? encoder.encode(value) else { return }
        defaults.set(data, forKey: key)
    }
}
