import AVFoundation

/// The little notes played while typing. Letter after letter, they form a short tune.
@MainActor
final class TypingSounds {
    private static let noteCount = 8

    /// Whether the letters are said out loud. Remembered between launches.
    static let isVoiceEnabledKey = "isVoiceEnabled"

    private let notes: [AVAudioPlayer]
    private let error: AVAudioPlayer?
    private let synthesizer = AVSpeechSynthesizer()

    init() {
        notes = (0..<Self.noteCount).compactMap { Self.load("Key\($0)") }
        error = Self.load("KeyError")
    }

    func playKey(at position: Int) {
        guard !notes.isEmpty else { return }
        play(notes[position % notes.count])
    }

    func playError() {
        play(error)
    }

    /// Says the typed letter. A new letter cuts the previous one short, so fast typing isn't left behind.
    func speak(_ character: Character) {
        let language = AppLanguage.current
        guard UserDefaults.standard.object(forKey: Self.isVoiceEnabledKey) as? Bool ?? true,
              let name = LetterNames.name(of: character, in: language) else { return }

        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: name)
        utterance.voice = language.speechLanguages.lazy.compactMap { AVSpeechSynthesisVoice(language: $0) }.first
        utterance.rate = min(AVSpeechUtteranceMaximumSpeechRate, AVSpeechUtteranceDefaultSpeechRate * 1.15)
        utterance.volume = 0.9
        synthesizer.speak(utterance)
    }

    private static func load(_ name: String) -> AVAudioPlayer? {
        let url = Bundle.main.url(forResource: name, withExtension: "wav")
        let player = url.flatMap { try? AVAudioPlayer(contentsOf: $0) }
        player?.volume = 0.6
        // Loaded ahead of time, so the first key has no delay.
        player?.prepareToPlay()
        return player
    }

    private func play(_ player: AVAudioPlayer?) {
        player?.currentTime = 0
        player?.play()
    }
}
