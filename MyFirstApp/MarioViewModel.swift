//
//  MarioViewModel.swift
//  MyFirstApp
//
//  Mario-style Platform Game ViewModel
//

import SwiftUI
import Combine

enum MarioDirection {
    case left, right, none
}

class MarioViewModel: ObservableObject {
    @Published var playerX: CGFloat = 50
    @Published var playerY: CGFloat = 200
    @Published var velocityY: CGFloat = 0
    @Published var score: Int = 0
    @Published var lives: Int = 3
    @Published var isGameOver: Bool = false
    @Published var isWin: Bool = false
    @Published var direction: MarioDirection = .none
    @Published var isJumping: Bool = false

    // 游戏元素
    @Published var platforms: [CGRect] = []
    @Published var coins: [CGRect] = []
    @Published var enemies: [CGRect] = []
    @Published var flagPosition: CGRect = CGRect(x: 700, y: 280, width: 30, height: 100)

    private let groundY: CGFloat = 320
    private let gravity: CGFloat = 0.8
    private let jumpForce: CGFloat = -15
    private let moveSpeed: CGFloat = 5
    private let gameWidth: CGFloat = 800
    private let gameHeight: CGFloat = 400
    private let playerSize: CGFloat = 30

    private var gameLoopTimer: Timer?
    private var animationTimer: Timer?

    init() {
        startNewGame()
    }

    func startNewGame() {
        playerX = 50
        playerY = groundY - playerSize
        velocityY = 0
        score = 0
        lives = 3
        isGameOver = false
        isWin = false
        direction = .none
        isJumping = false

        setupLevel()
        startGameLoop()
    }

    private func setupLevel() {
        platforms = [
            CGRect(x: 0, y: groundY, width: gameWidth, height: 80),  // 地面
            CGRect(x: 100, y: 260, width: 80, height: 20),
            CGRect(x: 220, y: 220, width: 80, height: 20),
            CGRect(x: 350, y: 260, width: 80, height: 20),
            CGRect(x: 450, y: 200, width: 80, height: 20),
            CGRect(x: 550, y: 260, width: 80, height: 20),
            CGRect(x: 650, y: 200, width: 100, height: 20),
        ]

        coins = [
            CGRect(x: 130, y: 220, width: 20, height: 20),
            CGRect(x: 250, y: 180, width: 20, height: 20),
            CGRect(x: 380, y: 220, width: 20, height: 20),
            CGRect(x: 480, y: 160, width: 20, height: 20),
            CGRect(x: 580, y: 220, width: 20, height: 20),
            CGRect(x: 680, y: 160, width: 20, height: 20),
        ]

        enemies = [
            CGRect(x: 300, y: groundY - 25, width: 25, height: 25),
            CGRect(x: 500, y: groundY - 25, width: 25, height: 25),
        ]
    }

    private func startGameLoop() {
        gameLoopTimer?.invalidate()
        gameLoopTimer = Timer.scheduledTimer(withTimeInterval: 1/60, repeats: true) { [weak self] _ in
            self?.update()
        }
    }

    private func update() {
        guard !isGameOver && !isWin else { return }

        // 水平移动
        switch direction {
        case .left:
            playerX = max(0, playerX - moveSpeed)
        case .right:
            playerX = min(gameWidth - playerSize, playerX + moveSpeed)
        case .none:
            break
        }

        // 重力
        velocityY += gravity
        playerY += velocityY

        // 碰撞检测
        checkPlatformCollision()
        checkCoinCollision()
        checkEnemyCollision()
        checkFlagCollision()

        // 掉落检测
        if playerY > gameHeight {
            playerDied()
        }
    }

    private func checkPlatformCollision() {
        let playerRect = CGRect(x: playerX, y: playerY, width: playerSize, height: playerSize)

        for platform in platforms {
            if playerRect.intersects(platform) {
                // 从上方落下
                if velocityY > 0 && playerY + playerSize <= platform.minY + velocityY + 10 {
                    playerY = platform.minY - playerSize
                    velocityY = 0
                    isJumping = false
                }
            }
        }
    }

    private func checkCoinCollision() {
        let playerRect = CGRect(x: playerX, y: playerY, width: playerSize, height: playerSize)

        coins.removeAll { coin in
            if playerRect.intersects(coin) {
                score += 100
                return true
            }
            return false
        }
    }

    private func checkEnemyCollision() {
        let playerRect = CGRect(x: playerX, y: playerY, width: playerSize, height: playerSize)

        for enemy in enemies {
            if playerRect.intersects(enemy) {
                // 踩到敌人
                if velocityY > 0 && playerY + playerSize <= enemy.minY + 10 {
                    enemies.removeAll { $0 == enemy }
                    velocityY = jumpForce * 0.7
                    score += 200
                } else {
                    playerDied()
                }
            }
        }
    }

    private func checkFlagCollision() {
        let playerRect = CGRect(x: playerX, y: playerY, width: playerSize, height: playerSize)

        if playerRect.intersects(flagPosition) {
            isWin = true
            score += 1000
            gameLoopTimer?.invalidate()
        }
    }

    private func playerDied() {
        lives -= 1
        if lives <= 0 {
            isGameOver = true
            gameLoopTimer?.invalidate()
        } else {
            // 重置位置
            playerX = 50
            playerY = groundY - playerSize
            velocityY = 0
        }
    }

    func jump() {
        guard !isJumping && !isGameOver && !isWin else { return }
        velocityY = jumpForce
        isJumping = true
    }

    func moveLeft() {
        direction = .left
    }

    func moveRight() {
        direction = .right
    }

    func stopMoving() {
        direction = .none
    }
}
