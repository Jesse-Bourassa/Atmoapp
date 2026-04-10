import SwiftUI
import Combine

@MainActor
final class AppSettings: ObservableObject {
    private static let languageKey = "app_language"

    @Published var language: Language {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: Self.languageKey)
        }
    }

    init() {
        let savedLanguage = UserDefaults.standard.string(forKey: Self.languageKey)
        self.language = Language(rawValue: savedLanguage ?? Language.english.rawValue) ?? .english
    }
}
