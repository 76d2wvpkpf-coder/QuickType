import Foundation

/// The subject of the words in a game.
enum Topic: String, CaseIterable, Codable, Identifiable {
    case technology, games, health, food, beauty, education, sports

    var id: String { rawValue }

    /// SF Symbol name.
    var symbol: String {
        switch self {
        case .technology: "desktopcomputer"
        case .games: "gamecontroller.fill"
        case .health: "cross.case.fill"
        case .food: "fork.knife"
        case .beauty: "sparkles"
        case .education: "graduationcap.fill"
        case .sports: "figure.run"
        }
    }

    /// The words in the language the app is showing.
    var words: [String] {
        WordBank.words(for: self, in: .current)
    }
}

/// The languages the app is translated to.
enum AppLanguage {
    case english, portuguese

    static var current: AppLanguage {
        Bundle.main.preferredLocalizations.first?.hasPrefix("pt") == true ? .portuguese : .english
    }

    /// Voices to try, from the closest to the user's own region to the most general.
    var speechLanguages: [String] {
        let preferred = Locale.preferredLanguages.filter { $0.hasPrefix(code) }
        switch self {
        case .english: return preferred + ["en-US", "en-GB"]
        case .portuguese: return preferred + ["pt-PT", "pt-BR"]
        }
    }

    private var code: String {
        self == .english ? "en" : "pt"
    }
}

enum WordBank {
    static func words(for topic: Topic, in language: AppLanguage) -> [String] {
        switch language {
        case .english: englishWords[topic] ?? []
        case .portuguese: portugueseWords[topic] ?? []
        }
    }
}

/// How each letter is said out loud, written so that any voice reads it as the letter's name.
enum LetterNames {
    private static let english = [
        "ay", "bee", "sea", "dee", "ee", "eff", "gee", "aitch", "eye", "jay", "kay", "el", "em",
        "en", "oh", "pea", "queue", "are", "ess", "tee", "you", "vee", "double you", "ex", "why", "zee",
    ]
    private static let portuguese = [
        "á", "bê", "cê", "dê", "é", "éfe", "gê", "agá", "i", "jota", "cá", "éle", "ême",
        "ene", "ó", "pê", "quê", "érre", "ésse", "tê", "u", "vê", "dáblio", "xis", "ípsilon", "zê",
    ]

    /// The spoken name of a typed letter. Accents don't matter: "ç" is said as "c".
    static func name(of character: Character, in language: AppLanguage) -> String? {
        let base = String(character).folding(options: .diacriticInsensitive, locale: nil).lowercased()
        guard let ascii = base.unicodeScalars.first?.value, base.count == 1, (97...122).contains(ascii) else { return nil }
        let names = language == .english ? english : portuguese
        return names[Int(ascii) - 97]
    }
}
