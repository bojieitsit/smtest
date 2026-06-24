import SwiftUI

/// Экран, открываемый по «All News in One Place» (push). Хардкодный контент:
/// системный inline-тайтл сверху и центральный текст.
struct PushBlockView: View {
    let block: NavigationBlock

    var body: some View {
        ZStack {
            Color.appSurface.ignoresSafeArea()

            Text(AppStrings.Block.allNewsSubtitle)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color.appSecondary)
                .multilineTextAlignment(.center)
        }
        .navigationTitle(block.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
