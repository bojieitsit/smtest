import Foundation

/// Добавочный блок, который вставляется в ленту между статьями.
/// По нажатию на кнопку открывает экран с заданным способом презентации.
struct NavigationBlock: Identifiable, Equatable, Hashable {
    enum Presentation: String {
        case push
        case modal
        case fullScreen = "full_screen"

        init(rawAPIValue: String) {
            self = Presentation(rawValue: rawAPIValue) ?? .push
        }
    }

    let id: Int
    let titleSymbol: String?
    let title: String
    let subtitle: String?
    let buttonTitle: String
    let buttonSymbol: String?
    let presentation: Presentation
}
