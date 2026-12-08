import SwiftUI

struct Note: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var body: String
    var category: String
    var isPinned: Bool
    var summary: String
    var reminderSuggestions: [ReminderSuggestion]
    var createdAt: Date
    var modifiedAt: Date

    init(title: String = "", body: String = "", category: String = "Personale", isPinned: Bool = false) {
        id = UUID()
        self.title = title
        self.body = body
        self.category = category
        self.isPinned = isPinned
        summary = ""
        reminderSuggestions = []
        createdAt = Date()
        modifiedAt = Date()
    }
}

struct ReminderSuggestion: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var dateText: String

    init(title: String, dateText: String) {
        id = UUID()
        self.title = title
        self.dateText = dateText
    }
}
