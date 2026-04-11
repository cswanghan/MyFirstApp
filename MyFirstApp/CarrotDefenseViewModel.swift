//
//  CarrotDefenseViewModel.swift
//  MyFirstApp
//
//  Carrot Defense Game ViewModel - 保卫萝卜
//

import SwiftUI
import Combine

class CarrotDefenseViewModel: ObservableObject {
    @Published var towers: [Tower] = []
    @Published var enemies: [CarrotEnemy] = []
    @Published var projectiles: [Projectile] = []
    @Published var wave: Int = 1
    @Published var maxWaves: Int = 10
    @Published var gold: Int = 100
    @Published var carrotHealth: Int = 100
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false
    @Published var selectedTowerType: TowerType = .arrow

    @Published var pathPoints: [CGPoint] = []
    @Published var carrotPosition: CGPoint?

    private var timer: Timer?
    private var enemyTimer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 400
    private var enemiesToSpawn: Int = 0
    private var spawnCount: Int = 0

    enum TowerType: CaseIterable {
        case arrow
        case cannon
        case ice
        case lightning

        var icon: String {
            switch self {
            case .arrow: return "🏹"
            case .cannon: return "💣"
            case .ice: return "❄️"
            case .lightning: return "⚡"
            }
        }

        var cost: Int {
            switch self {
            case .arrow: return 50
            case .cannon: return 100
            case .ice: return 80
            case .lightning: return 150
            }
        }

        var size: CGFloat {
            switch self {
            case .arrow: return 24
            case .cannon: return 28
            case .ice: return 24
            case .lightning: return 26
            }
        }

        var color: Color {
            switch self {
            case .arrow: return .brown
            case .cannon: return .black
            case .ice: return .cyan
            case .lightning: return .yellow
            }
        }

        var range: CGFloat {
            switch self {
            case .arrow: return 100
            case .cannon: return 120
            case .ice: return 80
            case .lightning: return 100
            }
        }

        var damage: Int {
            switch self {
            case .arrow: return 15
            case .cannon: return 40
            case .ice: return 10
            case .lightning: return 30
            }
        }

        var fireRate: TimeInterval {
            switch self {
            case .arrow: return 0.8
            case .cannon: return 1.5
            case .ice: return 1.0
            case .lightning: return 1.2
            }
        }
    }

    struct Tower: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        let type: TowerType
        var level: Int = 1
        var lastFireTime: Date = Date()

