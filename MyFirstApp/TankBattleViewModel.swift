//
//  TankBattleViewModel.swift
//  MyFirstApp
//
//  Tank Battle Game ViewModel - 坦克大战
//

import SwiftUI
import Combine

class TankBattleViewModel: ObservableObject {
    @Published var playerX: CGFloat = 0
    @Published var playerY: CGFloat = 0
    @Published var facingAngle: Double = 0
    @Published var bullets: [TankBullet] = []
    @Published var enemies: [TankEnemy] = []
    @Published var obstacles: [Obstacle] = []
    @Published var score: Int = 0
    @Published var playerHealth: Int = 100
    @Published var wave: Int = 1
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false

    private var timer: Timer?
    private var enemyTimer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 400
    private let playerSize: CGFloat = 35

    struct Obstacle: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var width: CGFloat
        var height: CGFloat
        let type: ObstacleType

        enum ObstacleType {
            case brick
            case steel
        }
    }

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        playerX = width / 2
        playerY = height - 60
        generateObstacles()
    }

    func generateObstacles() {
        obstacles = [
            // Border walls
            Obstacle(x: 10, y: gameHeight / 2, width: 20, height: gameHeight, type: .brick),
            Obstacle(x: gameWidth - 10, y: gameHeight / 2, width: 20, height: gameHeight, type: .brick),
            Obstacle(x: gameWidth / 2, y: 10, width: gameWidth, height: 20, type: .brick),

            // Random obstacles
            Obstacle(x: gameWidth * 0.3, y: gameHeight * 0.3, width: 40, height: 40, type: .brick),
            Obstacle(x: gameWidth * 0.7, y: gameHeight * 0.3, width: 40, height: 40, type: .steel),
            Obstacle(x: gameWidth * 0.5, y: gameHeight * 0.6, width: 60, height: 40, type: .brick),
            Obstacle(x: gameWidth * 0.25, y: gameHeight * 0.7, width: 40, height: 40, type: .brick),
            Obstacle(x: gameWidth * 0.75, y: gameHeight * 0.7, width: 40, height: 40, type: .steel),
        ]
    }

    func startNewGame() {
        score = 0
        playerHealth = 100
        wave = 1
        isGameOver = false
        gameStarted = false
        bullets.removeAll()
        enemies.removeAll()
        playerX = gameWidth / 2
        playerY = gameHeight - 60
        facingAngle = 0
        stopTimers()
    }

    func startGame() {
        guard !gameStarted else { return }
        gameStarted = true
        startWave()
        startTimers()
    }

    func movePlayer(to location: CGPoint) {
        let dx = location.x - playerX
        let dy = location.y - playerY
        let distance = sqrt(dx * dx + dy * dy)

        // Update facing angle
        if dy != 0 || dx != 0 {
            facingAngle = atan2(dx, -dy) * 180 / .pi
        }

        // Move player
        let speed: CGFloat = 4
        let moveX = (dx / distance) * speed
        let moveY = (dy / distance) * speed

        let newX = playerX + moveX
        let newY = playerY + moveY

        // Check boundary collision
        if newX > playerSize && newX < gameWidth - playerSize {
            // Check obstacle collision
            var canMove = true
            for obstacle in obstacles {
                if newX > obstacle.x - obstacle.width / 2 - playerSize / 2 &&
                   newX < obstacle.x + obstacle.width / 2 + playerSize / 2 &&
                   newY > obstacle.y - obstacle.height / 2 - playerSize / 2 &&
                   newY < obstacle.y + obstacle.height / 2 + playerSize / 2 {
                    canMove = false
                    break
                }
            }

            if canMove {
                playerX = newX
            }
        }

        if newY > playerSize && newY < gameHeight - playerSize {
            var canMove = true
            for obstacle in obstacles {
                if newX > obstacle.x - obstacle.width / 2 - playerSize / 2 &&
                   newX < obstacle.x + obstacle.width / 2 + playerSize / 2 &&
                   newY > obstacle.y - obstacle.height / 2 - playerSize / 2 &&
                   newY < obstacle.y + obstacle.height / 2 + playerSize / 2 {
                    canMove = false
                    break
                }
            }

            if canMove {
                playerY = newY
            }
        }
    }

    func shoot() {
        guard gameStarted else { return }

        let angle = facingAngle * .pi / 180
        let speed: CGFloat = 8

        bullets.append(TankBullet(
            id: Date().timeIntervalSince1970,
            x: playerX,
            y: playerY,
            vx: sin(angle) * speed,
            vy: -cos(angle) * speed
        ))
    }

    private func startWave() {
        let enemyCount = wave * 2 + 2
        var spawnDelay: TimeInterval = 1.0

        for i in 0..<enemyCount {
            DispatchQueue.main.asyncAfter(deadline: .now() + spawnDelay) { [weak self] in
                guard let self = self, self.gameStarted else { return }

                let type = TankEnemyType.allCases.randomElement()!
                let x = CGFloat.random(in: 50...(self.gameWidth - 50))
                let speed = CGFloat.random(in: 1...2)

                let enemy = TankEnemy(
                    id: Date().timeIntervalSince1970 + Double(i),
                    x: x,
                    y: 50,
                    speed: speed,
                    type: type,
                    health: type.health,
                    size: 30
                )

                self.enemies.append(enemy)
            }

            spawnDelay += Double.random(in: 1.0...2.0)
        }
    }

    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            self.updateGame()
        }

        enemyTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            if self.enemies.isEmpty && self.gameStarted {
                self.wave += 1
                self.startWave()
            }
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        enemyTimer?.invalidate()
        enemyTimer = nil
    }

    private func updateGame() {
        guard gameStarted else { return }

        // Move bullets
        for i in 0..<bullets.count {
            bullets[i].x += bullets[i].vx
            bullets[i].y += bullets[i].vy
        }

        // Remove bullets off screen
        bullets.removeAll { $0.x < 0 || $0.x > gameWidth || $0.y < 0 || $0.y > gameHeight }

        // Move enemies toward player
        for i in 0..<enemies.count {
            let dx = playerX - enemies[i].x
            let dy = playerY - enemies[i].y
            let distance = sqrt(dx * dx + dy * dy)

            if distance > 0 {
                enemies[i].x += (dx / distance) * enemies[i].speed
                enemies[i].y += (dy / distance) * enemies[i].speed
            }
        }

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
                    score += enemy.type.points
                }
            }
        }

        // Check enemy-player collision
        for enemy in enemies {
            let collisionWidth = enemy.size / 2 + playerSize / 2
            let dx = enemy.x - playerX
            let dy = enemy.y - playerY
            let distance = sqrt(dx * dx + dy * dy)

            if distance < collisionWidth {
                enemiesToRemove.append(enemy.id)
                playerHealth -= 20

                if playerHealth <= 0 {
                    isGameOver = true
                    stopTimers()
                }
            }
        }

        bullets.removeAll { bulletsToRemove.contains($0.id) }
        enemies.removeAll { enemiesToRemove.contains($0.id) }

        // Check wave completion
        if enemies.isEmpty && gameStarted {
            wave += 1
            startWave()
        }
    }

    func stopGame() {
        stopTimers()
    }
}

struct TankBullet: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let vx: CGFloat
    let vy: CGFloat
}

struct TankEnemy: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let speed: CGFloat
    let type: TankEnemyType
    var health: Int
    var size: CGFloat
}

enum TankEnemyType: CaseIterable {
    case light
    case medium
    case heavy

    var icon: String {
        switch self {
        case .light: return "🚜"
        case .medium: return "🚙"
        case .heavy: return "🏎️"
        }
    }

    var color: Color {
        switch self {
        case .light: return .blue
        case .medium: return .orange
        case .heavy: return .red
        }
    }

    var health: Int {
        switch self {
        case .light: return 50
        case .medium: return 100
        case .heavy: return 200
        }
    }

    var points: Int {
        switch self {
        case .light: return 10
        case .medium: return 25
        case .heavy: return 50
        }
    }
}
