import Foundation

/// Информационный алерт (ошибки/уведомления) с одной кнопкой «Ok».
struct AppAlert: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let message: String?
}

/// Алерт-подтверждение деструктивного/важного действия: «Cancel» + кнопка действия.
struct Confirmation: Identifiable {
    let id = UUID()
    let title: String
    let confirmTitle: String
    let isDestructive: Bool
    let action: () -> Void
}
