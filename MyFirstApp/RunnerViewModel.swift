//
//  RunnerViewModel.swift
//  MyFirstApp
//
//  Runner Game ViewModel
//

import SwiftUI
import Combine

class RunnerViewModel: ObservableObject {
    @Published var playerY: CGFloat = 0
    @Published var playerX: CGFloat = 0
    @Published var obstacles: [RunnerObstacle] = []
    @Published var coins: [Coin] = []
    @Published var score: Int = 0
    @Published var lives: Int = 3
    @Published var gameOver: Bool = false
    @Published var isPlaying: Bool = false
    @Published var speed: Double = 5.0
    @Published var distance: Int = 0
    @Published var playerOffsetX: CGFloat = 0
    @Published var roadOffset: Double = 0

    private var timer: Timer?
    var gameWidth: CGFloat = 300
    var gameHeight: CGFloat = 500
    private let groundHeight: CGFloat = 80

    var isJumping: Bool = false
    private var jumpVelocity: CGFloat = 0
    private let gravity: CGFloat = 0.8
    private let jumpStrength: CGFloat = -15

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        playerX = width / 2
        playerOffsetX = 0
    }

    func resetGame() {
        score = 0
        lives = 3
        distance = 0
        speed = 5.0
        gameOver = false
        isPlaying = false
        obstacles.removeAll()
        coins.removeAll()
        playerY = 0
        playerOffsetX = 0
        roadOffset = 0
        isJumping = false
        jumpVelocity = 0
        stopTimer()
    }

    func startGame() {
        guard !isPlaying else { return }
        isPlaying = true
        startTimer()
    }

    func jump() {
        guard !isJumping && isPlaying else { return }
        isJumping = true
        jumpVelocity = jumpStrength
    }

    func updatePlayerPosition(_ x: CGFloat, roadWidth: CGFloat) {
        guard isPlaying else { return }
        let relativeX = x - (gameWidth - roadWidth) / 2
        playerOffsetX = min(max(relativeX - roadWidth / 2, -roadWidth / 2 + 20), roadWidth / 2 - 20)
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            self.updateGame()
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func updateGame() {
        guard isPlaying else { return }

        // Update distance
        distance += Int(speed)
        roadOffset += speed
        if roadOffset > 60 {
            roadOffset = 0
        }

        // Increase speed over time
        if distance % 500 == 0 {
            speed += 0.5
        }

        // Handle jumping
        if isJumping {
            playerY += jumpVelocity
            jumpVelocity += gravity

            if playerY >= 0 {
                playerY = 0
                isJumping = false
                jumpVelocity = 0
            }
        }

        // Spawn obstacles
        if Int.random(in: 0..<50) == 0 {
            spawnObstacle()
        }

        // Spawn coins
        if Int.random(in: 0..<40) == 0 {
            spawnCoin()
        }

        // Move obstacles
        for i in 0..<obstacles.count {
            obstacles[i].y += speed
        }

        // Move coins
        for i in 0..<coins.count {
            coins[i].y += speed
        }

        // Check collisions
        checkCollisions()

        // Remove off-screen items
        obstacles.removeAll { $0.y > gameHeight + 50 }
        coins.removeAll { $0.y > gameHeight + 50 }

        // Update score
        score = distance / 10
    }

    private func spawnObstacle() {
        let types: [RunnerObstacleType] = [.barrier, .spike, .box]
        let type = types.randomElement()!
        let lane = Int.random(in: 0..<3)
        let laneWidth = gameWidth / 3

        obstacles.append(RunnerObstacle(
            id: Date().timeIntervalSince1970,
            x: CGFloat(lane) * laneWidth + laneWidth / 2,
            y: -50,
            type: type,
            offsetX: CGFloat(lane - 1) * laneWidth
        ))
    }

    private func spawnCoin() {
        let lane = Int.random(in: 0..<3)
        let laneWidth = gameWidth / 3

        coins.append(Coin(
            id: Date().timeIntervalSince1970,
            x: CGFloat(lane) * laneWidth + laneWidth / 2,
            y: -30,
            offsetX: CGFloat(lane - 1) * laneWidth
        ))
    }

    private func checkCollisions() {
        let playerRect = CGRect(
            x: gameWidth / 2 + playerOffsetX - 15,
            y: gameHeight - groundHeight - 50 + playerY,
            width: 30,
            height: 40
        )

        // Check obstacle collisions
        for obstacle in obstacles {
            let obstacleWidth: CGFloat = obstacle.type == .box ? 40 : 30
            let obstacleHeight: CGFloat = obstacle.type == .spike ? 20 : 40

            let obstacleRect = CGRect(
                x: obstacle.x - obstacleWidth / 2,
                y: obstacle.y,
                width: obstacleWidth,
                height: obstacleHeight
            )

            if playerRect.intersects(obstacleRect) {
                lives -= 1
                if let index = obstacles.firstIndex(where: { $0.id == obstacle.id }) {
                    obstacles.remove(at: index)
                }
                if lives <= 0 {
                    gameOver = true
                    stopTimer()
                }
                break
            }
        }

        // Check coin collisions
        for coin in coins {
            let coinRect = CGRect(
                x: coin.x - 15,
                y: coin.y - 15,
                width: 30,
                height: 30
            )

            if playerRect.intersects(coinRect) {
                score += 50
                if let index = coins.firstIndex(where: { $0.id == coin.id }) {
                    coins.remove(at: index)
                }
            }
        }
    }
}

struct RunnerObstacle: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let type: RunnerObstacleType
    var offsetX: CGFloat
}

enum RunnerObstacleType {
    case barrier
    case spike
    case box

    var icon: String {
        switch self {
        case .barrier: return "exclamationmark.triangle.fill"
        case .spike: return "triangle.fill"
        case .box: return "shippingbox.fill"
        }
    }

    var color: Color {
        switch self {
        case .barrier: return .orange
        case .spike: return .red
        case .box: return .brown
        }
    }
}

struct Coin: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    var offsetX: CGFloat
}
