import Foundation

/// Supported languages for the app
enum AppLanguage: String, CaseIterable {
    case english = "en"
    case korean = "ko"
    case japanese = "ja"
    case chineseSimplified = "zh-Hans"
    case spanish = "es"

    var displayName: String {
        switch self {
        case .english: return "English"
        case .korean: return "한국어"
        case .japanese: return "日本語"
        case .chineseSimplified: return "中文"
        case .spanish: return "Español"
        }
    }

    var localeIdentifier: String {
        rawValue
    }
}

/// Manages localization for the app with fallback to English
final class LocalizationManager: ObservableObject {
    static let shared = LocalizationManager()

    private static let languageKey = "com.ranchlegends.preferredLanguage"

    @Published var currentLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: Self.languageKey)
            loadBundle()
        }
    }

    private var localizedBundle: Bundle = .main

    private init() {
        // Fallback chain: userSelectedLanguage -> iOS locale -> "en"
        if let saved = UserDefaults.standard.string(forKey: Self.languageKey),
           let language = AppLanguage(rawValue: saved) {
            self.currentLanguage = language
        } else {
            self.currentLanguage = Self.detectSystemLanguage()
        }
        loadBundle()
    }

    /// Detect the best matching language from iOS system settings
    private static func detectSystemLanguage() -> AppLanguage {
        let preferredLanguages = Locale.preferredLanguages

        for lang in preferredLanguages {
            if let match = AppLanguage(rawValue: lang) {
                return match
            }

            let prefix = String(lang.prefix(2))
            if let match = AppLanguage(rawValue: prefix) {
                return match
            }

            if lang.hasPrefix("zh-Hans") || lang.hasPrefix("zh-CN") {
                return .chineseSimplified
            }
        }

        return .english
    }

    /// Load the .lproj bundle for the current language
    private func loadBundle() {
        if let path = Bundle.main.path(forResource: currentLanguage.rawValue, ofType: "lproj"),
           let bundle = Bundle(path: path) {
            localizedBundle = bundle
        } else {
            // Fallback to English bundle
            if let enPath = Bundle.main.path(forResource: "en", ofType: "lproj"),
               let enBundle = Bundle(path: enPath) {
                localizedBundle = enBundle
            } else {
                localizedBundle = .main
            }
        }
    }

    /// Switch language at runtime — immediately updates all UI via @Published
    func setLanguage(_ language: AppLanguage) {
        currentLanguage = language
    }

    /// Get localized string for a key using current language bundle
    func localized(_ key: String) -> String {
        let value = localizedBundle.localizedString(forKey: key, value: nil, table: nil)
        // If key not found in current language, fall back to English
        if value == key, currentLanguage != .english {
            if let enPath = Bundle.main.path(forResource: "en", ofType: "lproj"),
               let enBundle = Bundle(path: enPath) {
                return enBundle.localizedString(forKey: key, value: key, table: nil)
            }
        }
        return value
    }

    /// Convenience: t() alias
    func t(_ key: String) -> String {
        localized(key)
    }

    /// Get all supported languages
    var supportedLanguages: [AppLanguage] {
        AppLanguage.allCases
    }
}
