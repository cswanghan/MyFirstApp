//
//  ParkourViewModel.swift
//  MyFirstApp
//
//  Parkour Game ViewModel
//

import Foundation
import SwiftUI
import Combine

struct ParkourPlatform: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var width: CGFloat
}

struct ParkourCoin: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var collected: Bool = false
}

struct ParkourObstacle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
}

class ParkourViewModel: ObservableObject {
    @Published var score: Int = 0
    @Published var distance: Double = 0
    @Published var energy: Int = 100
    @Published var playerY: CGFloat = 100
    @Published var isJumping: Bool = false
    @Published var gameOver: Bool = false

    @Published var platforms: [ParkourPlatform] = []
    @Published var coins: [ParkourCoin] = []
    @Published var obstacles: [ParkourObstacle] = []

    private var timer: Timer?
    private var gameSpeed: Double = 5.0
    private var playerVelocityY: CGFloat = 0
    private let gravity: CGFloat = 0.8
    private let jumpForce: CGFloat = -15
    private var isOnGround: Bool = true

    init() {
        resetGame()
    }

    func resetGame() {
        score = 0
        distance = 0
        energy = 100
        playerY = 100
        isJumping = false
        gameOver = false
        playerVelocityY = 0
        isOnGround = true

        platforms.removeAll()
        coins.removeAll()
        obstacles.removeAll()

        // Initialize platforms
        for i in 0..<5 {
            platforms.append(ParkourPlatform(
                x: CGFloat(i) * 150 + 100,
                y: 80,
                width: 100
            ))
        }

        startGame()
    }

    func startGame() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { [weak self] _ in
            self?.updateGame()
        }
    }

    func stopGame() {
        timer?.invalidate()
        timer = nil
    }

    private func updateGame() {
        guard !gameOver else { return }

        // Update distance
        distance += gameSpeed / 10

        // Increase speed over time
        if Int(distance) % 100 == 0 && Int(distance) > 0 {
            gameSpeed = min(gameSpeed + 0.1, 15)
        }

        // Update player physics
        playerVelocityY += gravity
        playerY += playerVelocityY

        // Check ground collision
        isOnGround = false
        for platform in platforms {
            if playerY >= platform.y - 25 && playerY <= platform.y + 25 {
                if platform.x - platform.width/2 < UIScreen.main.bounds.width - 100 &&
                   platform.x + platform.width/2 > UIScreen.main.bounds.width - 130 {
                    if playerVelocityY > 0 {
                        playerY = platform.y - 25
                        playerVelocityY = 0
                        isOnGround = true
                        isJumping = false
                    }
                }
            }
        }

        // Fall off screen
        if playerY > 300 {
            gameOver = true
            stopGame()
            return
        }

        // Move platforms
        for i in platforms.indices {
            platforms[i].x -= CGFloat(gameSpeed)
        }

        // Remove old platforms and add new ones
        platforms.removeAll { $0.x < -100 }
        if let lastPlatform = platforms.last {
            if lastPlatform.x < UIScreen.main.bounds.width {
                let newX = lastPlatform.x + CGFloat.random(in: 100...180)
                let newY = CGFloat.random(in: 60...120)
                let newWidth = CGFloat.random(in: 80...120)
                platforms.append(ParkourPlatform(x: newX, y: newY, width: newWidth))

                // Maybe add coin
                if Int.random(in: 0..<3) == 0 {
                    coins.append(ParkourCoin(x: newX, y: newY - 40))
                }

                // Maybe add obstacle
                if Int.random(in: 0..<5) == 0 {
                    obstacles.append(ParkourObstacle(x: newX, y: newY - 35))
                }
            }
        }

        // Move coins
        for i in coins.indices {
            coins[i].x -= CGFloat(gameSpeed)
        }

        // Move obstacles
        for i in obstacles.indices {
            obstacles[i].x -= CGFloat(gameSpeed)
        }

        // Check coin collection
        checkCoinCollection()

        // Check obstacle collision
        checkObstacleCollision()

        // Update score
        score = Int(distance) + coins.filter { $0.collected }.count * 10
    }

    private func checkCoinCollection() {
        let playerX = UIScreen.main.bounds.width - 100

        for i in coins.indices {
            if !coins[i].collected {
                let dx = abs(coins[i].x - playerX)
                let dy = abs(coins[i].y - playerY)

                if dx < 25 && dy < 35 {
                    coins[i].collected = true
                }
            }
        }

        coins.removeAll { $0.x < -50 || $0.collected }
    }

    private func checkObstacleCollision() {
        let playerX = UIScreen.main.bounds.width - 100

        for obstacle in obstacles {
            let dx = abs(obstacle.x - playerX)
            let dy = abs(obstacle.y - playerY)

            if dx < 20 && dy < 30 {
                energy -= 20
                obstacles.removeAll { $0.id == obstacle.id }

                if energy <= 0 {
                    gameOver = true
                    stopGame()
                }
            }
        }

        obstacles.removeAll { $0.x < -50 }
    }

    func handleSwipe(_ x: CGFloat, direction: CGSize) {
        guard !gameOver else { return }

        // Jump on tap or swipe up
        if isOnGround {
            playerVelocityY = jumpForce
            isOnGround = false
            isJumping = true
        }
    }

    func jump() {
        guard !gameOver, isOnGround else { return }
        playerVelocityY = jumpForce
        isOnGround = false
        isJumping = true
    }
}
