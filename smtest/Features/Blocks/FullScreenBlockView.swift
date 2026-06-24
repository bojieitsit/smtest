import SwiftUI

/// Экран, открываемый по «Try Premium» (full screen). Без тайтла:
/// кнопка закрытия слева сверху и центральный вертикальный стек.
struct FullScreenBlockView: View {
    let block: NavigationBlock
    let onClose: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.appSurface.ignoresSafeArea()

            VStack(spacing: 4) {
                Text(block.title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.appPrimary)
                if let subtitle = block.subtitle {
                    Text(subtitle)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.appSecondary)
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 16)

            CircleCloseButton(action: onClose)
                .padding(.horizontal, 16)
                .padding(.top, 8)
        }
    }
}