        var range: CGFloat { type.range * CGFloat(level) }
        var damage: Int { type.damage * level }
    }

    struct CarrotEnemy: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var pathIndex: Int = 0
        let type: EnemyType
        var health: Int
        let maxHealth: Int
        let speed: CGFloat
        var isBoss: Bool
        var size: CGFloat
    }

    struct Projectile: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        let targetId: UUID
        let type: TowerType
        let damage: Int
        var speed: CGFloat
        var size: CGFloat
    }

    enum EnemyType {
        case bug
        case worm
        case snail
        case boss

        var emoji: String {
            switch self {
            case .bug: return "🐛"
            case .worm: return "🪱"
            case .snail: return "🐌"
            case .boss: return "👹"
            }
        }

        var health: Int {
            switch self {
            case .bug: return 30
            case .worm: return 50
            case .snail: return 80
            case .boss: return 300
            }
        }

        var speed: CGFloat {
            switch self {
            case .bug: return 1.5
            case .worm: return 1.2
            case .snail: return 0.8
            case .boss: return 0.5
            }
        }

        var reward: Int {
            switch self {
            case .bug: return 10
            case .worm: return 15
            case .snail: return 20
            case .boss: return 100
            }
        }

        var size: CGFloat {
            switch self {
            case .bug: return 20
            case .worm: return 25
            case .snail: return 30
            case .boss: return 45
            }
        }
    }

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        generatePath()
    }

    func generatePath() {
        // Simple path from left to right
        pathPoints = [
            CGPoint(x: 0, y: gameHeight / 2),
            CGPoint(x: gameWidth * 0.2, y: gameHeight / 2),
            CGPoint(x: gameWidth * 0.2, y: gameHeight * 0.7),
            CGPoint(x: gameWidth * 0.5, y: gameHeight * 0.7),
            CGPoint(x: gameWidth * 0.5, y: gameHeight * 0.3),
            CGPoint(x: gameWidth * 0.8, y: gameHeight * 0.3),
            CGPoint(x: gameWidth * 0.8, y: gameHeight / 2),
            CGPoint(x: gameWidth, y: gameHeight / 2)
        ]

        // Carrot at the end of the path
        if let lastPoint = pathPoints.last {
            carrotPosition = lastPoint
        }
    }

    func startNewGame() {
        towers.removeAll()
        enemies.removeAll()
        projectiles.removeAll()
        wave = 1
        gold = 100
        carrotHealth = 100
        isGameOver = false
        gameStarted = false
        enemiesToSpawn = 0
        spawnCount = 0
        stopTimers()
    }

    func startGame() {
        guard !gameStarted else { return }
        gameStarted = true
        startWave()
        startTimers()
    }

    func selectTowerType(_ type: TowerType) {
        selectedTowerType = type
    }

    func placeTower(at location: CGPoint) {
        guard gameStarted && gold >= selectedTowerType.cost else { return }

        // Check if placement is valid (not on path)
        var canPlace = true
        for point in pathPoints {
            let distance = sqrt(pow(location.x - point.x, 2) + pow(location.y - point.y, 2))
            if distance < 40 {
                canPlace = false
                break
            }
        }

        // Check if tower already exists
        for tower in towers {
            let distance = sqrt(pow(location.x - tower.x, 2) + pow(location.y - tower.y, 2))
            if distance < 30 {
                canPlace = false
                break
            }
        }

        if canPlace {
            let tower = Tower(x: location.x, y: location.y, type: selectedTowerType)
            towers.append(tower)
            gold -= selectedTowerType.cost
        }
    }

    private func startWave() {
        enemiesToSpawn = 5 + wave * 2
        spawnCount = 0

        enemyTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { _ in
            self.spawnEnemy()
        }
    }

    private func spawnEnemy() {
        guard spawnCount < enemiesToSpawn else {
            enemyTimer?.invalidate()
            return
        }

        let isBoss = wave % 5 == 0 && spawnCount == 0
        let type: EnemyType = isBoss ? .boss : (wave < 3 ? .bug : (wave < 6 ? .worm : .snail))

        let enemy = CarrotEnemy(
            x: pathPoints[0].x,
            y: pathPoints[0].y,
            pathIndex: 0,
            type: type,
            health: type.health,
            maxHealth: type.health,
            speed: type.speed,
            isBoss: isBoss,
            size: type.size
        )

        enemies.append(enemy)
        spawnCount += 1
    }

    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/30.0, repeats: true) { _ in
            self.updateGame()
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

        // Move enemies
        for i in 0..<enemies.count {
            let enemy = enemies[i]
            if enemy.pathIndex < pathPoints.count - 1 {
                let target = pathPoints[enemy.pathIndex + 1]
                let dx = target.x - enemy.x
                let dy = target.y - enemy.y
                let distance = sqrt(dx * dx + dy * dy)

                if distance < enemy.speed {
                    enemies[i].pathIndex += 1
                } else {
                    enemies[i].x += (dx / distance) * enemy.speed
                    enemies[i].y += (dy / distance) * enemy.speed
                }
            } else {
                // Reached the carrot
                carrotHealth -= enemy.isBoss ? 30 : 10
                enemies.remove(at: i)

                if carrotHealth <= 0 {
                    isGameOver = true
                    stopTimers()
                }
                break
            }
        }

        // Towers fire
        let now = Date()
        for i in 0..<towers.count {
            var tower = towers[i]

            if now.timeIntervalSince(tower.lastFireTime) >= tower.type.fireRate {
                // Find closest enemy in range
                var closestEnemy: CarrotEnemy?
                var closestDistance: CGFloat = tower.range

                for enemy in enemies {
                    let distance = sqrt(pow(enemy.x - tower.x, 2) + pow(enemy.y - tower.y, 2))
                    if distance < closestDistance {
                        closestDistance = distance
                        closestEnemy = enemy
                    }
                }

                if let target = closestEnemy {
                    projectiles.append(Projectile(
                        x: tower.x,
                        y: tower.y,
                        targetId: target.id,
                        type: tower.type,
                        damage: tower.damage,
                        speed: 8,
                        size: tower.type == .cannon ? 12 : 8
                    ))
                    tower.lastFireTime = now
                    towers[i] = tower
                }
            }
        }

        // Move projectiles
        for i in 0..<projectiles.count {
            var projectile = projectiles[i]

            if let targetIndex = enemies.firstIndex(where: { $0.id == projectile.targetId }) {
                let target = enemies[targetIndex]
                let dx = target.x - projectile.x
                let dy = target.y - projectile.y
                let distance = sqrt(dx * dx + dy * dy)

                if distance < projectile.speed {
                    // Hit
                    enemies[targetIndex].health -= projectile.damage
                    projectiles.remove(at: i)

                    if enemies[targetIndex].health <= 0 {
                        gold += enemies[targetIndex].type.reward
                        enemies.remove(at: targetIndex)
                    }
                } else {
                    projectiles[i].x += (dx / distance) * projectile.speed
                    projectiles[i].y += (dy / distance) * projectile.speed
                }
            } else {
                projectiles.remove(at: i)
            }
        }

        // Check wave completion
        if enemies.isAllDestroyed && spawnCount >= enemiesToSpawn && wave < maxWaves {
            wave += 1
            gold += 50 // Wave bonus
            startWave()
        } else if enemies.isEmpty && spawnCount >= enemiesToSpawn && wave >= maxWaves {
            isGameOver = true
            stopTimers()
        }
    }

    func stopGame() {
        stopTimers()
    }
}

extension Array where Element == CarrotDefenseViewModel.CarrotEnemy {
    var isAllDestroyed: Bool {
        return self.isEmpty
    }
}
