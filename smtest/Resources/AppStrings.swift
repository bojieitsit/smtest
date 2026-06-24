import Foundation

/// Централизованный пользовательский текст. Сгруппирован по экранам/назначению.
/// Технические идентификаторы (symbol-имена, ключи, HTTP) сюда не входят.
enum AppStrings {
    static let appTitle = "News"
    static let ok = "Ok"
    static let cancel = "Cancel"

    enum Tab {
        static let all = "All"
        static let favorites = "Favorites"
        static let blocked = "Blocked"
    }

    enum Empty {
        static let noResults = "No Results"
        static let noFavorites = "No Favorite News"
        static let noBlocked = "No Blocked News"
        static let refresh = "Refresh"
    }

    enum Action {
        static let showInBrowser = "Show news in browser"
        static let addToFavorite = "Add to Favorite"
        static let removeFromFavorite = "Remove from Favorite"
        static let block = "Block"
        static let unblock = "Unblock"
    }

    enum Confirm {
        static let addFavoriteTitle = "Add news to favorite list?"
        static let addFavoriteButton = "Add"
        static let removeFavoriteTitle = "Are you sure you want to delete news from Favorites?"
        static let removeFavoriteButton = "Delete"
        static let blockTitle = "Are you sure you want to block the news?"
        static let blockButton = Action.block
        static let unblockTitle = "Unblock the news?"
        static let unblockButton = "Yes"
    }

    enum Errors {
        static let offlineTitle = "No Internet connection"
        static let offlineMessage = "Check your connection and try again."
        static let genericTitle = "Something Went Wrong"
    }

    enum Block {
        static let allNewsSubtitle = "Stay informed quickly\nand conveniently"
    }
}
