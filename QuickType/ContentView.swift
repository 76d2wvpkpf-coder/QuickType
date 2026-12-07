import AVFoundation
import SwiftUI

struct ContentView: View {
    enum Phase: Equatable {
        case intro, start, topics
        case game(Topic)
        case askName(GameResult)
        case leaderboard(highlighted: ScoreEntry.ID?)
    }

    @State private var phase: Phase = .intro
    @State private var showTitle = false
    @State private var scores = ScoreStore()

    @State private var music = BackgroundMusic()
    @State private var sounds = TypingSounds()
    /// Remembered between launches.
    @AppStorage("isMusicEnabled") private var isMusicEnabled = true
    @AppStorage(TypingSounds.isVoiceEnabledKey) private var isVoiceEnabled = true
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var parallax = Parallax()

    var body: some View {
        ZStack {
            switch phase {
            case .intro:
                Text("QuickType")
                    .font(.system(size: 48, weight: .bold))
                    .titleStyle(Theme.sunrise)
                    .scaleEffect(showTitle ? 1 : 0.3)
                    .opacity(showTitle ? 1 : 0)
                    .blur(radius: showTitle ? 0 : 12)
                    .transition(.screen)

            case .start:
                StartView(store: scores, start: { show(.topics) }, showScores: { show(.leaderboard(highlighted: nil)) })
                    .transition(.screen)

            case .topics:
                TopicsView(choose: { topic in show(.game(topic)) }, goBack: { show(.start) })
                    .transition(.screen)

            case .game(let topic):
                TypingGameView(topic: topic, sounds: sounds) { result in show(.askName(result)) }
                    .transition(.screen)

            case .askName(let result):
                AskNameView(
                    result: result,
                    sounds: sounds,
                    save: { name in
                        let entry = scores.add(name: name, result: result)
                        show(.leaderboard(highlighted: entry?.id))
                    },
                    skip: { show(.leaderboard(highlighted: nil)) }
                )
                .transition(.screen)

            case .leaderboard(let highlighted):
                LeaderboardView(
                    store: scores,
                    highlightedID: highlighted,
                    play: { show(.topics) },
                    goHome: { show(.start) }
                )
                .transition(.screen)
            }
        }
        .padding(32)
        // On wide screens the game stays a comfortable column.
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .topTrailing) { controls }
        .background { LivingBackground().ignoresSafeArea() }
        .environment(\.parallax, parallax)
        // One typeface for every screen.
        .fontDesign(.rounded)
        .tint(Theme.orange)
        // The background is always dark enough for light text.
        .preferredColorScheme(.dark)
        .task { try? await intro() }
        .onChange(of: isMusicEnabled, initial: true) { updateMusic() }
        .onChange(of: scenePhase) { updateMusic() }
        .onChange(of: scenePhase, initial: true) { updateParallax() }
        .onChange(of: reduceMotion) { updateParallax() }
        #if os(iOS)
        // Resumes after a phone call, an alarm or another interruption.
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
            .receive(on: DispatchQueue.main)) { _ in updateMusic() }
        #endif
        #if os(macOS)
        // On a Mac the layers follow the pointer.
        .onContinuousHover { phase in
            switch phase {
            case .active(let point): parallax.pointer = point
            case .ended: parallax.pointer = nil
            }
        }
        .background { GeometryReader { proxy in Color.clear.onChange(of: proxy.size, initial: true) { parallax.areaSize = proxy.size } } }
        #endif
    }

    /// Two switches, always in the corner: the music and the voice that says each letter.
    private var controls: some View {
        HStack(spacing: 10) {
            toggleButton(isOn: $isVoiceEnabled, onSymbol: "character.bubble.fill", offSymbol: "character.bubble",
                         onLabel: "Turn off letter voice", offLabel: "Turn on letter voice")
            toggleButton(isOn: $isMusicEnabled, onSymbol: "speaker.wave.2.fill", offSymbol: "speaker.slash.fill",
                         onLabel: "Turn off music", offLabel: "Turn on music")
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private func toggleButton(
        isOn: Binding<Bool>, onSymbol: String, offSymbol: String,
        onLabel: LocalizedStringKey, offLabel: LocalizedStringKey
    ) -> some View {
        Button {
            isOn.wrappedValue.toggle()
        } label: {
            Image(systemName: isOn.wrappedValue ? onSymbol : offSymbol)
                .contentTransition(.symbolEffect(.replace))
                .font(.title3)
                .foregroundStyle(.white)
                .opacity(isOn.wrappedValue ? 1 : 0.6)
                .frame(width: 44, height: 44)
                .glassBackground(in: Circle())
        }
        .accessibilityLabel(isOn.wrappedValue ? onLabel : offLabel)
    }

    /// The layers only move while the app is open, and never with Reduce Motion.
    private func updateParallax() {
        if scenePhase == .active && !reduceMotion { parallax.start() } else { parallax.stop() }
    }

    private func updateMusic() {
        music.setPlaying(isMusicEnabled && scenePhase == .active)
    }

    /// "QuickType" grows in and sharpens, stays on screen for a moment,
    /// then leaves to make room for the start screen.
    private func intro() async throws {
        try await Task.sleep(for: .milliseconds(300))
        withAnimation(.spring(response: 0.9, dampingFraction: 0.6)) {
            showTitle = true
        }
        try await Task.sleep(for: .seconds(2))
        show(.start)
    }

    private func show(_ newPhase: Phase) {
        withAnimation(Theme.screenAnimation) {
            phase = newPhase
        }
    }
}

#Preview {
    ContentView()
}
