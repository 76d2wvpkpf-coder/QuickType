import SwiftUI

/// Asks who played, to save the score.
struct AskNameView: View {
    let result: GameResult
    let sounds: TypingSounds
    let save: (String) -> Void
    let skip: () -> Void

    @State private var name = ""
    @FocusState private var isFieldFocused: Bool

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("You scored \(result.score) points!")
                .font(.system(size: 30, weight: .bold))
                .titleStyle(Theme.sunrise)

            Text("What is your name?")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.85))

            TextField("Type your name", text: $name)
                .font(.title3)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(14)
                .keycap()
                // Keeps the placeholder readable on the white field.
                .environment(\.colorScheme, .light)
                .textContentType(.name)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused($isFieldFocused)
                .onSubmit(submit)
                .onChange(of: name) { oldValue, newValue in
                    if newValue.count > ScoreStore.maxNameLength {
                        name = String(newValue.prefix(ScoreStore.maxNameLength))
                    } else if newValue.count > oldValue.count, let typed = newValue.last {
                        sounds.playKey(at: newValue.count)
                        sounds.speak(typed)
                    }
                }

            Button("Save", action: submit)
                .buttonStyle(.keycap)
                .disabled(!canSave)
                .padding(.top, 8)

            Button("Don't save", action: skip)
                .buttonStyle(.glass)
        }
        .multilineTextAlignment(.center)
        .frame(maxHeight: .infinity)
        .task {
            try? await Task.sleep(for: .milliseconds(600))
            isFieldFocused = true
        }
    }

    private func submit() {
        guard canSave else { return }
        save(name)
    }
}

#Preview {
    AskNameView(result: GameResult(score: 120, levelsCompleted: 2, topic: .technology), sounds: TypingSounds(), save: { _ in }, skip: {})
        .background(Theme.background)
}
