//
//  SettingsManager.swift
//  MyFirstApp
//
//  Settings manager for sound and vibration
//

import Foundation
import SwiftUI
import Combine

class SettingsManager: ObservableObject {
    static let shared = SettingsManager()

    @Published var soundEnabled: Bool {
        didSet {
            UserDefaults.standard.set(soundEnabled, forKey: UserDefaultsKeys.soundEnabled)
        }
    }

    @Published var vibrationEnabled: Bool {
        didSet {
            UserDefaults.standard.set(vibrationEnabled, forKey: UserDefaultsKeys.vibrationEnabled)
        }
    }

    private init() {
        self.soundEnabled = UserDefaults.standard.object(forKey: UserDefaultsKeys.soundEnabled) as? Bool ?? true
        self.vibrationEnabled = UserDefaults.standard.object(forKey: UserDefaultsKeys.vibrationEnabled) as? Bool ?? true
    }

    func resetBestScore() {
        UserDefaults.standard.removeObject(forKey: UserDefaultsKeys.bestScore)
        NotificationCenter.default.post(name: .bestScoreDidChange, object: nil)
    }
}

extension Notification.Name {
    static let bestScoreDidChange = Notification.Name("bestScoreDidChange")
    static let gameStateDidChange = Notification.Name("gameStateDidChange")
}
