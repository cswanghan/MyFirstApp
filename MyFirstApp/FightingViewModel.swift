//
//  FightingViewModel.swift
//  MyFirstApp
//
//  Fighting Game ViewModel - 拳皇格斗
//

import SwiftUI
import Combine

class FightingViewModel: ObservableObject {
    @Published var playerHealth: Int = 100
    @Published var enemyHealth: Int = 100
    @Published var round: Int = 1
    @Published var roundsWon: Int = 0
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false
    @Published var playerHit: Bool = false
    @Published var enemyHit: Bool = false
    @Published var roundWon: Bool = false

    @Published var playerState: FighterState = .idle
    @Published var enemyState: FighterState = .idle

    private var gameTimer: Timer?
    private var enemyTimer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 400
    private var isPlayerTurn: Bool = true

    enum FighterState {
        case idle
        case attacking
        case defending
        case special
        case healing

        var emoji: String {
            switch self {
            case .idle: return "🥋"
            case .attacking: return "👊"
            case .defending: return "🛡️"
            case .special: return "⚡"
            case .healing: return "💚"
            }
        }
    }

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
    }

    func startNewGame() {
        playerHealth = 100
        enemyHealth = 100
        round = 1
        roundsWon = 0
        isGameOver = false
        gameStarted = false
        playerHit = false
        enemyHit = false
        playerState = .idle
        enemyState = .idle
        isPlayerTurn = true
        stopTimers()
    }

    func startGame() {
        guard !gameStarted else { return }
        gameStarted = true
        startEnemyAI()
    }

    func attack() {
        guard gameStarted && !isGameOver else {
            if !gameStarted {
                startGame()
            }
            return
        }

        playerState = .attacking
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.playerState = .idle
        }

        let damage = Int.random(in: 15...25)
        enemyHealth = max(0, enemyHealth - damage)
        enemyHit = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.enemyHit = false
        }

        checkRoundEnd()
    }

    func defend() {
        guard gameStarted && !isGameOver else { return }

        playerState = .defending
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.playerState = .idle
        }

        // Defending reduces damage
    }

    func specialAttack() {
        guard gameStarted && !isGameOver else { return }

        playerState = .special
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.playerState = .idle
        }

        let damage = Int.random(in: 30...45)
        enemyHealth = max(0, enemyHealth - damage)
        enemyHit = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.enemyHit = false
        }

        checkRoundEnd()
    }

    func heal() {
        guard gameStarted && !isGameOver else { return }

        playerState = .healing
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.playerState = .idle
        }

        let healAmount = Int.random(in: 15...25)
        playerHealth = min(100, playerHealth + healAmount)
    }

    private func startEnemyAI() {
        enemyTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { _ in
            self.enemyTurn()
        }
    }

    private func enemyTurn() {
        guard gameStarted && !isGameOver else { return }

        let action = Int.random(in: 0...3)

        switch action {
        case 0:
            enemyState = .attacking
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.enemyState = .idle
            }

            let damage = Int.random(in: 10...20)
            let isDefending = playerState == .defending
            let actualDamage = isDefending ? damage / 2 : damage
            playerHealth = max(0, playerHealth - actualDamage)
            playerHit = true

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                self.playerHit = false
            }

        case 1:
            enemyState = .defending
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.enemyState = .idle
            }

        case 2:
            enemyState = .special
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.enemyState = .idle
            }

            let damage = Int.random(in: 25...35)
            let isDefending = playerState == .defending
            let actualDamage = isDefending ? damage / 2 : damage
            playerHealth = max(0, playerHealth - actualDamage)
            playerHit = true

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.playerHit = false
            }

        default:
            enemyState = .healing
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.enemyState = .idle
            }

            let healAmount = Int.random(in: 10...20)
            enemyHealth = min(100, enemyHealth + healAmount)
        }

        checkRoundEnd()
    }

    private func checkRoundEnd() {
        if playerHealth <= 0 || enemyHealth <= 0 {
            if enemyHealth <= 0 {
                roundsWon += 1
                roundWon = true
            } else {
                roundWon = false
            }
        }
    }

    func nextRound() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if self.roundsWon >= 2 {
                self.isGameOver = true
                self.stopTimers()
            } else if self.round >= 3 {
                self.isGameOver = true
                self.stopTimers()
            } else {
                self.round += 1
                self.playerHealth = 100
                self.enemyHealth = 100
                self.roundWon = false
            }
        }
    }

    private func stopTimers() {
        gameTimer?.invalidate()
        gameTimer = nil
        enemyTimer?.invalidate()
        enemyTimer = nil
    }

    func stopGame() {
        stopTimers()
    }
}
