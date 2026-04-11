//
//  AirplaneBattleViewModel.swift
//  MyFirstApp
//
//  Airplane Battle Game ViewModel - 飞机大战
//

import SwiftUI
import Combine

class AirplaneBattleViewModel: ObservableObject {
    @Published var playerX: CGFloat = 0
    @Published var bullets: [AirplaneBullet] = []
    @Published var enemies: [AirplaneEnemy] = []
    @Published var clouds: [Cloud] = []
    @Published var score: Int = 0
    @Published var lives: Int = 3
    @Published var ammo: Int = 20
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false
    @Published var enemiesDestroyed: Int = 0

    private var timer: Timer?
    private var enemyTimer: Timer?
    private var cloudTimer: Timer?
    private var ammoTimer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500
    private let playerSize: CGFloat = 40

    struct Cloud: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var size: CGFloat
        var opacity: Double
        var speed: CGFloat
    }

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        playerX = width / 2
        initializeClouds()
    }

    func initializeClouds() {
        clouds = (0..<10).map { _ in
            Cloud(
                x: CGFloat.random(in: 0...gameWidth),
                y: CGFloat.random(in: 0...gameHeight),
                size: CGFloat.random(in: 30...60),
                opacity: Double.random(in: 0.3...0.7),
                speed: CGFloat.random(in: 0.5...1.5)
            )
        }
    }

    func startNewGame() {
        score = 0
        lives = 3
        ammo = 20
        isGameOver = false
        gameStarted = false
        enemiesDestroyed = 0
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
        guard gameStarted && ammo > 0 else { return }

        bullets.append(AirplaneBullet(
            id: Date().timeIntervalSince1970,
            x: playerX,
            y: gameHeight - 80,
            speed: 12,
            isMissile: false
        ))
        ammo -= 1
    }

    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            self.updateGame()
        }

        enemyTimer = Timer.scheduledTimer(withTimeInterval: 1.8, repeats: true) { _ in
            self.spawnEnemy()
        }

        cloudTimer = Timer.scheduledTimer(withTimeInterval: 1.0/30.0, repeats: true) { _ in
            self.updateClouds()
        }

        ammoTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
            self.ammo = min(30, self.ammo + 2)
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        enemyTimer?.invalidate()
        enemyTimer = nil
        cloudTimer?.invalidate()
        cloudTimer = nil
        ammoTimer?.invalidate()
        ammoTimer = nil
    }

    private func updateClouds() {
        for i in 0..<clouds.count {
            clouds[i].y += clouds[i].speed
            if clouds[i].y > gameHeight + 50 {
                clouds[i].y = -50
                clouds[i].x = CGFloat.random(in: 0...gameWidth)
            }
        }
    }

    private func spawnEnemy() {
        guard gameStarted else { return }

        let isBoss = score > 1000 && Int.random(in: 0...10) == 0
        let type = AirplaneEnemyType.allCases.randomElement()!

        let x = CGFloat.random(in: 30...(gameWidth - 30))
        let speed = isBoss ? 1.5 : CGFloat.random(in: 2...4)

        enemies.append(AirplaneEnemy(
            id: Date().timeIntervalSince1970,
            x: x,
            y: -40,
            speed: speed,
            type: type,
            isBoss: isBoss,
            size: isBoss ? 55 : 35
        ))
    }

    private func updateGame() {
        guard gameStarted else { return }

        // Move bullets
        for i in 0..<bullets.count {
            bullets[i].y -= bullets[i].speed
        }
        bullets.removeAll { $0.y < -20 }

        // Move enemies
        for i in 0..<enemies.count {
            enemies[i].y += enemies[i].speed
        }
        enemies.removeAll { $0.y > gameHeight + 50 }

        // Check bullet-enemy collisions
        var bulletsToRemove: [Double] = []
        var enemiesToRemove: [Double] = []

        for bullet in bullets {
            for enemy in enemies {
                let collisionWidth = enemy.size / 2
                if bullet.x >= enemy.x - collisionWidth &&
                   bullet.x <= enemy.x + collisionWidth &&
                   bullet.y >= enemy.y - collisionWidth &&
                   bullet.y <= enemy.y + collisionWidth {

                    bulletsToRemove.append(bullet.id)
                    enemiesToRemove.append(enemy.id)

                    let points = enemy.isBoss ? 200 : enemy.type.points
                    score += points
                    enemiesDestroyed += 1
                }
            }
        }

        // Check enemy-player collision
        for enemy in enemies {
            let collisionWidth = enemy.size / 2
            if enemy.y + collisionWidth >= gameHeight - 50 &&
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

struct AirplaneBullet: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let speed: CGFloat
    let isMissile: Bool
}

struct AirplaneEnemy: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let speed: CGFloat
    let type: AirplaneEnemyType
    let isBoss: Bool
    var size: CGFloat
}

enum AirplaneEnemyType: CaseIterable {
    case fighter
    case bomber
    case jet

    var icon: String {
        switch self {
        case .fighter: return "✈️"
        case .bomber: return "🛩️"
        case .jet: return "🛸"
        }
    }

    var color: Color {
        switch self {
        case .fighter: return .orange
        case .bomber: return .gray
        case .jet: return .purple
        }
    }

    var points: Int {
        switch self {
        case .fighter: return 15
        case .bomber: return 25
        case .jet: return 20
        }
    }
}
