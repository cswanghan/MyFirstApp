//
//  StarTrekViewModel.swift
//  MyFirstApp
//
//  Star Trek Game ViewModel
//

import SwiftUI
import Combine

class StarTrekViewModel: ObservableObject {
    @Published var playerX: CGFloat = 150
    @Published var bullets: [StarTrekBullet] = []
    @Published var enemies: [StarTrekEnemy] = []
    @Published var stars: [StarTrekStar] = []
    @Published var score: Int = 0
    @Published var lives: Int = 3
    @Published var wave: Int = 1
    @Published var gameStarted: Bool = false
    @Published var isGameOver: Bool = false

    private var timer: Timer?
    private var enemyTimer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500
    private var lastShootTime: Date = Date()

    enum EnemyType: String {
        case fighter = "fighter"
        case cruiser = "cruiser"
        case battleship = "battleship"

        var icon: String {
            switch self {
            case .fighter: return "airplane"
            case .cruiser: return "shippingbox"
            case .battleship: return "shield.fill"
            }
        }

        var color: Color {
            switch self {
            case .fighter: return .red
            case .cruiser: return .orange
            case .battleship: return .purple
            }
        }

        var health: Int {
            switch self {
            case .fighter: return 1
            case .cruiser: return 3
            case .battleship: return 5
            }
        }

        var speed: CGFloat {
            switch self {
            case .fighter: return 3
            case .cruiser: return 1.5
            case .battleship: return 1
            }
        }

        var points: Int {
            switch self {
            case .fighter: return 10
            case .cruiser: return 30
            case .battleship: return 50
            }
        }
    }

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        playerX = width / 2
        generateStars()
    }

    func startNewGame() {
        score = 0
        lives = 3
        wave = 1
        gameStarted = false
        isGameOver = false
        bullets = []
        enemies = []
        playerX = gameWidth / 2

        stopTimers()
    }

    func startGame() {
        guard !gameStarted else { return }
        gameStarted = true
        startGameLoop()
        startEnemySpawner()
    }

    private func generateStars() {
        stars = (0..<50).map { _ in
            StarTrekStar(
                id: UUID(),
                x: CGFloat.random(in: 0...gameWidth),
                y: CGFloat.random(in: 0...gameHeight),
                size: CGFloat.random(in: 1...3),
                opacity: Double.random(in: 0.3...1.0),
                speed: CGFloat.random(in: 0.5...2.0)
            )
        }
    }

    func movePlayer(to x: CGFloat) {
        guard gameStarted else { return }
        playerX = max(30, min(gameWidth - 30, x))
    }

    func shoot() {
        guard gameStarted else { return }

        let now = Date()
        guard now.timeIntervalSince(lastShootTime) > 0.15 else { return }
        lastShootTime = now

        bullets.append(StarTrekBullet(
            id: UUID(),
            x: playerX,
            y: gameHeight - 90,
            isEnemy: false
        ))
    }

    private func startGameLoop() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            self.updateGame()
        }
    }

    private func startEnemySpawner() {
        enemyTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { _ in
            self.spawnEnemy()
        }
    }

    private func spawnEnemy() {
        guard gameStarted else { return }

        let types: [EnemyType]
        if wave >= 3 {
            types = [.fighter, .fighter, .cruiser]
        } else if wave >= 2 {
            types = [.fighter, .fighter]
        } else {
            types = [.fighter]
        }

        let type = types.randomElement()!
        let enemy = StarTrekEnemy(
            id: UUID(),
            x: CGFloat.random(in: 40...(gameWidth - 40)),
            y: -30,
            type: type,
            health: type.health,
            maxHealth: type.health
        )
        enemies.append(enemy)
    }

    private func updateGame() {
        guard gameStarted else { return }

        // Move bullets
        for i in bullets.indices {
            if bullets[i].isEnemy {
                bullets[i].y += 5
            } else {
                bullets[i].y -= 10
            }
        }
        bullets.removeAll { $0.y < -20 || $0.y > gameHeight + 20 }

        // Move enemies
        for i in enemies.indices {
            enemies[i].y += enemies[i].type.speed

            // Enemy shoots
            if Int.random(in: 0...60) == 0 {
                bullets.append(StarTrekBullet(
                    id: UUID(),
                    x: enemies[i].x,
                    y: enemies[i].y + 20,
                    isEnemy: true
                ))
            }
        }
        enemies.removeAll { $0.y > gameHeight + 50 }

        // Move stars (parallax effect)
        for i in stars.indices {
            stars[i].y += stars[i].speed
            if stars[i].y > gameHeight {
                stars[i].y = 0
                stars[i].x = CGFloat.random(in: 0...gameWidth)
            }
        }

        // Collision detection - bullets vs enemies
        var bulletsToRemove: [UUID] = []
        var enemiesToRemove: [UUID] = []

        for bullet in bullets where !bullet.isEnemy {
            for enemy in enemies {
                let dx = bullet.x - enemy.x
                let dy = bullet.y - enemy.y
                let distance = sqrt(dx * dx + dy * dy)

                if distance < 25 {
                    bulletsToRemove.append(bullet.id)
                    enemies[enemies.firstIndex(where: { $0.id == enemy.id })!].health -= 1

                    if enemies[enemies.firstIndex(where: { $0.id == enemy.id })!].health <= 0 {
                        enemiesToRemove.append(enemy.id)
                        score += enemy.type.points

                        // Wave progression
                        if score / 500 + 1 > wave {
                            wave = score / 500 + 1
                            // Increase difficulty
                            enemyTimer?.invalidate()
                            enemyTimer = Timer.scheduledTimer(withTimeInterval: max(0.5, 1.5 - Double(wave) * 0.2), repeats: true) { _ in
                                self.spawnEnemy()
                            }
                        }
                    }
                    break
                }
            }
        }

        bullets.removeAll { bulletsToRemove.contains($0.id) }
        enemies.removeAll { enemiesToRemove.contains($0.id) }

        // Collision detection - enemy bullets vs player
        for bullet in bullets where bullet.isEnemy {
            let dx = bullet.x - playerX
            let dy = bullet.y - (gameHeight - 70)
            let distance = sqrt(dx * dx + dy * dy)

            if distance < 25 {
                bulletsToRemove.append(bullet.id)
                lives -= 1

                if lives <= 0 {
                    isGameOver = true
                    gameStarted = false
                    stopTimers()
                }
            }
        }

        bullets.removeAll { bulletsToRemove.contains($0.id) }

        // Collision detection - enemies vs player
        for enemy in enemies {
            let dx = enemy.x - playerX
            let dy = enemy.y - (gameHeight - 70)
            let distance = sqrt(dx * dx + dy * dy)

            if distance < 30 {
                enemiesToRemove.append(enemy.id)
                lives -= 2

                if lives <= 0 {
                    isGameOver = true
                    gameStarted = false
                    stopTimers()
                }
            }
        }

        enemies.removeAll { enemiesToRemove.contains($0.id) }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        enemyTimer?.invalidate()
        enemyTimer = nil
    }
}

// MARK: - Models

struct StarTrekBullet: Identifiable {
    let id: UUID
    var x: CGFloat
    var y: CGFloat
    var isEnemy: Bool
}

struct StarTrekEnemy: Identifiable {
    let id: UUID
    var x: CGFloat
    var y: CGFloat
    let type: StarTrekViewModel.EnemyType
    var health: Int
    let maxHealth: Int
}

struct StarTrekStar: Identifiable {
    let id: UUID
    var x: CGFloat
    var y: CGFloat
    let size: CGFloat
    let opacity: Double
    let speed: CGFloat
}
