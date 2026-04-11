//
//  SubmarineViewModel.swift
//  MyFirstApp
//
//  Submarine Game ViewModel
//

import SwiftUI
import Combine

class SubmarineViewModel: ObservableObject {
    @Published var submarineX: CGFloat = 0
    @Published var submarineY: CGFloat = 0
    @Published var treasures: [Treasure] = []
    @Published var enemies: [SubmarineEnemy] = []
    @Published var torpedoes: [Torpedo] = []
    @Published var score: Int = 0
    @Published var level: Int = 1
    @Published var oxygen: Double = 100
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false

    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500
    private var timer: Timer?
    private var spawnTimer: Timer?
    private let submarineSize: CGFloat = 40

    func setGameSize(_ size: CGSize) {
        gameWidth = size.width - 32
        gameHeight = size.height - 160
        submarineX = gameWidth / 2
        submarineY = gameHeight - 60
    }

    func startNewGame() {
        score = 0
        level = 1
        oxygen = 100
        isGameOver = false
        gameStarted = false
        treasures.removeAll()
        enemies.removeAll()
        torpedoes.removeAll()
        submarineX = gameWidth / 2
        submarineY = gameHeight - 60
        stopTimers()
    }

    func startGame(in size: CGSize) {
        guard !gameStarted else { return }
        gameStarted = true
        startTimers()
    }

    func moveSubmarine(to location: CGPoint, in size: CGSize) {
        let gameHeight = size.height - 160
        submarineX = min(max(location.x, submarineSize / 2), gameWidth - submarineSize / 2)
        submarineY = min(max(location.y, submarineSize / 2), gameHeight - submarineSize / 2)
    }

    func fireTorpedo() {
        guard gameStarted else { return }

        torpedoes.append(Torpedo(
            id: Date().timeIntervalSince1970,
            x: submarineX,
            y: submarineY - 20,
            speed: 8
        ))
    }

    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            self.updateGame()
        }

        spawnTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { _ in
            self.spawnObjects()
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        spawnTimer?.invalidate()
        spawnTimer = nil
    }

    private func spawnObjects() {
        guard gameStarted else { return }

        // Spawn treasure
        if Int.random(in: 0...2) == 0 {
            let x = CGFloat.random(in: 30...(gameWidth - 30))
            treasures.append(Treasure(
                id: Date().timeIntervalSince1970,
                x: x,
                y: -30,
                speed: CGFloat.random(in: 1...2),
                type: TreasureType.allCases.randomElement()!
            ))
        }

        // Spawn enemy based on level
        if Int.random(in: 0...max(1, 3 - level / 3)) == 0 {
            let x = CGFloat.random(in: 30...(gameWidth - 30))
            enemies.append(SubmarineEnemy(
                id: Date().timeIntervalSince1970,
                x: x,
                y: -30,
                speed: Float.random(in: 1.5...Float(level + 1)),
                type: SubmarineEnemyType.allCases.randomElement()!
            ))
        }
    }

    private func updateGame() {
        guard gameStarted else { return }

        // Decrease oxygen
        oxygen -= 0.05
        if oxygen <= 0 {
            isGameOver = true
            stopTimers()
            return
        }

        // Move treasures
        for i in 0..<treasures.count {
            treasures[i].y += treasures[i].speed
        }
        treasures.removeAll { $0.y > gameHeight + 30 }

        // Move enemies
        for i in 0..<enemies.count {
            enemies[i].y += CGFloat(enemies[i].speed)
        }
        enemies.removeAll { $0.y > gameHeight + 30 }

        // Move torpedoes
        for i in 0..<torpedoes.count {
            torpedoes[i].y -= torpedoes[i].speed
        }
        torpedoes.removeAll { $0.y < -10 }

        // Check collision with treasures
        var treasuresToRemove: [Double] = []
        for treasure in treasures {
            if abs(treasure.x - submarineX) < submarineSize / 2 + treasure.size / 2 &&
               abs(treasure.y - submarineY) < submarineSize / 2 + treasure.size / 2 {
                treasuresToRemove.append(treasure.id)
                score += treasure.type.points
                oxygen = min(oxygen + 10, 100)
            }
        }
        treasures.removeAll { treasuresToRemove.contains($0.id) }

        // Check torpedo-enemy collision
        var torpedoesToRemove: [Double] = []
        var enemiesToRemove: [Double] = []

        for torpedo in torpedoes {
            for enemy in enemies {
                if abs(torpedo.x - enemy.x) < 20 &&
                   abs(torpedo.y - enemy.y) < enemy.size / 2 {
                    torpedoesToRemove.append(torpedo.id)
                    enemiesToRemove.append(enemy.id)
                    score += enemy.type.points * 2
                }
            }
        }
        torpedoes.removeAll { torpedoesToRemove.contains($0.id) }
        enemies.removeAll { enemiesToRemove.contains($0.id) }

        // Check collision with enemies (game over)
        for enemy in enemies {
            if abs(enemy.x - submarineX) < submarineSize / 2 + enemy.size / 3 &&
               abs(enemy.y - submarineY) < submarineSize / 2 + enemy.size / 3 {
                isGameOver = true
                stopTimers()
                return
            }
        }

        // Level up every 500 points
        let newLevel = score / 500 + 1
        if newLevel > level {
            level = newLevel
            oxygen = min(oxygen + 30, 100)
        }
    }

    func stopGame() {
        stopTimers()
    }
}

struct Treasure: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let speed: CGFloat
    let type: TreasureType

    var size: CGFloat {
        type.size
    }
}

enum TreasureType: CaseIterable {
    case coin
    case chest
    case pearl

    var icon: String {
        switch self {
        case .coin: return "dollarsign.circle.fill"
        case .chest: return "shippingbox.fill"
        case .pearl: return "circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .coin: return .yellow
        case .chest: return .orange
        case .pearl: return .white
        }
    }

    var points: Int {
        switch self {
        case .coin: return 10
        case .chest: return 50
        case .pearl: return 100
        }
    }

    var size: CGFloat {
        switch self {
        case .coin: return 25
        case .chest: return 35
        case .pearl: return 20
        }
    }
}

struct SubmarineEnemy: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let speed: Float
    let type: SubmarineEnemyType

    var size: CGFloat {
        type.size
    }
}

enum SubmarineEnemyType: CaseIterable {
    case fish
    case shark
    case octopus

    var icon: String {
        switch self {
        case .fish: return "fish"
        case .shark: return "shark"
        case .octopus: return "tortoise.fill"
        }
    }

    var color: Color {
        switch self {
        case .fish: return .orange
        case .shark: return .gray
        case .octopus: return .purple
        }
    }

    var points: Int {
        switch self {
        case .fish: return 15
        case .shark: return 30
        case .octopus: return 25
        }
    }

    var size: CGFloat {
        switch self {
        case .fish: return 30
        case .shark: return 45
        case .octopus: return 35
        }
    }
}

struct Torpedo: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let speed: CGFloat
}
