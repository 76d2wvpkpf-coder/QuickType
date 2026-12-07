import SwiftUI

struct StartView: View {
    let store: ScoreStore
    let start: () -> Void
    let showScores: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Text("QuickType")
                .font(.system(size: 48, weight: .bold))
                .titleStyle(Theme.sunrise)

            Text("Type words on a topic you like before the time runs out. You have \(TypingGame.maxLives) lives.")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.85))

            topScores

            Spacer()

            Button("Start", action: start)
                .buttonStyle(.keycap)

            Button("Scores", action: showScores)
                .buttonStyle(.glass)
        }
        .multilineTextAlignment(.center)
    }
}

private extension StartView {
    /// The three best scores, each with its own share button.
    var topScores: some View {
        let best = Array(store.entries.prefix(3))

        return VStack(spacing: 10) {
            if !best.isEmpty {
                Text("Top scores")
                    .font(.title3.bold())
                    .titleStyle(Theme.gold)

                ForEach(Array(best.enumerated()), id: \.element.id) { index, entry in
                    ScoreRow(position: index + 1, entry: entry, isHighlighted: false)
                }
            } else {
                Text("Play to set your first score.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .padding(.top, 8)
        .animation(Theme.screenAnimation, value: store.entries)
    }
}

#Preview {
    StartView(store: ScoreStore(), start: {}, showScores: {})
        .background(Theme.background)
}
