//
//  Color+Theme.swift
//  MyFirstApp
//
//  Color extensions for 2048 game theme
//

import SwiftUI

extension Color {
    // MARK: - Base Colors
    static let primaryText = Color(uiColor: UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(red: 0.84, green: 0.80, blue: 0.76, alpha: 1.0)
            : UIColor(red: 0.47, green: 0.43, blue: 0.40, alpha: 1.0)
    })

    static let accent = Color(uiColor: UIColor(red: 0.93, green: 0.76, blue: 0.18, alpha: 1.0))

    // MARK: - Tile Colors
    static func tileBackground(for value: Int) -> Color {
        switch value {
        case 2: return Color(red: 0.93, green: 0.89, blue: 0.85)  // #EEE4DA
        case 4: return Color(red: 0.93, green: 0.88, blue: 0.78)  // #EDE0C8
        case 8: return Color(red: 0.95, green: 0.69, blue: 0.47)  // #F2B179
        case 16: return Color(red: 0.96, green: 0.58, blue: 0.39) // #F59563
        case 32: return Color(red: 0.96, green: 0.49, blue: 0.37) // #F67C5F
        case 64: return Color(red: 0.96, green: 0.37, blue: 0.23) // #F65E3B
        case 128: return Color(red: 0.93, green: 0.81, blue: 0.45) // #EDCF72
        case 256: return Color(red: 0.93, green: 0.80, blue: 0.38) // #EDCC61
        case 512: return Color(red: 0.93, green: 0.78, blue: 0.31) // #EDC850
        case 1024: return Color(red: 0.93, green: 0.77, blue: 0.25) // #EDC53F
        case 2048: return Color(red: 0.93, green: 0.76, blue: 0.18) // #EDC22E
        default: return Color(red: 0.24, green: 0.23, blue: 0.20)   // #3C3A32
        }
    }

    static func tileTextColor(for value: Int) -> Color {
        if value <= 4 {
            return Color(red: 0.47, green: 0.43, blue: 0.40)  // #776E65
        }
        return Color.white
    }
}

// MARK: - Background Colors
extension Color {
    static let mainBackground = Color(red: 0.73, green: 0.68, blue: 0.63)  // #BBADA0
    static let cellBackground = Color(red: 0.80, green: 0.76, blue: 0.70)  // #CDC1B4
    static let emptyCellColor = Color(red: 0.84, green: 0.80, blue: 0.77)   // #D6CDC4
    static let buttonBackground = Color(red: 0.56, green: 0.48, blue: 0.40) // #8F7A66
    static let secondaryButtonBackground = Color(red: 0.97, green: 0.98, blue: 0.98) // #F8F9FA
    static let secondaryButtonText = Color(red: 0.47, green: 0.43, blue: 0.40) // #776E65
}
