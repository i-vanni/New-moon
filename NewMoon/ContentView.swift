import SwiftUI

struct Note: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var body: String
    var category: String
    var isPinned: Bool
    var createdAt: Date
    var modifiedAt: Date

    init(title: String = "", body: String = "", category: String = "Personale", isPinned: Bool = false) {
        id = UUID()
        self.title = title
        self.body = body
        self.category = category
        self.isPinned = isPinned
        createdAt = Date()
        modifiedAt = Date()
    }
}

struct ContentView: View {
    @AppStorage("newmoon.notes") private var notesData = Data()
    @State private var notes: [Note] = []
    @State private var searchText = ""
    @State private var showEditor = false
    @State private var editingNote: Note?
    @State private var showCategories = false

    private let categories = ["Personale", "Lavoro", "Idee", "Studio"]

    private var filteredNotes: [Note] {
        notes
            .filter { searchText.isEmpty || $0.title.localizedCaseInsensitiveContains(searchText) || $0.body.localizedCaseInsensitiveContains(searchText) }
            .sorted {
                if $0.isPinned != $1.isPinned { return $0.isPinned }
                return $0.modifiedAt > $1.modifiedAt
            }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                background

                VStack(spacing: 0) {
                    if notes.isEmpty {
                        emptyState
                    } else {
                        notesList
                    }
                }
            }
            .navigationTitle("New Moon")
            .toolbarTitleDisplayMode(.inlineLarge)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showEditor = true
                        editingNote = nil
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                    .accessibilityLabel("Crea una nota")
                }

                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showCategories = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                    .accessibilityLabel("Categorie")
                }
            }
            .searchable(text: $searchText, prompt: "Cerca nelle note")
            .sheet(isPresented: $showEditor) {
                EditorView(note: editingNote) { savedNote in
                    save(savedNote)
                }
            }
            .sheet(isPresented: $showCategories) {
                CategoryView(notes: notes)
            }
            .onAppear(perform: loadNotes)
        }
        .tint(.purple)
    }

    private var background: some View {
        LinearGradient(
            colors: [Color(red: 0.04, green: 0.06, blue: 0.16), Color(red: 0.13, green: 0.12, blue: 0.28)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "moon.stars.fill")
                .font(.system(size: 72))
                .foregroundStyle(.purple.opacity(0.85))

            Text("La tua mente, più leggera")
                .font(.title2.bold())
                .foregroundStyle(.white)
            Text("Crea la prima nota e inizia a raccogliere idee, progetti e ispirazioni.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.68))
                .padding(.horizontal, 44)

            Button {
                showEditor = true
            } label: {
                Label("Crea una nota", systemImage: "plus")
                    .fontWeight(.semibold)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(.purple.opacity(0.8), in: Capsule())
            }
            Spacer()
        }
    }

    private var notesList: some View {
        List {
            ForEach(filteredNotes) { note in
                NoteCard(note: note)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .contentShape(Rectangle())
                    .onTapGesture {
                        editingNote = note
                        showEditor = true
                    }
                    .swipeActions(edge: .leading) {
                        Button {
                            togglePin(note)
                        } label: {
                            Label(note.isPinned ? "Togli" : "Fissa", systemImage: note.isPinned ? "pin.slash.fill" : "pin.fill")
                        }
                        .tint(.yellow)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            delete(note)
                        } label: {
                            Label("Elimina", systemImage: "trash")
                        }
                    }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .overlay {
            if filteredNotes.isEmpty {
                ContentUnavailableView("Nessun risultato", systemImage: "magnifyingglass", description: Text("Prova una ricerca diversa."))
                    .foregroundStyle(.white)
            }
        }
    }

    private func loadNotes() {
        guard !notesData.isEmpty,
              let decoded = try? JSONDecoder().decode([Note].self, from: notesData) else { return }
        notes = decoded
    }

    private func persist() {
        if let encoded = try? JSONEncoder().encode(notes) {
            notesData = encoded
        }
    }

    private func save(_ savedNote: Note) {
        if let index = notes.firstIndex(where: { $0.id == savedNote.id }) {
            var updated = savedNote
            updated.modifiedAt = Date()
            notes[index] = updated
        } else {
            var inserted = savedNote
            inserted.modifiedAt = Date()
            notes.insert(inserted, at: 0)
        }
        persist()
    }

    private func delete(_ note: Note) {
        withAnimation {
            notes.removeAll { $0.id == note.id }
            persist()
        }
    }

    private func togglePin(_ note: Note) {
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index].isPinned.toggle()
            notes[index].modifiedAt = Date()
            persist()
        }
    }
}

struct NoteCard: View {
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    if !note.title.isEmpty {
                        Text(note.title)
                            .font(.headline)
                            .foregroundStyle(.white)
                    }

                    if !note.body.isEmpty {
                        Text(note.body)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.72))
                            .lineLimit(3)
                    }
                }

                Spacer()

                if note.isPinned {
                    Image(systemName: "pin.fill")
                        .font(.caption)
                        .foregroundStyle(.yellow)
                }
            }

            HStack {
                Label(note.category, systemImage: categoryIcon)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.purple.opacity(0.95))
                Spacer()
                Text(note.modifiedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.45))
            }
        }
        .padding(16)
        .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var categoryIcon: String {
        switch note.category {
        case "Lavoro": return "briefcase.fill"
        case "Idee": return "lightbulb.fill"
        case "Studio": return "book.fill"
        default: return "person.fill"
        }
    }
}

struct EditorView: View {
    @Environment(\ .dismiss) private var dismiss
    @State private var title: String
    @State private var body: String
    @State private var category: String
    @State private var isPinned: Bool

    let existingNote: Note?
    let onSave: (Note) -> Void

    init(note: Note?, onSave: @escaping (Note) -> Void) {
        existingNote = note
        self.onSave = onSave
        _title = State(initialValue: note?.title ?? "")
        _body = State(initialValue: note?.body ?? "")
        _category = State(initialValue: note?.category ?? "Personale")
        _isPinned = State(initialValue: note?.isPinned ?? false)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Nota") {
                    TextField("Titolo", text: $title)
                    TextField("Scrivi qualcosa...", text: $body, axis: .vertical)
                        .lineLimit(4...12)
                }

                Section("Organizzazione") {
                    Picker("Categoria", selection: $category) {
                        ForEach(["Personale", "Lavoro", "Idee", "Studio"], id: \.self) { item in
                            Text(item).tag(item)
                        }
                    }

                    Toggle("Fissa in cima", isOn: $isPinned)
                }
            }
            .navigationTitle(existingNote == nil ? "Nuova nota" : "Modifica nota")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annulla") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva", action: save)
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .tint(.purple)
    }

    private func save() {
        var note = existingNote ?? Note()
        note.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        note.body = body.trimmingCharacters(in: .whitespacesAndNewlines)
        note.category = category
        note.isPinned = isPinned
        onSave(note)
        dismiss()
    }
}

struct CategoryView: View {
    @Environment(\ .dismiss) private var dismiss
    let notes: [Note]

    var body: some View {
        NavigationStack {
            List {
                ForEach(["Personale", "Lavoro", "Idee", "Studio"], id: \.self) { category in
                    HStack {
                        Text(category)
                        Spacer()
                        Text("\(notes.filter { $0.category == category }.count)")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Categorie")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fine") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
