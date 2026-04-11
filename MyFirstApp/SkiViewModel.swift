//
//  SkiViewModel.swift
//  MyFirstApp
//
//  Skiing Game ViewModel
//

import SwiftUI
import Combine

class SkiViewModel: ObservableObject {
    @Published var playerX: CGFloat = 0
    @Published var obstacles: [SkiObstacle] = []
    @Published var score: Int = 0
    @Published var lives: Int = 3
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false
    @Published var distance: Int = 0

    private var timer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500
    private let playerWidth: CGFloat = 30
    private let playerHeight: CGFloat = 40
    private let obstacleWidth: CGFloat = 40
    private let obstacleHeight: CGFloat = 30
    private var spawnTimer: Timer?
    private var difficultyTimer: Timer?
    private var spawnInterval: TimeInterval = 1.5
    private var baseSpeed: CGFloat = 3.0
    private var speed: CGFloat = 3.0

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        playerX = width / 2
    }

    func startNewGame() {
        score = 0
        lives = 3
        isGameOver = false
        gameStarted = false
        obstacles.removeAll()
        distance = 0
        spawnInterval = 1.5
        speed = baseSpeed
        playerX = gameWidth / 2
        stopTimers()
    }

    func startGame() {
        guard !gameStarted else { return }
        gameStarted = true
        startTimers()
    }

    func movePlayer(to x: CGFloat) {
        playerX = min(max(x, playerWidth / 2), gameWidth - playerWidth / 2)
    }

    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            self.updateGame()
        }

        spawnTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { _ in
            self.spawnObstacle()
        }

        // Increase difficulty over time
        difficultyTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { _ in
            self.increaseDifficulty()
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        spawnTimer?.invalidate()
        spawnTimer = nil
        difficultyTimer?.invalidate()
        difficultyTimer = nil
    }

    private func increaseDifficulty() {
        speed = min(speed + 0.5, 8.0)
        spawnInterval = max(spawnInterval - 0.1, 0.5)

        // Reschedule spawn timer with new interval
        spawnTimer?.invalidate()
        spawnTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { _ in
            self.spawnObstacle()
        }
    }

    private func spawnObstacle() {
        let types: [SkiObstacleType] = [.tree, .rock, .snowman]
        let type = types.randomElement()!
        let x = CGFloat.random(in: obstacleWidth...(gameWidth - obstacleWidth))

        obstacles.append(SkiObstacle(
            id: Date().timeIntervalSince1970,
            x: x,
            y: -obstacleHeight,
            type: type,
            speed: speed
        ))
    }

    private func updateGame() {
        guard gameStarted else { return }

        // Update distance
        distance += 1

        // Move obstacles
        for i in 0..<obstacles.count {
            obstacles[i].y += obstacles[i].speed
        }

        // Check for collisions and misses
        var indicesToRemove: [Double] = []

        for obstacle in obstacles {
            // Check collision with player
            if checkCollision(playerX: playerX, obstacle: obstacle) {
                indicesToRemove.append(obstacle.id)
                lives -= 1

                if lives <= 0 {
                    isGameOver = true
                    stopTimers()
                    return
                }
            }
            // Check if passed (scored)
            else if obstacle.y > gameHeight {
                indicesToRemove.append(obstacle.id)
                score += 10
            }
        }

        obstacles.removeAll { indicesToRemove.contains($0.id) }
    }

    private func checkCollision(playerX: CGFloat, obstacle: SkiObstacle) -> Bool {
        let playerLeft = playerX - playerWidth / 2
        let playerRight = playerX + playerWidth / 2
        let playerTop = gameHeight - playerHeight - 20
        let playerBottom = gameHeight - 20

        let obstacleLeft = obstacle.x - obstacleWidth / 2
        let obstacleRight = obstacle.x + obstacleWidth / 2
        let obstacleTop = obstacle.y
        let obstacleBottom = obstacle.y + obstacleHeight

        return playerLeft < obstacleRight &&
               playerRight > obstacleLeft &&
               playerTop < obstacleBottom &&
               playerBottom > obstacleTop
    }

    func stopGame() {
        stopTimers()
    }
}

struct SkiObstacle: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let type: SkiObstacleType
    var speed: CGFloat
}

enum SkiObstacleType {
    case tree
    case rock
    case snowman

    var icon: String {
        switch self {
        case .tree: return "🌲"
        case .rock: return "🪨"
        case .snowman: return "⛄"
        }
    }
}
