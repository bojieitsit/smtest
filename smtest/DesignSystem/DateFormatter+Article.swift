import Foundation

extension DateFormatter {
    /// Формат даты статьи как в дизайне: «Apr 17,2025».
    static let articleDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "MMM d,yyyy"
        return formatter
    }()
}

extension Article {
    /// «Art • Apr 17,2025» — подпись под заголовком статьи.
    var subtitle: String {
        "\(sectionName) • \(DateFormatter.articleDate.string(from: publicationDate))"
    }
}
