import SwiftUI

extension View {
    /// Фон акцентной кнопки-капсулы.
    /// iOS 26+ — нативное стекло (Liquid Glass) с акцентным тинтом и интерактивным откликом;
    /// ранее — сплошная заливка `#007AFF`.
    @ViewBuilder
    func accentGlassCapsule() -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.tint(Color.appAccent).interactive(), in: Capsule())
                .contentShape(Capsule())
        } else {
            self.background(Color.appAccent, in: Capsule())
                .contentShape(Capsule())
        }
    }
}
