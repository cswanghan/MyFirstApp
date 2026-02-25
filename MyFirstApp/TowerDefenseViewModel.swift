//
//  TowerDefenseViewModel.swift
//  MyFirstApp
//
//  Tower Defense Game ViewModel
//

import SwiftUI
import Combine

// MARK: - Enemy
struct TdEnemy: Identifiable {
    let id = UUID()
    var position: CGPoint
    var health: Int
    var maxHealth: Int
    var speed: CGFloat
    var pathIndex: Int
    var isAlive: Bool = true

    var healthPercentage: Double {
        Double(health) / Double(maxHealth)
    }
}

// MARK: - Tower
struct Tower: Identifiable {
    let id = UUID()
    var position: CGPoint
    var type: TowerType
    var level: Int
    var range: CGFloat
    var damage: Int
    var fireRate: TimeInterval
    var lastFireTime: Date
    var targetEnemyId: UUID?
    var cost: Int

    var color: Color {
        switch type {
        case .arrow: return Color(red: 0.8, green: 0.6, blue: 0.2)
        case .cannon: return Color(red: 0.4, green: 0.4, blue: 0.4)
        case .ice: return Color(red: 0.4, green: 0.8, blue: 1.0)
        case .fire: return Color(red: 1.0, green: 0.3, blue: 0.1)
        }
    }
}

// MARK: - Tower Type
enum TowerType: String, CaseIterable {
    case arrow = "箭塔"
    case cannon = "炮塔"
    case ice = "冰塔"
    case fire = "火塔"

    var cost: Int {
        switch self {
        case .arrow: return 50
        case .cannon: return 100
        case .ice: return 150
        case .fire: return 200
        }
    }

    var range: CGFloat {
        switch self {
        case .arrow: return 120
        case .cannon: return 100
        case .ice: return 90
        case .fire: return 110
        }
    }

    var damage: Int {
        switch self {
        case .arrow: return 10
        case .cannon: return 30
        case .ice: return 5
        case .fire: return 20
        }
    }

    var color: Color {
        switch self {
        case .arrow: return .blue
        case .cannon: return .orange
        case .ice: return .cyan
        case .fire: return .red
        }
    }

    var fireRate: TimeInterval {
        switch self {
        case .arrow: return 0.5
        case .cannon: return 1.5
        case .ice: return 0.8
        case .fire: return 1.0
        }
    }

    var icon: String {
        switch self {
        case .arrow: return "arrowtriangle.up.fill"
        case .cannon: return "circle.fill"
        case .ice: return "snowflake"
        case .fire: return "flame.fill"
        }
    }
}

// MARK: - Projectile
struct Projectile: Identifiable {
    let id = UUID()
    var position: CGPoint
    var targetPosition: CGPoint
    var speed: CGFloat
    var damage: Int
    var type: TowerType
    var targetEnemyId: UUID?
}

// MARK: - Game State
enum TowerDefenseGameState {
    case ready
    case playing
    case paused
    case gameOver
    case win
}

// MARK: - Tower Defense ViewModel
class TowerDefenseViewModel: ObservableObject {
    // Game settings
    let gridSize: CGFloat = 40
    let mapWidth = 10
    let mapHeight = 15

    @Published var gold: Int = 200
    @Published var lives: Int = 20
    @Published var wave: Int = 1
    @Published var score: Int = 0
    @Published var gameState: TowerDefenseGameState = .ready
    @Published var enemies: [TdEnemy] = []
    @Published var towers: [Tower] = []
    @Published var projectiles: [Projectile] = []
    @Published var selectedTowerType: TowerType = .arrow
    @Published var showTowerSelection: Bool = false

    private var timer: Timer?
    private var spawnTimer: Timer?
    private var enemiesToSpawn: Int = 0
    private var spawnInterval: TimeInterval = 1.5

    var path: [CGPoint] = []

    init() {
        createPath()
    }

