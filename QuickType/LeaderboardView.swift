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

            if let entry = sharedEntry {
                ShareLink(item: entry.shareMessage) {
                    Label("Share score", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.glass)
                .transition(.opacity)
            }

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

    /// The score just saved, or the best one.
    private var sharedEntry: ScoreEntry? {
        store.entries.first { $0.id == highlightedID } ?? store.entries.first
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
                .padding(.vertical, 4)
            }
            .scrollIndicators(.hidden)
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
        HStack(spacing: 12) {
            Text("\(position).")
                .frame(minWidth: 32, alignment: .leading)
            Image(systemName: (entry.topic ?? .technology).symbol)
                .font(.subheadline)
                .frame(width: 24)
                .accessibilityHidden(true)
            // No shrinking: the name is cut short instead, so every row looks the same.
            Text(entry.name)
                .lineLimit(1)
                .truncationMode(.tail)
                .layoutPriority(1)
            Spacer(minLength: 8)
            Text("\(entry.score) points")
                .monospacedDigit()
                .fixedSize()
        }
        .font(.headline)
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Theme.orange, lineWidth: isHighlighted ? 4 : 0)
        }
        .accessibilityElement(children: .combine)
    }
}
