import SwiftUI

/// Дефолтная кнопка закрытия модальных экранов: «×» в сером круге.
struct CircleCloseButton: View {
    var size: CGFloat = 44
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: size, height: size)
                .background(Circle().fill(Color(.systemGray5)))
        }
        .buttonStyle(.plain)
    }
}
