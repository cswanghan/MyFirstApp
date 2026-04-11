//
//  FruitNinjaViewModel.swift
//  MyFirstApp
//
//  Fruit Ninja Game ViewModel - 切水果
//

import SwiftUI
import Combine

class FruitNinjaViewModel: ObservableObject {
    @Published var fruits: [NinjaFruit] = []
    @Published var bombs: [Bomb] = []
    @Published var sliceEffects: [SliceEffect] = []
    @Published var score: Int = 0
    @Published var combo: Int = 0
    @Published var maxCombo: Int = 0
    @Published var lives: Int = 3
    @Published var timeRemaining: Int = 60
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false
    @Published var isPaused: Bool = false

    private var timer: Timer?
    private var spawnTimer: Timer?
    private var gameTimer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500
    private var lastSliceTime: Date?
    private let comboTimeout: TimeInterval = 0.5

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
    }

    func startNewGame() {
        score = 0
        combo = 0
        maxCombo = 0
        lives = 3
        timeRemaining = 60
        isGameOver = false
        gameStarted = false
        isPaused = false
        fruits.removeAll()
        bombs.removeAll()
        sliceEffects.removeAll()
        stopTimers()
    }

    func startGame() {
        guard !gameStarted else { return }
        gameStarted = true
        startTimers()
    }

    func pauseGame() {
        isPaused = true
        stopTimers()
    }

    func resumeGame() {
        isPaused = false
        startTimers()
    }

    private func startTimers() {
        // Game update timer (60 fps)
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            self.updateGame()
        }

        // Spawn timer
        spawnTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { _ in
            self.spawnObject()
        }

        // Game countdown timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.gameOver()
            }
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        spawnTimer?.invalidate()
        spawnTimer = nil
        gameTimer?.invalidate()
        gameTimer = nil
    }

    private func spawnObject() {
        guard gameStarted && !isPaused else { return }

        let x = CGFloat.random(in: 50...(gameWidth - 50))
        let isBomb = Int.random(in: 0...8) == 0 // 12.5% chance for bomb

        if isBomb {
            let bomb = Bomb(
                id: Date().timeIntervalSince1970,
                x: x,
                y: gameHeight + 30,
                velocityX: CGFloat.random(in: -2...2),
                velocityY: -CGFloat.random(in: 12...16),
                rotation: 0,
                rotationSpeed: CGFloat.random(in: -5...5),
                size: 45,
                isSliced: false
            )
            bombs.append(bomb)
        } else {
            let type = NinjaFruitType.allCases.randomElement()!
            let fruit = NinjaFruit(
                id: Date().timeIntervalSince1970,
                x: x,
                y: gameHeight + 30,
                velocityX: CGFloat.random(in: -3...3),
                velocityY: -CGFloat.random(in: 12...18),
                rotation: 0,
                rotationSpeed: CGFloat.random(in: -8...8),
                size: type.defaultSize,
                type: type,
                isSliced: false
            )
            fruits.append(fruit)
        }
    }

    private func updateGame() {
        guard gameStarted && !isPaused else { return }

        let gravity: CGFloat = 0.35

        // Update fruits
        for i in 0..<fruits.count {
            fruits[i].x += fruits[i].velocityX
            fruits[i].y += fruits[i].velocityY
            fruits[i].velocityY += gravity
            fruits[i].rotation += fruits[i].rotationSpeed
        }
        fruits.removeAll { $0.y > gameHeight + 100 || $0.isSliced }

        // Update bombs
        for i in 0..<bombs.count {
            bombs[i].x += bombs[i].velocityX
            bombs[i].y += bombs[i].velocityY
            bombs[i].velocityY += gravity
            bombs[i].rotation += bombs[i].rotationSpeed
        }
        bombs.removeAll { $0.y > gameHeight + 100 }

        // Update slice effects
        for i in 0..<sliceEffects.count {
            sliceEffects[i].vOffset -= 3
            sliceEffects[i].opacity -= 0.03
        }
        sliceEffects.removeAll { $0.opacity <= 0 }

        // Check combo timeout
        if let lastTime = lastSliceTime {
            if Date().timeIntervalSince(lastTime) > comboTimeout {
                combo = 0
            }
        }
    }

    func checkSlice(at point: CGPoint) {
        guard gameStarted && !isPaused else { return }

        let sliceRadius: CGFloat = 30

        // Check fruits
        for i in 0..<fruits.count {
            let fruit = fruits[i]
            let distance = hypot(point.x - fruit.x, point.y - fruit.y)

            if distance < sliceRadius + fruit.size / 2 {
                // Slice the fruit
                fruits[i].isSliced = true

                // Update combo
                let now = Date()
                if let lastTime = lastSliceTime, now.timeIntervalSince(lastTime) < comboTimeout {
                    combo += 1
                    maxCombo = max(maxCombo, combo)
                } else {
                    combo = 1
                }
                lastSliceTime = now

                // Calculate score with combo bonus
                let baseScore = fruit.type.points
                let comboBonus = combo > 1 ? combo * 5 : 0
                score += baseScore + comboBonus

                // Create slice effect
                let effect = SliceEffect(
                    id: Date().timeIntervalSince1970,
                    x: fruit.x,
                    y: fruit.y,
                    vOffset: 0,
                    opacity: 1.0,
                    size: fruit.size,
                    direction: fruit.velocityX > 0 ? 1 : 0,
                    isBomb: false
                )
                sliceEffects.append(effect)
            }
        }

        // Check bombs
        for i in 0..<bombs.count {
            let bomb = bombs[i]
            let distance = hypot(point.x - bomb.x, point.y - bomb.y)

            if distance < sliceRadius + bomb.size / 2 {
                // Hit a bomb!
                bombs[i].isSliced = true

                // Lose a life
                lives -= 1

                // Reset combo
                combo = 0

                // Create explosion effect
                let effect = SliceEffect(
                    id: Date().timeIntervalSince1970,
                    x: bomb.x,
                    y: bomb.y,
                    vOffset: 0,
                    opacity: 1.0,
                    size: bomb.size,
                    direction: 0,
                    isBomb: true
                )
                sliceEffects.append(effect)

                if lives <= 0 {
                    gameOver()
                }
            }
        }
    }

    private func gameOver() {
        isGameOver = true
        stopTimers()
    }

    func stopGame() {
        stopTimers()
    }
}

