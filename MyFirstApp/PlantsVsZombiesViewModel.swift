//
//  PlantsVsZombiesViewModel.swift
//  MyFirstApp
//
//  Plants vs Zombies Game ViewModel - 植物大战僵尸
//

import SwiftUI
import Combine

class PlantsVsZombiesViewModel: ObservableObject {
    @Published var plants: [Plant] = []
    @Published var zombies: [PvZEnemy] = []
    @Published var projectiles: [PvZProjectile] = []
    @Published var wave: Int = 1
    @Published var maxWaves: Int = 5
    @Published var sun: Int = 150
    @Published var zombiesRemaining: Int = 0
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false
    @Published var selectedPlantType: PlantType = .peashooter

    private var timer: Timer?
    private var zombieTimer: Timer?
    private var sunTimer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 400
    private var gridColumns: Int = 5
    private var gridRows: Int = 9

    enum PlantType: CaseIterable {
        case peashooter
        case sunflower
        case wallnut
        case cherryBomb
        case snowpea

        var icon: String {
            switch self {
            case .peashooter: return "🥬"
            case .sunflower: return "🌻"
            case .wallnut: return "🥜"
            case .cherryBomb: return "🍒"
            case .snowpea: return "❄️"
            }
        }

        var cost: Int {
            switch self {
            case .peashooter: return 100
            case .sunflower: return 50
            case .wallnut: return 50
            case .cherryBomb: return 150
            case .snowpea: return 175
            }
        }

        var health: Int {
            switch self {
            case .peashooter: return 100
            case .sunflower: return 100
            case .wallnut: return 400
            case .cherryBomb: return 100
            case .snowpea: return 100
            }
        }

        var size: CGFloat {
            switch self {
            case .peashooter: return 28
            case .sunflower: return 28
            case .wallnut: return 28
            case .cherryBomb: return 28
            case .snowpea: return 28
            }
        }

        var color: Color {
            switch self {
            case .peashooter: return .green
            case .sunflower: return .yellow
            case .wallnut: return .brown
            case .cherryBomb: return .red
            case .snowpea: return .cyan
            }
        }

        var fireRate: TimeInterval {
            switch self {
            case .peashooter: return 1.5
            case .sunflower: return 5.0
            case .wallnut: return 0
            case .cherryBomb: return 0
            case .snowpea: return 1.5
            }
        }
    }

    struct Plant: Identifiable {
        let id = UUID()
        var gridIndex: Int
        let type: PlantType
        var health: Int
        var lastActionTime: Date = Date()
    }

    enum ZombieType {
        case normal
        case cone
        case bucket
        case boss

        var emoji: String {
            switch self {
            case .normal: return "🧟"
            case .cone: return "🧟‍♂️"
            case .bucket: return "🧟‍♀️"
            case .boss: return "👺"
            }
        }

        var health: Int {
            switch self {
            case .normal: return 100
            case .cone: return 200
            case .bucket: return 350
            case .boss: return 500
            }
        }

        var speed: CGFloat {
            switch self {
            case .normal: return 0.3
            case .cone: return 0.25
            case .bucket: return 0.2
            case .boss: return 0.15
            }
        }

        var size: CGFloat {
            switch self {
            case .normal: return 30
            case .cone: return 32
            case .bucket: return 34
            case .boss: return 45
            }
        }
    }

    struct PvZEnemy: Identifiable {
        let id = UUID()
        var gridIndex: Int
        var offsetX: CGFloat = 0
        let type: ZombieType
        var health: Int
        let maxHealth: Int
        var speed: CGFloat
        var eating: Bool = false
    }

    enum ProjectileType {
        case pea
        case snow
        case sun
    }

