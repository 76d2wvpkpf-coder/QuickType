import SwiftUI

struct StartView: View {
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

            Spacer()

            Button("Start", action: start)
                .buttonStyle(.keycap)

            Button("Scores", action: showScores)
                .buttonStyle(.glass)
        }
        .multilineTextAlignment(.center)
    }
}

#Preview {
    StartView(start: {}, showScores: {})
        .background(Theme.background)
}
