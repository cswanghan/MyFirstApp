//
//  KungfuViewModel.swift
//  MyFirstApp
//
//  Kungfu Game ViewModel
//

import SwiftUI
import Combine

class KungfuViewModel: ObservableObject {
    @Published var playerX: CGFloat = 0
    @Published var playerY: CGFloat = 0
    @Published var enemies: [KungfuEnemy] = []
    @Published var score: Int = 0
    @Published var combo: Int = 0
    @Published var maxCombo: Int = 0
    @Published var health: Int = 100
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false
    @Published var facingRight: Bool = true
    @Published var isAttacking: Bool = false

    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500
    private var timer: Timer?
    private var spawnTimer: Timer?
    private var attackTimer: Timer?
    private let playerSize: CGFloat = 50

    func setGameSize(_ size: CGSize) {
        gameWidth = size.width - 32
        gameHeight = size.height - 160
        playerX = gameWidth / 2
        playerY = gameHeight - 60
    }

    func startNewGame() {
        score = 0
        combo = 0
        maxCombo = 0
        health = 100
        isGameOver = false
        gameStarted = false
        enemies.removeAll()
        playerX = gameWidth / 2
        playerY = gameHeight - 60
        stopTimers()
    }

    func startGame(in size: CGSize) {
        guard !gameStarted else { return }
        gameStarted = true
        startTimers()
    }

    func movePlayer(to location: CGPoint, in size: CGSize) {
        let gameHeight = size.height - 160

        if location.x > playerX + 5 {
            facingRight = true
        } else if location.x < playerX - 5 {
            facingRight = false
        }

        playerX = min(max(location.x, playerSize / 2), gameWidth - playerSize / 2)
        playerY = min(max(location.y, playerSize / 2), gameHeight - playerSize / 2)
    }

    func attack() {
        guard gameStarted, !isAttacking else { return }
        isAttacking = true

        // Check for enemy hit
        let attackRange: CGFloat = 80
        var hitEnemy = false

        for i in 0..<enemies.count {
            let distance = abs(enemies[i].x - playerX)
            if distance < attackRange && abs(enemies[i].y - playerY) < 40 {
                enemies[i].health -= 50
                enemies[i].isHit = true
                hitEnemy = true

                if enemies[i].health <= 0 {
                    score += enemies[i].type.points * (combo + 1)
                    combo += 1
                    maxCombo = max(maxCombo, combo)
                }
            }
        }

        if !hitEnemy {
            combo = 0
        }

        attackTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: false) { _ in
            self.isAttacking = false
            for i in 0..<self.enemies.count {
                self.enemies[i].isHit = false
            }
        }
    }

    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            self.updateGame()
        }

        spawnTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            self.spawnEnemy()
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        spawnTimer?.invalidate()
        spawnTimer = nil
        attackTimer?.invalidate()
        attackTimer = nil
    }

    private func spawnEnemy() {
        guard gameStarted else { return }

        let fromLeft = Bool.random()
        let x = fromLeft ? -30 : gameWidth + 30

        enemies.append(KungfuEnemy(
            id: Date().timeIntervalSince1970,
            x: x,
            y: gameHeight - 60,
            speed: CGFloat.random(in: 1.5...3),
            type: KungfuEnemyType.allCases.randomElement()!,
            health: 100,
            facingRight: fromLeft
        ))
    }

    private func updateGame() {
        guard gameStarted else { return }

        // Remove dead enemies
        enemies.removeAll { $0.health <= 0 }

        // Move enemies
        for i in 0..<enemies.count {
            if enemies[i].x < playerX {
                enemies[i].x += enemies[i].speed
                enemies[i].facingRight = true
            } else {
                enemies[i].x -= enemies[i].speed
                enemies[i].facingRight = false
            }
        }

        // Check collision with player
        for enemy in enemies {
            if abs(enemy.x - playerX) < playerSize / 2 + enemy.size / 3 &&
               abs(enemy.y - playerY) < 30 {
                health -= 10
                combo = 0
                enemies.removeAll { $0.id == enemy.id }

                if health <= 0 {
                    isGameOver = true
                    stopTimers()
                    return
                }
            }
        }

        // Remove enemies off screen (escaped)
        enemies.removeAll { $0.x < -50 || $0.x > gameWidth + 50 }
    }

    func stopGame() {
        stopTimers()
    }
}

struct KungfuEnemy: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let speed: CGFloat
    let type: KungfuEnemyType
    var health: Int
    var facingRight: Bool
    var isHit: Bool = false

    var size: CGFloat {
        type.size
    }
}

enum KungfuEnemyType: CaseIterable {
    case boxer
    case ninja
    case wrestler

    var icon: String {
        switch self {
        case .boxer: return "figure.boxing"
        case .ninja: return "figure.kungfu"
        case .wrestler: return "figure.wrestling"
        }
    }

    var color: Color {
        switch self {
        case .boxer: return .red
        case .ninja: return .black
        case .wrestler: return .green
        }
    }

    var points: Int {
        switch self {
        case .boxer: return 10
        case .ninja: return 25
        case .wrestler: return 15
        }
    }

    var size: CGFloat {
        switch self {
        case .boxer: return 40
        case .ninja: return 35
        case .wrestler: return 50
        }
    }
}
