//
//  ShooterViewModel.swift
//  MyFirstApp
//
//  Space Shooter Game ViewModel
//

import SwiftUI
import Combine

class ShooterViewModel: ObservableObject {
    @Published var playerX: CGFloat = 0
    @Published var bullets: [Bullet] = []
    @Published var enemies: [Enemy] = []
    @Published var score: Int = 0
    @Published var lives: Int = 3
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false

    private var timer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500
    private let playerSize: CGFloat = 40
    private let bulletSize: CGFloat = 8
    private let enemySize: CGFloat = 35
    private var bulletTimer: Timer?
    private var enemyTimer: Timer?

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        playerX = width / 2
    }

    func startNewGame() {
        score = 0
        lives = 3
        isGameOver = false
        gameStarted = false
        bullets.removeAll()
        enemies.removeAll()
        stopTimers()
    }

    func startGame() {
        guard !gameStarted else { return }
        gameStarted = true
        startTimers()
    }

    func movePlayer(to x: CGFloat) {
        playerX = min(max(x, playerSize / 2), gameWidth - playerSize / 2)
    }

    func shoot() {
        guard gameStarted else { return }

        bullets.append(Bullet(
            id: Date().timeIntervalSince1970,
            x: playerX,
            y: gameHeight - 60,
            speed: 8
        ))
    }

    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            self.updateGame()
        }

        enemyTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            self.spawnEnemy()
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        bulletTimer?.invalidate()
        bulletTimer = nil
        enemyTimer?.invalidate()
        enemyTimer = nil
    }

    private func spawnEnemy() {
        guard gameStarted else { return }

        let x = CGFloat.random(in: enemySize...(gameWidth - enemySize))
        let speed = CGFloat.random(in: 1.5...3)

        enemies.append(Enemy(
            id: Date().timeIntervalSince1970,
            x: x,
            y: -enemySize,
            speed: speed,
            type: EnemyType.allCases.randomElement()!
        ))
    }

    private func updateGame() {
        guard gameStarted else { return }

        // Move bullets
        for i in 0..<bullets.count {
            bullets[i].y -= bullets[i].speed
        }

        // Remove bullets off screen
        bullets.removeAll { $0.y < -bulletSize }

        // Move enemies
        for i in 0..<enemies.count {
            enemies[i].y += enemies[i].speed
        }

        // Remove enemies off screen
        enemies.removeAll { $0.y > gameHeight + enemySize }

        // Check collisions
        var bulletsToRemove: [Double] = []
        var enemiesToRemove: [Double] = []

        for bullet in bullets {
            for enemy in enemies {
                if bullet.x >= enemy.x - enemySize / 2 &&
                   bullet.x <= enemy.x + enemySize / 2 &&
                   bullet.y >= enemy.y - enemySize / 2 &&
                   bullet.y <= enemy.y + enemySize / 2 {

                    bulletsToRemove.append(bullet.id)
                    enemiesToRemove.append(enemy.id)
                    score += enemy.type.points
                }
            }
        }

        // Check enemy collision with player
        for enemy in enemies {
            if enemy.y + enemySize / 2 >= gameHeight - 50 &&
               enemy.x >= playerX - playerSize / 2 &&
               enemy.x <= playerX + playerSize / 2 {

                enemiesToRemove.append(enemy.id)
                lives -= 1

                if lives <= 0 {
                    isGameOver = true
                    stopTimers()
                }
            }
        }

        bullets.removeAll { bulletsToRemove.contains($0.id) }
        enemies.removeAll { enemiesToRemove.contains($0.id) }
    }

    func stopGame() {
        stopTimers()
    }
}

struct Bullet: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let speed: CGFloat
}

struct Enemy: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let speed: CGFloat
    let type: EnemyType
}

enum EnemyType: CaseIterable {
    case asteroid
    case ufo
    case spaceship

    var icon: String {
        switch self {
        case .asteroid: return "🪨"
        case .ufo: return "🛸"
        case .spaceship: return "🚀"
        }
    }

    var points: Int {
        switch self {
        case .asteroid: return 10
        case .ufo: return 25
        case .spaceship: return 15
        }
    }
}
