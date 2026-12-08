import SwiftUI

struct EditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var body: String
    @State private var category: String
    @State private var isPinned: Bool
    @State private var summary: String
    @State private var reminderSuggestions: [ReminderSuggestion]
    @State private var isAnalyzing = false

    let existingNote: Note?
    let onSave: (Note) -> Void

    init(note: Note?, onSave: @escaping (Note) -> Void) {
        existingNote = note
        self.onSave = onSave
        _title = State(initialValue: note?.title ?? "")
        _body = State(initialValue: note?.body ?? "")
        _category = State(initialValue: note?.category ?? "Personale")
        _isPinned = State(initialValue: note?.isPinned ?? false)
        _summary = State(initialValue: note?.summary ?? "")
        _reminderSuggestions = State(initialValue: note?.reminderSuggestions ?? [])
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Nota") {
                    TextField("Titolo", text: $title)
                    TextField("Scrivi qualcosa...", text: $body, axis: .vertical).lineLimit(4...12)
                    Button { Task { await analyze() } } label: {
                        HStack { Label(isAnalyzing ? "Analisi in corso" : "Genera sintesi e promemoria", systemImage: "sparkles"); Spacer(); if isAnalyzing { ProgressView() } }
                    }.disabled(isAnalyzing || body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                if !summary.isEmpty {
                    Section("Sintesi AI") { Text(summary).foregroundStyle(.secondary) }
                }

                if !reminderSuggestions.isEmpty {
                    Section("Promemoria suggeriti") {
                        ForEach(reminderSuggestions) { reminder in
                            VStack(alignment: .leading) {
                                Text(reminder.title).font(.headline)
                                Text(reminder.dateText).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                Section("Organizzazione") {
                    Picker("Categoria", selection: $category) {
                        ForEach(["Personale", "Lavoro", "Idee", "Studio"], id: \.self) { Text($0).tag($0) }
                    }
                    Toggle("Fissa in cima", isOn: $isPinned)
                }
            }
            .navigationTitle(existingNote == nil ? "Nuova nota" : "Modifica nota")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annulla") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Salva", action: save).disabled(title.isEmpty && body.isEmpty) }
            }
        }.tint(.purple)
    }

    @MainActor
    private func analyze() async {
        isAnalyzing = true
        defer { isAnalyzing = false }

        let result = await AppleIntelligenceService.analyze(title: title, body: body)
        summary = result.summary
        reminderSuggestions = result.reminders
    }

    private func save() {
        var note = existingNote ?? Note()
        note.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        note.body = body.trimmingCharacters(in: .whitespacesAndNewlines)
        note.category = category
        note.isPinned = isPinned
        note.summary = summary
        note.reminderSuggestions = reminderSuggestions
        onSave(note)
        dismiss()
    }
}

struct CategoryView: View {
    @Environment(\.dismiss) private var dismiss
    let notes: [Note]

    var body: some View {
        NavigationStack {
            List {
                ForEach(["Personale", "Lavoro", "Idee", "Studio"], id: \.self) { category in
                    HStack { Text(category); Spacer(); Text("\(notes.filter { $0.category == category }.count)").foregroundStyle(.secondary) }
                }
            }
            .navigationTitle("Categorie").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fine") { dismiss() } } }
        }
    }
}
