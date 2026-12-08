import SwiftUI

struct ContentView: View {
    @AppStorage("dailyIntention") private var dailyIntention = ""
    @State private var draft = ""
    @State private var didSave = false

    private let midnight = Color(red: 0.06, green: 0.08, blue: 0.20)
    private let lavender = Color(red: 0.72, green: 0.66, blue: 0.98)

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [midnight, Color(red: 0.18, green: 0.16, blue: 0.38)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(lavender)
                    .accessibilityHidden(true)

                VStack(spacing: 8) {
                    Text("New Moon")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                    Text("Un piccolo spazio per i tuoi propositi")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Cosa vuoi portare con te oggi?")
                        .font(.headline)
                        .foregroundStyle(.white)

                    TextField("Scrivi il tuo proposito…", text: $draft, axis: .vertical)
                        .lineLimit(3...5)
                        .padding(14)
                        .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                        .tint(lavender)
                        .accessibilityLabel("Il tuo proposito")

                    Button(action: saveIntention) {
                        HStack {
                            Image(systemName: "sparkles")
                            Text("Salva il proposito")
                        }
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(lavender, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(midnight)
                    }
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)

                    if didSave {
                        Label("Proposito salvato su questo dispositivo", systemImage: "checkmark.circle.fill")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.85))
                            .transition(.opacity)
                    } else if !dailyIntention.isEmpty {
                        Text("Il tuo proposito: \(dailyIntention)")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.75))
                            .lineLimit(3)
                    }
                }
                .padding(20)
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 22))

                Spacer()
                Text("Un nuovo inizio, un passo alla volta.")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.bottom, 12)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .preferredColorScheme(.dark)
    }

    private func saveIntention() {
        let intention = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !intention.isEmpty else { return }

        dailyIntention = intention
        draft = ""
        withAnimation {
            didSave = true
        }
    }
}

#Preview {
    ContentView()
}
