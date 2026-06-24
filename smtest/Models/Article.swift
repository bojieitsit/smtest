import Foundation

/// Доменная модель статьи.
/// `Codable`, чтобы избранное/заблокированное можно было персистить целиком,
/// а не только по id — иначе вкладки были бы пустыми до подгрузки фида.
struct Article: Identifiable, Equatable, Hashable, Codable {
    let id: String
    let title: String
    let sectionName: String
    let publicationDate: Date
    let url: URL
}
