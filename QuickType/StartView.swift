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
    /// The three best scores, and a way to share the best one.
    var topScores: some View {
        let best = Array(store.entries.prefix(3))

        return VStack(spacing: 10) {
            if let first = best.first {
                Text("Top scores")
                    .font(.headline)

                ForEach(Array(best.enumerated()), id: \.element.id) { index, entry in
                    ScoreRow(position: index + 1, entry: entry, isHighlighted: false)
                }

                ShareLink(item: first.shareMessage) {
                    Label("Share score", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.glass)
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
