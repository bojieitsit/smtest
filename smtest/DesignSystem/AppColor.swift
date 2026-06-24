import SwiftUI

/// Базовая палитра из Figma. Имена отражают роль, значения — hex из дизайна.
extension Color {
    /// #007AFF — основной акцент (кнопки, ссылки, активные элементы).
    static let appAccent = Color(hex: "#007AFF")
    /// #02335E — основной тёмно-синий (заголовки, основной текст).
    static let appPrimary = Color(hex: "#02335E")
    /// #416686 — вторичный синий (подписи, метаданные).
    static let appSecondary = Color(hex: "#416686")
    /// #E3E5E8 — разделители и границы.
    static let appSeparator = Color(hex: "#E3E5E8")
    /// #FFFFFF — поверхности (карточки, ячейки).
    static let appSurface = Color(hex: "#FFFFFF")
    /// #F3F5F7 — фон экрана.
    static let appBackground = Color(hex: "#F3F5F7")
}