    struct PvZProjectile: Identifiable {
        let id = UUID()
        var gridIndex: Int
        var offsetX: CGFloat = 0
        let type: ProjectileType
        var damage: Int
    }

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
    }

    func startNewGame() {
        plants.removeAll()
        zombies.removeAll()
        projectiles.removeAll()
        wave = 1
        sun = 150
        zombiesRemaining = 0
        isGameOver = false
        gameStarted = false
        stopTimers()
    }

    func startGame() {
        guard !gameStarted else { return }
        gameStarted = true
        startWave()
        startTimers()
    }

    func selectPlantType(_ type: PlantType) {
        selectedPlantType = type
    }

    func handleTap(at location: CGPoint, screenWidth: CGFloat, screenHeight: CGFloat) {
        guard sun >= selectedPlantType.cost else { return }

        let cellWidth = screenWidth / CGFloat(gridColumns)
        let cellHeight = screenHeight / CGFloat(gridRows)

        let col = Int(location.x / cellWidth)
        let row = Int(location.y / cellHeight)

        guard col >= 0 && col < gridColumns && row >= 0 && row < gridRows else { return }

        let gridIndex = row * gridColumns + col

        // Check if plant already exists
        let hasPlant = plants.contains { $0.gridIndex == gridIndex }
        if !hasPlant {
            let plant = Plant(gridIndex: gridIndex, type: selectedPlantType, health: selectedPlantType.health)
            plants.append(plant)
            sun -= selectedPlantType.cost
        }
    }

    private func startWave() {
        let zombieCount = wave * 3 + 2
        zombiesRemaining = zombieCount

        var spawnDelay: TimeInterval = 2.0

        for i in 0..<zombieCount {
            DispatchQueue.main.asyncAfter(deadline: .now() + spawnDelay) { [weak self] in
                guard let self = self, self.gameStarted else { return }

                let row = Int.random(in: 0..<self.gridRows)
                let gridIndex = row * self.gridColumns + 4 // Start from rightmost column

                let isBoss = self.wave == self.maxWaves && i == zombieCount - 1
                let type: ZombieType = isBoss ? .boss : (self.wave > 3 ? ZombieType.allCases.randomElement()! : .normal)

                let zombie = PvZEnemy(
                    gridIndex: gridIndex,
                    type: type,
                    health: type.health,
                    maxHealth: type.health,
                    speed: type.speed
                )

                self.zombies.append(zombie)
            }

            spawnDelay += Double.random(in: 1.5...3.0)
        }
    }

    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/30.0, repeats: true) { _ in
            self.updateGame()
        }

        sunTimer = Timer.scheduledTimer(withTimeInterval: 8.0, repeats: true) { _ in
            self.sun += 25
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        zombieTimer?.invalidate()
        zombieTimer = nil
        sunTimer?.invalidate()
        sunTimer = nil
    }

    private func updateGame() {
        guard gameStarted else { return }
        let now = Date()

        // Update plants
        for i in 0..<plants.count {
            var plant = plants[i]

            // Check if zombie is in same row
            let zombiesInRow = zombies.filter { $0.gridIndex / gridColumns == plant.gridIndex / gridColumns }

            if plant.type == .sunflower && now.timeIntervalSince(plant.lastActionTime) >= plant.type.fireRate {
                sun += 25
                plant.lastActionTime = now
            } else if plant.type == .peashooter || plant.type == .snowpea {
                if !zombiesInRow.isEmpty && now.timeIntervalSince(plant.lastActionTime) >= plant.type.fireRate {
                    let projectileType: ProjectileType = plant.type == .snowpea ? .snow : .pea
                    let damage = plant.type == .snowpea ? 20 : 30

                    let projectile = PvZProjectile(
                        gridIndex: plant.gridIndex,
                        offsetX: 20,
                        type: projectileType,
                        damage: damage
                    )
                    projectiles.append(projectile)
                    plant.lastActionTime = now
                }
            } else if plant.type == .cherryBomb {
                // Cherry bomb explodes instantly
                let nearbyZombieIds = zombies.filter { zombie in
                    let dzRow = abs(zombie.gridIndex / gridColumns - plant.gridIndex / gridColumns)
                    return dzRow <= 1
                }.map { $0.id }

                for j in 0..<zombies.count {
                    if nearbyZombieIds.contains(zombies[j].id) {
                        zombies[j].health -= 1800
                    }
                }
                plants.remove(at: i)
                continue
            }

            plants[i] = plant
        }

        // Remove dead plants
        plants.removeAll { $0.health <= 0 }

        // Move projectiles
        for i in 0..<projectiles.count {
            projectiles[i].offsetX += 4
        }

        // Check projectile-zombie collisions
        var projectilesToRemove: [UUID] = []

        for projectile in projectiles {
            if projectile.offsetX > gameWidth - 30 {
                projectilesToRemove.append(projectile.id)
                continue
            }

            let targetRow = projectile.gridIndex / gridColumns

            for j in 0..<zombies.count {
                let zombieRow = zombies[j].gridIndex / gridColumns
                if zombieRow == targetRow {
                    let targetX = gameWidth - 30
                    if projectile.offsetX >= targetX - 20 {
                        zombies[j].health -= projectile.damage
                        projectilesToRemove.append(projectile.id)
                    }
                }
            }
        }

        projectiles.removeAll { projectilesToRemove.contains($0.id) }

        // Move zombies
        for i in 0..<zombies.count {
            zombies[i].offsetX -= zombies[i].speed
            zombies[i].eating = false
        }

        // Check zombie-plant collisions
        for i in 0..<zombies.count {
            if zombies[i].offsetX < 20 {
                // Zombie reached left side
                isGameOver = true
                stopTimers()
                return
            }

            let zombieRow = zombies[i].gridIndex / gridColumns

            // Check if eating plant
            for j in 0..<plants.count {
                let plantRow = plants[j].gridIndex / gridColumns
                if zombieRow == plantRow && plants[j].gridIndex % gridColumns == 0 {
                    zombies[i].eating = true
                    plants[j].health -= 1
                }
            }
        }

        // Remove dead zombies and check wave completion
        let zombiesBefore = zombies.count
        zombies.removeAll { $0.health <= 0 }
        zombiesRemaining = zombies.count

        if zombiesBefore > 0 && zombies.isEmpty && zombiesRemaining == 0 {
            if wave < maxWaves {
                wave += 1
                sun += 50
                startWave()
            } else {
                isGameOver = true
                stopTimers()
            }
        }
    }

    func stopGame() {
        stopTimers()
    }
}

extension PlantsVsZombiesViewModel.ZombieType: CaseIterable {
    static var allCases: [PlantsVsZombiesViewModel.ZombieType] {
        return [.normal, .cone, .bucket]
    }
}