    func createPath() {
        // Create a simple winding path
        path = []
        let startX: CGFloat = 1
        let endX: CGFloat = 8

        // Start from left
        for x in stride(from: 0, to: startX + 1, by: 1) {
            path.append(CGPoint(x: x * gridSize + gridSize / 2, y: gridSize / 2))
        }

        // First horizontal
        for x in stride(from: startX, to: endX, by: 1) {
            path.append(CGPoint(x: x * gridSize + gridSize / 2, y: gridSize / 2))
        }

        // Down
        for y in stride(from: 1, to: 4, by: 1) {
            path.append(CGPoint(x: endX * gridSize + gridSize / 2, y: CGFloat(y) * gridSize + gridSize / 2))
        }

        // Back left
        for x in stride(from: endX, to: 2, by: -1) {
            path.append(CGPoint(x: x * gridSize + gridSize / 2, y: 4 * gridSize + gridSize / 2))
        }

        // Down again
        for y in stride(from: 4, to: 8, by: 1) {
            path.append(CGPoint(x: 2 * gridSize + gridSize / 2, y: CGFloat(y) * gridSize + gridSize / 2))
        }

        // Right again
        for x in stride(from: 2, to: endX, by: 1) {
            path.append(CGPoint(x: x * gridSize + gridSize / 2, y: 8 * gridSize + gridSize / 2))
        }

        // Final down to exit
        for y in stride(from: 8, to: mapHeight, by: 1) {
            path.append(CGPoint(x: endX * gridSize + gridSize / 2, y: CGFloat(y) * gridSize + gridSize / 2))
        }
    }

    func startGame() {
        resetGame()
    }

    func resetGame() {
        gold = 200
        lives = 20
        wave = 1
        score = 0
        enemies = []
        towers = []
        projectiles = []
        gameState = .playing
        enemiesToSpawn = 10
        spawnInterval = 1.5

        startTimers()
    }

    func startTimers() {
        stopTimers()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.update()
        }

        spawnTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { [weak self] _ in
            self?.spawnEnemy()
        }
    }

    func stopTimers() {
        timer?.invalidate()
        timer = nil
        spawnTimer?.invalidate()
        spawnTimer = nil
    }

    func pauseGame() {
        if gameState == .playing {
            gameState = .paused
            stopTimers()
        }
    }

    func resumeGame() {
        if gameState == .paused {
            gameState = .playing
            startTimers()
        }
    }

    func update() {
        guard gameState == .playing else { return }

        // Move enemies
        moveEnemies()

        // Towers attack
        towersAttack()

        // Move projectiles
        moveProjectiles()

        // Check for next wave
        if enemies.isEmpty && enemiesToSpawn == 0 {
            nextWave()
        }
    }

    func spawnEnemy() {
        guard gameState == .playing, enemiesToSpawn > 0 else { return }

        let enemyHealth = 20 + wave * 10
        let enemy = TdEnemy(
            position: path.first ?? CGPoint.zero,
            health: enemyHealth,
            maxHealth: enemyHealth,
            speed: 2.0 + CGFloat(wave) * 0.2,
            pathIndex: 0
        )

        enemies.append(enemy)
        enemiesToSpawn -= 1
    }

    func moveEnemies() {
        for i in 0..<enemies.count {
            guard enemies[i].isAlive else { continue }

            let enemy = enemies[i]
            let targetPathIndex = enemy.pathIndex + 1

            if targetPathIndex < path.count {
                let target = path[targetPathIndex]
                let dx = target.x - enemy.position.x
                let dy = target.y - enemy.position.y
                let distance = sqrt(dx * dx + dy * dy)

                if distance < enemy.speed {
                    enemies[i].position = target
                    enemies[i].pathIndex = targetPathIndex
                } else {
                    enemies[i].position.x += (dx / distance) * enemy.speed
                    enemies[i].position.y += (dy / distance) * enemy.speed
                }
            } else {
                // Enemy reached the end
                enemies[i].isAlive = false
                lives -= 1
                if lives <= 0 {
                    gameState = .gameOver
                    stopTimers()
                }
            }
        }

        // Remove dead enemies
        enemies.removeAll { !$0.isAlive }
    }

    func towersAttack() {
        let now = Date()

        for i in 0..<towers.count {
            var tower = towers[i]

            // Find target
            if tower.targetEnemyId == nil || !enemies.contains(where: { $0.id == tower.targetEnemyId && $0.isAlive }) {
                // Find new target
                var closestEnemy: TdEnemy?
                var closestDistance: CGFloat = tower.range

                for enemy in enemies where enemy.isAlive {
                    let dx = enemy.position.x - tower.position.x
                    let dy = enemy.position.y - tower.position.y
                    let distance = sqrt(dx * dx + dy * dy)

                    if distance < closestDistance {
                        closestDistance = distance
                        closestEnemy = enemy
                    }
                }

                tower.targetEnemyId = closestEnemy?.id
                towers[i] = tower
            }

            // Fire at target
            if let targetId = tower.targetEnemyId,
               let enemyIndex = enemies.firstIndex(where: { $0.id == targetId && $0.isAlive }),
               now.timeIntervalSince(tower.lastFireTime) >= tower.fireRate {

                let target = enemies[enemyIndex]
                let projectile = Projectile(
                    position: tower.position,
                    targetPosition: target.position,
                    speed: 10,
                    damage: tower.damage,
                    type: tower.type,
                    targetEnemyId: targetId
                )
                projectiles.append(projectile)

                towers[i].lastFireTime = now
            }
        }
    }

    func moveProjectiles() {
        for i in 0..<projectiles.count {
            var projectile = projectiles[i]

            let dx = projectile.targetPosition.x - projectile.position.x
            let dy = projectile.targetPosition.y - projectile.position.y
            let distance = sqrt(dx * dx + dy * dy)

            if distance < projectile.speed {
                // Hit target
                if let enemyId = projectile.targetEnemyId,
                   let enemyIndex = enemies.firstIndex(where: { $0.id == enemyId }) {
                    enemies[enemyIndex].health -= projectile.damage

                    // Ice tower slows
                    if projectile.type == .ice {
                        enemies[enemyIndex].speed *= 0.5
                    }

                    // Fire tower burns (simplified)
                    if projectile.type == .fire {
                        enemies[enemyIndex].health -= projectile.damage
                    }

                    if enemies[enemyIndex].health <= 0 {
                        enemies[enemyIndex].isAlive = false
                        gold += 10
                        score += 10 * wave
                    }
                }
                projectiles.remove(at: i)
            } else {
                projectile.position.x += (dx / distance) * projectile.speed
                projectile.position.y += (dy / distance) * projectile.speed
                projectiles[i] = projectile
            }
        }

        // Clean up
        projectiles.removeAll { p in
            !enemies.contains(where: { $0.id == p.targetEnemyId && $0.isAlive })
        }
        enemies.removeAll { !$0.isAlive }
    }

    func nextWave() {
        wave += 1
        enemiesToSpawn = 10 + wave * 5
        spawnInterval = max(0.5, 1.5 - Double(wave) * 0.1)

        // Update spawn timer
        spawnTimer?.invalidate()
        spawnTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { [weak self] _ in
            self?.spawnEnemy()
        }

        if wave > 10 {
            gameState = .win
            stopTimers()
        }
    }

    func placeTower(at position: CGPoint) {
        guard gameState == .playing else { return }
        guard gold >= selectedTowerType.cost else { return }

        // Check if position is valid (not on path, not overlapping)
        let gridX = Int(position.x / gridSize)
        let gridY = Int(position.y / gridSize)

        // Check if on path
        for point in path {
            let pathGridX = Int(point.x / gridSize)
            let pathGridY = Int(point.y / gridSize)
            if pathGridX == gridX && pathGridY == gridY {
                return
            }
        }

        // Check if tower already exists
        for tower in towers {
            let towerGridX = Int(tower.position.x / gridSize)
            let towerGridY = Int(tower.position.y / gridSize)
            if towerGridX == gridX && towerGridY == gridY {
                return
            }
        }

        // Place tower
        let tower = Tower(
            position: CGPoint(
                x: CGFloat(gridX) * gridSize + gridSize / 2,
                y: CGFloat(gridY) * gridSize + gridSize / 2
            ),
            type: selectedTowerType,
            level: 1,
            range: selectedTowerType.range,
            damage: selectedTowerType.damage,
            fireRate: selectedTowerType.fireRate,
            lastFireTime: Date(),
            cost: selectedTowerType.cost
        )

        towers.append(tower)
        gold -= selectedTowerType.cost
    }

    func selectTowerType(_ type: TowerType) {
        selectedTowerType = type
    }
}
