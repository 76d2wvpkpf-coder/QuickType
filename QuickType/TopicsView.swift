import SwiftUI

extension Topic {
    var title: LocalizedStringKey {
        switch self {
        case .technology: "Technology"
        case .games: "Games"
        case .health: "Health"
        case .food: "Food"
        case .beauty: "Beauty"
        case .education: "Education"
        case .sports: "Sports"
        }
    }
}

extension Topic {
    /// The same names as `title`, as plain text, for places where a view can't be used.
    var localizedName: String {
        switch self {
        case .technology: String(localized: "Technology")
        case .games: String(localized: "Games")
        case .health: String(localized: "Health")
        case .food: String(localized: "Food")
        case .beauty: String(localized: "Beauty")
        case .education: String(localized: "Education")
        case .sports: String(localized: "Sports")
        }
    }
}

/// Where the player chooses the subject of the words.
struct TopicsView: View {
    let choose: (Topic) -> Void
    let goBack: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Choose a topic")
                .font(.system(size: 32, weight: .bold))
                .titleStyle(Theme.lagoon)
                .padding(.top, 28)

            ScrollView {
                VStack(spacing: 10) {
                    ForEach(Topic.allCases) { topic in
                        Button { choose(topic) } label: {
                            HStack(spacing: 14) {
                                TopicChip(topic: topic, size: 38)
                                Text(topic.title)
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                        }
                        .buttonStyle(.keycap)
                    }
                }
                .padding(.vertical, 10)
            }
            .scrollIndicators(.hidden)
            // The moving layers and shadows are never cut at the edge of the list.
            .scrollClipDisabled()

            Button("Back", action: goBack)
                .buttonStyle(.glass)
        }
        .multilineTextAlignment(.center)
    }
}

#Preview {
    TopicsView(choose: { _ in }, goBack: {})
        .padding(32)
        .background(Theme.background)
}
