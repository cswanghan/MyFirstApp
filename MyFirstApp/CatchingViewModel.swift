//
//  CatchingViewModel.swift
//  MyFirstApp
//
//  Fruit Catching Game ViewModel
//

import SwiftUI
import Combine

class CatchingViewModel: ObservableObject {
    @Published var basketX: CGFloat = 0
    @Published var fruits: [CatchingFruit] = []
    @Published var score: Int = 0
    @Published var lives: Int = 3
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false

    private var timer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500
    private let basketWidth: CGFloat = 80
    private let basketHeight: CGFloat = 40
    private let fruitSize: CGFloat = 30
    private var spawnTimer: Timer?

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        basketX = width / 2
    }

    func startNewGame() {
        score = 0
        lives = 3
        isGameOver = false
        gameStarted = false
        fruits.removeAll()
        stopTimers()
    }

    func startGame() {
        guard !gameStarted else { return }
        gameStarted = true
        startTimers()
    }

    func moveBasket(to x: CGFloat) {
        basketX = min(max(x, basketWidth / 2), gameWidth - basketWidth / 2)
    }

    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            self.updateGame()
        }

        spawnTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { _ in
            self.spawnFruit()
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        spawnTimer?.invalidate()
        spawnTimer = nil
    }

    private func spawnFruit() {
        let fruitTypes: [CatchingFruitType] = [.apple, .orange, .banana, .grape, .cherry]
        let type = fruitTypes.randomElement()!
        let x = CGFloat.random(in: fruitSize...(gameWidth - fruitSize))

        fruits.append(CatchingFruit(
            id: Date().timeIntervalSince1970,
            x: x,
            y: -fruitSize,
            type: type,
            speed: CGFloat.random(in: 2...4)
        ))
    }

    private func updateGame() {
        guard gameStarted else { return }

        // Move fruits
        for i in 0..<fruits.count {
            fruits[i].y += fruits[i].speed
        }

        // Check for catches and misses
        var indicesToRemove: [Double] = []

        for fruit in fruits {
            // Check if caught by basket
            if fruit.y + fruitSize >= gameHeight - basketHeight - 20 &&
               fruit.y + fruitSize <= gameHeight - 20 &&
               fruit.x >= basketX - basketWidth / 2 - fruitSize / 2 &&
               fruit.x <= basketX + basketWidth / 2 + fruitSize / 2 {

                indicesToRemove.append(fruit.id)
                score += fruit.type.points
            }
            // Check if missed (fell off screen)
            else if fruit.y > gameHeight {
                indicesToRemove.append(fruit.id)
                lives -= 1

                if lives <= 0 {
                    isGameOver = true
                    stopTimers()
                }
            }
        }

        fruits.removeAll { indicesToRemove.contains($0.id) }
    }

    func stopGame() {
        stopTimers()
    }
}

struct CatchingFruit: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let type: CatchingFruitType
    let speed: CGFloat
}

enum CatchingFruitType {
    case apple
    case orange
    case banana
    case grape
    case cherry

    var icon: String {
        switch self {
        case .apple: return "🍎"
        case .orange: return "🍊"
        case .banana: return "🍌"
        case .grape: return "🍇"
        case .cherry: return "🍒"
        }
    }

    var points: Int {
        switch self {
        case .apple: return 10
        case .orange: return 15
        case .banana: return 20
        case .grape: return 25
        case .cherry: return 30
        }
    }
}
