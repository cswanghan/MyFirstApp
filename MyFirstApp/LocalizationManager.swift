//
//  LocalizationManager.swift
//  MyFirstApp
//
//  Manages app localization and language settings
//

import SwiftUI
import Combine

// Supported languages
enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case simplifiedChinese = "zh-Hans"
    case traditionalChinese = "zh-Hant"
    case japanese = "ja"
    case korean = "ko"
    case french = "fr"
    case german = "de"
    case spanish = "es"
    case italian = "it"
    case portuguese = "pt"
    case russian = "ru"
    case arabic = "ar"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .simplifiedChinese: return "简体中文"
        case .traditionalChinese: return "繁體中文"
        case .japanese: return "日本語"
        case .korean: return "한국어"
        case .french: return "Français"
        case .german: return "Deutsch"
        case .spanish: return "Español"
        case .italian: return "Italiano"
        case .portuguese: return "Português"
        case .russian: return "Русский"
        case .arabic: return "العربية"
        }
    }

    var localeIdentifier: String {
        switch self {
        case .english: return "en"
        case .simplifiedChinese: return "zh-Hans"
        case .traditionalChinese: return "zh-Hant"
        case .japanese: return "ja"
        case .korean: return "ko"
        case .french: return "fr"
        case .german: return "de"
        case .spanish: return "es"
        case .italian: return "it"
        case .portuguese: return "pt"
        case .russian: return "ru"
        case .arabic: return "ar"
        }
    }
}

class LocalizationManager: ObservableObject {
    static let shared = LocalizationManager()

    @Published var currentLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: "appLanguage")
            updateLocale()
        }
    }

    @Published var locale: Locale

    private init() {
        // Load saved language or default to English
        let language: AppLanguage
        if let savedLanguage = UserDefaults.standard.string(forKey: "appLanguage"),
           let loaded = AppLanguage(rawValue: savedLanguage) {
            language = loaded
        } else {
            language = .english
        }
        self.currentLanguage = language
        self.locale = Locale(identifier: language.localeIdentifier)
    }

    private func updateLocale() {
        self.locale = Locale(identifier: currentLanguage.localeIdentifier)
    }

    // Localized string helper
    func localizedString(_ key: String) -> String {
        return NSLocalizedString(key, bundle: .main, value: key, comment: "")
    }

    // Get localized string with parameters
    func localizedString(_ key: String, _ arguments: CVarArg...) -> String {
        let format = localizedString(key)
        return String(format: format, arguments: arguments)
    }
}

// View extension for easy localization
extension View {
    func localizableText(_ key: String) -> some View {
        self.environment(\.locale, LocalizationManager.shared.locale)
    }
}

// Custom Text that auto-localizes
struct LocalizedText: View {
    let key: String
    @State private var text: String = ""

    var body: some View {
        Text(text)
            .onAppear {
                text = NSLocalizedString(key, bundle: .main, value: key, comment: "")
            }
    }
}

// Convenience function for localization
func L(_ key: String) -> String {
    return NSLocalizedString(key, bundle: .main, value: key, comment: "")
}

func L(_ key: String, _ arguments: CVarArg...) -> String {
    let format = NSLocalizedString(key, bundle: .main, value: key, comment: "")
    return String(format: format, arguments: arguments)
}
