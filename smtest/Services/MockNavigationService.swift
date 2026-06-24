import Foundation
import Combine

/// Mock-источник добавочных блоков на данных из ТЗ.
final class MockNavigationService: NavigationServicing {
    var simulatedDelay: TimeInterval

    init(simulatedDelay: TimeInterval = 0.5) {
        self.simulatedDelay = simulatedDelay
    }

    func fetchBlocks() -> AnyPublisher<[NavigationBlock], APIError> {
        Just(MockNavigationService.blocks)
            .setFailureType(to: APIError.self)
            .delay(for: .seconds(simulatedDelay), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    static let blocks: [NavigationBlock] = [
        NavigationBlock(
            id: 1,
            titleSymbol: nil,
            title: "All News in One Place",
            subtitle: "Stay informed quickly\nand conveniently",
            buttonTitle: "Go",
            buttonSymbol: "arrow.right",
            presentation: .push
        ),
        NavigationBlock(
            id: 2,
            titleSymbol: "star.circle.fill",
            title: "Be First to Know What Matters",
            subtitle: nil,
            buttonTitle: "Start Reading",
            buttonSymbol: "arrow.up.right",
            presentation: .modal
        ),
        NavigationBlock(
            id: 3,
            titleSymbol: nil,
            title: "Read. Learn. Share.",
            subtitle: "Only fresh and verified news",
            buttonTitle: "Try Premium",
            buttonSymbol: nil,
            presentation: .fullScreen
        )
    ]
}
