import Foundation

/// Вкладки сегмент-контрола.
enum NewsTab: String, CaseIterable, Identifiable {
    case all, favorites, blocked

    var id: String { rawValue }

    /// Отображаемое название вкладки.
    var title: String {
        switch self {
        case .all: return AppStrings.Tab.all
        case .favorites: return AppStrings.Tab.favorites
        case .blocked: return AppStrings.Tab.blocked
        }
    }
}

/// Элемент ленты: либо статья, либо добавочный блок.
/// Блоки чередуются циклически, поэтому один и тот же `block.id` встречается
/// в ленте несколько раз — для уникальной идентичности храним номер вставки (`occurrence`).
enum FeedItem: Identifiable {
    case article(Article)
    case block(NavigationBlock, occurrence: Int)

    var id: String {
        switch self {
        case .article(let article): return "article-\(article.id)"
        case .block(let block, let occurrence): return "block-\(block.id)-\(occurrence)"
        }
    }
}

/// Состояние списка для первичной загрузки/контента.
/// Пагинация и pull-to-refresh — отдельные флаги, не часть этого enum.
enum ListPhase: Equatable {
    case idle
    case loading
    case loaded
    case empty
    case failed(APIError)
}
