import Foundation

@MainActor
struct AppleIntelligenceService {
    struct Analysis: Sendable {
        let summary: String
        let reminders: [ReminderSuggestion]
    }

    static func analyze(title: String, body: String) async -> Analysis {
        // Lightweight availability-independent fallback. Replace this hook with
        // FoundationModels LanguageModelSession and @Generable output on iOS 26.
        let text = "\(title) \(body)".trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return Analysis(summary: "", reminders: []) }

        let words = text.split(whereSeparator: { $0.isWhitespace || $0.isPunctuation }).prefix(30)
        let summary = words.isEmpty ? "" : "Punti principali: " + words.joined(separator: " ") + "…"

        var reminders: [ReminderSuggestion] = []
        let lowercased = text.lowercased()
        let reminderKeywords = ["ricorda", "promemoria", "domani", "domani", "oggi", "domani", "scadenza", "meeting", "appuntamento", "chiamare", "incontrare"]
        if reminderKeywords.contains(where: lowercased.contains) {
            reminders.append(ReminderSuggestion(title: "Promemoria da valutare", dateText: "Data da confermare"))
        }
        return Analysis(summary: summary, reminders: reminders)
    }
}