// MARK: - Models

struct NinjaFruit: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    var velocityX: CGFloat
    var velocityY: CGFloat
    var rotation: Double
    var rotationSpeed: CGFloat
    var size: CGFloat
    var type: NinjaFruitType
    var isSliced: Bool
}

struct Bomb: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    var velocityX: CGFloat
    var velocityY: CGFloat
    var rotation: Double
    var rotationSpeed: CGFloat
    var size: CGFloat
    var isSliced: Bool
}

struct SliceEffect: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    var vOffset: CGFloat
    var opacity: Double
    var size: CGFloat
    var direction: Int // 0 = left, 1 = right
    var isBomb: Bool
}

// MARK: - Fruit Types

enum NinjaFruitType: CaseIterable {
    case apple
    case orange
    case watermelon
    case banana
    case grape
    case strawberry
    case mango
    case pineapple

    var icon: String {
        switch self {
        case .apple: return "🍎"
        case .orange: return "🍊"
        case .watermelon: return "🍉"
        case .banana: return "🍌"
        case .grape: return "🍇"
        case .strawberry: return "🍓"
        case .mango: return "🥭"
        case .pineapple: return "🍍"
        }
    }

    var color: Color {
        switch self {
        case .apple: return .red
        case .orange: return .orange
        case .watermelon: return .green
        case .banana: return .yellow
        case .grape: return .purple
        case .strawberry: return .red
        case .mango: return .orange
        case .pineapple: return .yellow
        }
    }

    var points: Int {
        switch self {
        case .apple: return 10
        case .orange: return 10
        case .watermelon: return 15
        case .banana: return 10
        case .grape: return 10
        case .strawberry: return 15
        case .mango: return 15
        case .pineapple: return 20
        }
    }

    var defaultSize: CGFloat {
        switch self {
        case .watermelon: return 50
        case .pineapple: return 45
        case .mango: return 40
        case .banana: return 45
        case .apple: return 35
        case .orange: return 35
        case .grape: return 30
        case .strawberry: return 30
        }
    }
}
