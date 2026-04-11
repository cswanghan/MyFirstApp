//
//  ThunderShooterViewModel.swift
//  MyFirstApp
//
//  Thunder Shooter Game ViewModel - 雷电射击
//

import SwiftUI
import Combine

class ThunderShooterViewModel: ObservableObject {
    @Published var playerX: CGFloat = 0
    @Published var bullets: [ThunderBullet] = []
    @Published var powerBullets: [PowerBullet] = []
    @Published var enemies: [ThunderEnemy] = []
    @Published var stars: [Star] = []
    @Published var score: Int = 0
    @Published var powerLevel: Int = 0
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false
    @Published var enemiesDestroyed: Int = 0

    private var timer: Timer?
    private var enemyTimer: Timer?
    private var starTimer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500
    private let playerSize: CGFloat = 40
    private var spawnRate: TimeInterval = 2.0

    struct Star: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var size: CGFloat
        var opacity: Float
        var speed: CGFloat
    }

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        playerX = width / 2
        initializeStars()
    }

    func initializeStars() {
        stars = (0..<50).map { _ in
            Star(
                x: CGFloat.random(in: 0...gameWidth),
                y: CGFloat.random(in: 0...gameHeight),
                size: CGFloat.random(in: 1...3),
                opacity: Float.random(in: 0.3...1.0),
                speed: CGFloat.random(in: 2...5)
            )
        }
    }

    func startNewGame() {
        score = 0
        powerLevel = 0
        isGameOver = false
        gameStarted = false
        enemiesDestroyed = 0
        bullets.removeAll()
        powerBullets.removeAll()
        enemies.removeAll()
        spawnRate = 2.0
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

        bullets.append(ThunderBullet(
            id: Date().timeIntervalSince1970,
            x: playerX,
            y: gameHeight - 80,
            speed: 10,
            isSuper: false
        ))
    }

    func useSuperPower() {
        guard gameStarted && powerLevel >= 100 else { return }

        powerLevel = 0

        // Shoot power bullets in a spread
        for i in -2...2 {
            powerBullets.append(PowerBullet(
                id: Date().timeIntervalSince1970 + Double(i),
                x: playerX + CGFloat(i) * 15,
                y: gameHeight - 80,
                speed: 15
            ))
        }
    }

    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            self.updateGame()
        }

        enemyTimer = Timer.scheduledTimer(withTimeInterval: spawnRate, repeats: true) { _ in
            self.spawnEnemy()
        }

        starTimer = Timer.scheduledTimer(withTimeInterval: 1.0/30.0, repeats: true) { _ in
            self.updateStars()
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        enemyTimer?.invalidate()
        enemyTimer = nil
        starTimer?.invalidate()
        starTimer = nil
    }

    private func updateStars() {
        for i in 0..<stars.count {
            stars[i].y += stars[i].speed
            if stars[i].y > gameHeight {
                stars[i].y = 0
                stars[i].x = CGFloat.random(in: 0...gameWidth)
            }
        }
    }

    private func spawnEnemy() {
        guard gameStarted else { return }

        let isBoss = score > 500 && Int.random(in: 0...10) == 0
        let type = ThunderEnemyType.allCases.randomElement()!

        let x = CGFloat.random(in: 30...(gameWidth - 30))
        let speed = isBoss ? 1.0 : CGFloat.random(in: 1.5...3)

        enemies.append(ThunderEnemy(
            id: Date().timeIntervalSince1970,
            x: x,
            y: -40,
            speed: speed,
            type: type,
            isBoss: isBoss,
            size: isBoss ? 60 : 35,
            rotation: 0
        ))

        // Increase difficulty over time
        if score > 1000 {
            spawnRate = 1.0
        } else if score > 500 {
            spawnRate = 1.5
        }
    }

    private func updateGame() {
        guard gameStarted else { return }

        // Move bullets
        for i in 0..<bullets.count {
            bullets[i].y -= bullets[i].speed
        }
        bullets.removeAll { $0.y < -20 }

        // Move power bullets
        for i in 0..<powerBullets.count {
            powerBullets[i].y -= powerBullets[i].speed
        }
        powerBullets.removeAll { $0.y < -20 }

        // Move enemies
        for i in 0..<enemies.count {
            enemies[i].y += enemies[i].speed
            enemies[i].rotation += 2
            enemies[i].x += sin(enemies[i].y / 50) * 1
        }
        enemies.removeAll { $0.y > gameHeight + 50 }

        // Check bullet-enemy collisions
        var bulletsToRemove: [Double] = []
        var enemiesToRemove: [Double] = []

        for bullet in bullets {
            for enemy in enemies {
                let collisionWidth = enemy.isBoss ? enemy.size / 2 : enemy.size / 2
                if bullet.x >= enemy.x - collisionWidth &&
                   bullet.x <= enemy.x + collisionWidth &&
                   bullet.y >= enemy.y - collisionWidth &&
                   bullet.y <= enemy.y + collisionWidth {

                    bulletsToRemove.append(bullet.id)
                    enemiesToRemove.append(enemy.id)

                    let points = enemy.isBoss ? 100 : enemy.type.points
                    score += points
                    enemiesDestroyed += 1
                    powerLevel = min(100, powerLevel + (enemy.isBoss ? 30 : 5))
                }
            }
        }

        // Check power bullet collisions
        for bullet in powerBullets {
            for enemy in enemies {
                let collisionWidth = enemy.isBoss ? enemy.size / 2 : enemy.size / 2
                if bullet.x >= enemy.x - collisionWidth &&
                   bullet.x <= enemy.x + collisionWidth &&
                   bullet.y >= enemy.y - collisionWidth &&
                   bullet.y <= enemy.y + collisionWidth {

                    enemiesToRemove.append(enemy.id)

                    let points = enemy.isBoss ? 100 : enemy.type.points * 2
                    score += points
                    enemiesDestroyed += 1
                    powerLevel = min(100, powerLevel + (enemy.isBoss ? 30 : 10))
                }
            }
        }

        // Check enemy-player collision
        for enemy in enemies {
            let collisionWidth = enemy.isBoss ? enemy.size / 2 : enemy.size / 2
            if enemy.y + collisionWidth >= gameHeight - 50 &&
               enemy.x >= playerX - playerSize / 2 &&
               enemy.x <= playerX + playerSize / 2 {

                enemiesToRemove.append(enemy.id)
                isGameOver = true
                stopTimers()
            }
        }

        bullets.removeAll { bulletsToRemove.contains($0.id) }
        enemies.removeAll { enemiesToRemove.contains($0.id) }
    }

    func stopGame() {
        stopTimers()
    }
}

struct ThunderBullet: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let speed: CGFloat
    let isSuper: Bool
}

struct PowerBullet: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let speed: CGFloat
}

struct ThunderEnemy: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let speed: CGFloat
    let type: ThunderEnemyType
    let isBoss: Bool
    var size: CGFloat
    var rotation: Double
}

enum ThunderEnemyType: CaseIterable {
    case asteroid
    case ufo
    case spaceship
    case fighter

    var icon: String {
        switch self {
        case .asteroid: return "🪨"
        case .ufo: return "🛸"
        case .spaceship: return "🚀"
        case .fighter: return "✈️"
        }
    }

    var color: Color {
        switch self {
        case .asteroid: return .gray
        case .ufo: return .purple
        case .spaceship: return .red
        case .fighter: return .orange
        }
    }

    var points: Int {
        switch self {
        case .asteroid: return 10
        case .ufo: return 30
        case .spaceship: return 20
        case .fighter: return 25
        }
    }
}
