//
//  Constants.swift
//  MyFirstApp
//
//  2048 Game Constants
//

import SwiftUI

enum GameConstants {
    static let gridSize = 4
    static let cellSpacing: CGFloat = 8
    static let horizontalPadding: CGFloat = 16
    static let cornerRadius: CGFloat = 8
    static let containerCornerRadius: CGFloat = 12
    static let buttonCornerRadius: CGFloat = 10

    // Animation durations
    static let moveAnimationDuration: Double = 0.15
    static let mergeAnimationDuration: Double = 0.2
    static let appearAnimationDuration: Double = 0.15

    // Gesture
    static let minSwipeDistance: CGFloat = 30

    // Tile font sizes
    static let fontSizeSmall: CGFloat = 48
    static let fontSizeMedium: CGFloat = 40
    static let fontSizeLarge: CGFloat = 32
    static let fontSizeXLarge: CGFloat = 24
    static let fontSizeXXLarge: CGFloat = 20
}

enum UserDefaultsKeys {
    static let bestScore = "bestScore"
    static let soundEnabled = "soundEnabled"
    static let vibrationEnabled = "vibrationEnabled"
    static let gameState = "gameState"
}
