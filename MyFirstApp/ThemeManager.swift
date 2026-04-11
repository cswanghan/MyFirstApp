//
//  ThemeManager.swift
//  MyFirstApp
//
//  Theme management for multiple skins
//

import SwiftUI
import Combine

// MARK: - Theme Type
enum ThemeType: String, CaseIterable, Identifiable {
    case cyberpunk = "赛博朋克"
    case minimal = "极简科技"
    case neon = "霓虹炫彩"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .cyberpunk: return "bolt.fill"
        case .minimal: return "cube.fill"
        case .neon: return "sparkles"
        }
    }

    var description: String {
        switch self {
        case .cyberpunk: return "霓虹光彩，未来科技感"
        case .minimal: return "简洁现代，Apple风格"
        case .neon: return "炫彩霓虹，荧光效果"
        }
    }
}

// MARK: - Theme Manager
class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @Published var currentTheme: ThemeType {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: "selectedTheme")
        }
    }

    private init() {
        if let savedTheme = UserDefaults.standard.string(forKey: "selectedTheme"),
           let theme = ThemeType(rawValue: savedTheme) {
            self.currentTheme = theme
        } else {
            self.currentTheme = .minimal
        }
    }

    // MARK: - Colors for current theme
    var mainBackground: Color {
        switch currentTheme {
        case .cyberpunk: return Color(red: 0.05, green: 0.05, blue: 0.05)
        case .minimal: return Color(red: 0.96, green: 0.96, blue: 0.97)
        case .neon: return Color(red: 0.0, green: 0.0, blue: 0.0)
        }
    }

    var cardBackground: Color {
        switch currentTheme {
        case .cyberpunk: return Color(red: 0.10, green: 0.10, blue: 0.18)
        case .minimal: return Color.white
        case .neon: return Color(red: 0.07, green: 0.07, blue: 0.07)
        }
    }

    var primaryText: Color {
        switch currentTheme {
        case .cyberpunk, .neon: return Color.white
        case .minimal: return Color(red: 0.11, green: 0.11, blue: 0.12)
        }
    }

    var secondaryText: Color {
        switch currentTheme {
        case .cyberpunk, .neon: return Color(red: 0.69, green: 0.69, blue: 0.69)
        case .minimal: return Color(red: 0.53, green: 0.53, blue: 0.55)
        }
    }

    var accentColor: Color {
        switch currentTheme {
        case .cyberpunk: return Color(red: 1.0, green: 0.0, blue: 1.0) // Pink
        case .minimal: return Color(red: 0.0, green: 0.48, blue: 1.0) // Blue
        case .neon: return Color(red: 0.0, green: 1.0, blue: 0.53) // Green
        }
    }

    var secondaryAccent: Color {
        switch currentTheme {
        case .cyberpunk: return Color(red: 0.0, green: 1.0, blue: 1.0) // Cyan
        case .minimal: return Color(red: 0.20, green: 0.78, blue: 0.35) // Green
        case .neon: return Color(red: 1.0, green: 0.2, blue: 0.4) // Red
        }
    }

    var buttonBackground: Color {
        switch currentTheme {
        case .cyberpunk: return Color(red: 0.48, green: 0.0, blue: 1.0) // Purple
        case .minimal: return Color(red: 0.0, green: 0.48, blue: 1.0) // Blue
        case .neon: return Color(red: 0.0, green: 1.0, blue: 0.53) // Green
        }
    }

    var secondaryButtonBackground: Color {
        switch currentTheme {
        case .cyberpunk: return Color(red: 0.15, green: 0.15, blue: 0.25)
        case .minimal: return Color(red: 0.94, green: 0.94, blue: 0.96)
        case .neon: return Color(red: 0.15, green: 0.15, blue: 0.15)
        }
    }

    var cellBackground: Color {
        switch currentTheme {
        case .cyberpunk: return Color(red: 0.12, green: 0.12, blue: 0.20)
        case .minimal: return Color(red: 0.90, green: 0.90, blue: 0.92)
        case .neon: return Color(red: 0.10, green: 0.10, blue: 0.10)
        }
    }

    var emptyCellColor: Color {
        switch currentTheme {
        case .cyberpunk: return Color(red: 0.08, green: 0.08, blue: 0.12)
        case .minimal: return Color(red: 0.85, green: 0.85, blue: 0.87)
        case .neon: return Color(red: 0.08, green: 0.08, blue: 0.08)
        }
    }

    // MARK: - Glow Effect (for cyberpunk/neon)
    var hasGlow: Bool {
        currentTheme != .minimal
    }

    var glowColor: Color {
        accentColor.opacity(0.5)
    }
}

// MARK: - Extension for Color
extension Color {
    static var appMainBackground: Color { ThemeManager.shared.mainBackground }
    static var appCardBackground: Color { ThemeManager.shared.cardBackground }
    static var appPrimaryText: Color { ThemeManager.shared.primaryText }
    static var appSecondaryText: Color { ThemeManager.shared.secondaryText }
    static var appAccent: Color { ThemeManager.shared.accentColor }
    static var appSecondaryAccent: Color { ThemeManager.shared.secondaryAccent }
    static var appButtonBackground: Color { ThemeManager.shared.buttonBackground }
    static var appSecondaryButtonBackground: Color { ThemeManager.shared.secondaryButtonBackground }
    static var appCellBackground: Color { ThemeManager.shared.cellBackground }
    static var appEmptyCell: Color { ThemeManager.shared.emptyCellColor }
    static var appGlow: Color { ThemeManager.shared.glowColor }
}
