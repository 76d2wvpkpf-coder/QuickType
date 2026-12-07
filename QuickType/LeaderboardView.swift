import SwiftUI

/// The saved scores, with the one just added highlighted.
struct LeaderboardView: View {
    let store: ScoreStore
    let highlightedID: ScoreEntry.ID?
    let play: () -> Void
    let goHome: () -> Void

    @State private var isConfirmingClear = false

    var body: some View {
        VStack(spacing: 16) {
            Text("Scores")
                .font(.system(size: 32, weight: .bold))
                .titleStyle(Theme.candy)
                .padding(.top, 28)

            if store.entries.isEmpty {
                Text("No scores saved yet.")
                    .foregroundStyle(.white.opacity(0.85))
                    .frame(maxHeight: .infinity)
                    .transition(.opacity)
            } else {
                list
                    .transition(.opacity)
            }

            Button("Play", action: play)
                .buttonStyle(.keycap)

            Button("Home", action: goHome)
                .buttonStyle(.glass)

            if !store.entries.isEmpty {
                Button("Clear scores") { isConfirmingClear = true }
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.top, 4)
                    .transition(.opacity)
            }
        }
        .multilineTextAlignment(.center)
        .alert("Clear all scores?", isPresented: $isConfirmingClear) {
            Button("Clear", role: .destructive) {
                withAnimation(Theme.screenAnimation) { store.clear() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("They can't be recovered.")
        }
    }

    private var list: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(Array(store.entries.enumerated()), id: \.element.id) { index, entry in
                        ScoreRow(position: index + 1, entry: entry, isHighlighted: entry.id == highlightedID)
                            .id(entry.id)
                    }
                }
                .padding(.vertical, 10)
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            .task {
                guard let highlightedID else { return }
                try? await Task.sleep(for: .milliseconds(500))
                withAnimation(.smooth) { proxy.scrollTo(highlightedID, anchor: .center) }
            }
        }
    }
}

struct ScoreRow: View {
    let position: Int
    let entry: ScoreEntry
    let isHighlighted: Bool

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 10) {
                Text("\(position).")
                    .foregroundStyle(Theme.rankColor(position))
                    .frame(minWidth: 28, alignment: .leading)
                TopicChip(topic: entry.topic ?? .technology, size: 30)
                // No shrinking: the name is cut short instead, so every row looks the same.
                Text(entry.name)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .layoutPriority(1)
                Spacer(minLength: 6)
                Text("\(entry.score) points")
                    .monospacedDigit()
                    .fixedSize()
                    .foregroundStyle((entry.topic ?? .technology).color)
            }
            .accessibilityElement(children: .combine)
            .parallax(2)

            ShareLink(item: entry.shareMessage) {
                Image(systemName: "square.and.arrow.up")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.blue)
                    .frame(width: 34, height: 34)
                    .background(Theme.blue.opacity(0.12), in: Circle())
            }
            .accessibilityLabel("Share score")
        }
        .font(.headline)
        .foregroundStyle(Theme.ink)
        .padding(.leading, 16)
        .padding(.trailing, 10)
        .padding(.vertical, 10)
        .background(.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Theme.orange, lineWidth: isHighlighted ? 4 : 0)
        }
        .parallax(3)
    }
}
