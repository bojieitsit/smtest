import Foundation

/// Ошибки сетевого слоя. Каждое состояние умеет отдавать пользовательский алерт.
enum APIError: Error, Equatable {
    case offline
    case unauthorized
    case server(statusCode: Int)
    case decoding
    case invalidURL
    case unknown

    /// Алерт по состоянию ошибки (соответствует дизайну: No Internet / Something Went Wrong).
    var alert: AppAlert {
        switch self {
        case .offline:
            return AppAlert(
                title: AppStrings.Errors.offlineTitle,
                message: AppStrings.Errors.offlineMessage
            )
        default:
            return AppAlert(title: AppStrings.Errors.genericTitle, message: nil)
        }
    }
}
