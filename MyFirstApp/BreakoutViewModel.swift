//
//  BreakoutViewModel.swift
//  MyFirstApp
//
//  Breakout Game ViewModel
//

import SwiftUI
import Combine

class BreakoutViewModel: ObservableObject {
    @Published var paddleX: CGFloat = 0
    @Published var ballPosition: CGPoint = CGPoint(x: 0, y: 0)
    @Published var ballVelocity: CGPoint = CGPoint(x: 0, y: 0)
    @Published var bricks: [Brick] = []
    @Published var score: Int = 0
    @Published var lives: Int = 3
    @Published var isGameRunning: Bool = false
    @Published var isGameOver: Bool = false
    @Published var isGameWon: Bool = false
    @Published var gameStarted: Bool = false

    private var timer: Timer?
    private let paddleWidth: CGFloat = 100
    private let paddleHeight: CGFloat = 16
    private let ballRadius: CGFloat = 8
    private let brickRows = 5
    private let brickCols = 8
    private let brickHeight: CGFloat = 20
    private var brickWidth: CGFloat = 40
    private var gameWidth: CGFloat = 320
    private var gameHeight: CGFloat = 480

    var paddleY: CGFloat {
        gameHeight - 50
    }

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        brickWidth = (width - 20) / CGFloat(brickCols)
        resetBall()
    }

    func startNewGame() {
        score = 0
        lives = 3
        isGameOver = false
        isGameWon = false
        isGameRunning = false
        gameStarted = false

        createBricks()
        resetBall()
        stopTimer()
    }

    private func createBricks() {
        bricks.removeAll()
        let colors: [Color] = [.red, .orange, .yellow, .green, .blue]

        for row in 0..<brickRows {
            for col in 0..<brickCols {
                bricks.append(Brick(
                    id: row * brickCols + col,
                    x: 10 + CGFloat(col) * brickWidth,
                    y: 60 + CGFloat(row) * (brickHeight + 4),
                    width: brickWidth - 2,
                    height: brickHeight,
                    color: colors[row],
                    isActive: true
                ))
            }
        }
    }

    private func resetBall() {
        ballPosition = CGPoint(x: gameWidth / 2, y: paddleY - ballRadius - 5)
        ballVelocity = CGPoint(x: 0, y: 0)
    }

    func startBall() {
        guard !isGameRunning else { return }

        gameStarted = true
        isGameRunning = true
        ballVelocity = CGPoint(x: CGFloat.random(in: -3...3), y: -5)
        startTimer()
    }

    func movePaddle(to x: CGFloat) {
        paddleX = min(max(x, paddleWidth / 2), gameWidth - paddleWidth / 2)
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
        guard isGameRunning else { return }

        // Move ball
        ballPosition.x += ballVelocity.x
        ballPosition.y += ballVelocity.y

        // Wall collisions
        if ballPosition.x - ballRadius <= 0 || ballPosition.x + ballRadius >= gameWidth {
            ballVelocity.x = -ballVelocity.x
            ballPosition.x = ballPosition.x - ballRadius <= 0 ? ballRadius : gameWidth - ballRadius
        }

        if ballPosition.y - ballRadius <= 0 {
            ballVelocity.y = -ballVelocity.y
            ballPosition.y = ballRadius
        }

        // Paddle collision
        if ballPosition.y + ballRadius >= paddleY &&
           ballPosition.y - ballRadius <= paddleY + paddleHeight &&
           ballPosition.x >= paddleX - paddleWidth / 2 &&
           ballPosition.x <= paddleX + paddleWidth / 2 {
            ballVelocity.y = -abs(ballVelocity.y)
            // Add angle based on where it hit the paddle
            let hitPos = (ballPosition.x - paddleX) / (paddleWidth / 2)
            ballVelocity.x = hitPos * 5
        }

        // Bottom - lose life
        if ballPosition.y + ballRadius >= gameHeight {
            lives -= 1
            if lives <= 0 {
                isGameOver = true
                isGameRunning = false
                stopTimer()
            } else {
                resetBall()
                isGameRunning = false
            }
        }

        // Brick collisions
        for i in 0..<bricks.count {
            if bricks[i].isActive {
                let brick = bricks[i]
                if ballPosition.x + ballRadius >= brick.x &&
                   ballPosition.x - ballRadius <= brick.x + brick.width &&
                   ballPosition.y + ballRadius >= brick.y &&
                   ballPosition.y - ballRadius <= brick.y + brick.height {

                    bricks[i].isActive = false
                    score += 10

                    // Determine bounce direction
                    let overlapLeft = ballPosition.x + ballRadius - brick.x
                    let overlapRight = brick.x + brick.width - (ballPosition.x - ballRadius)
                    let overlapTop = ballPosition.y + ballRadius - brick.y
                    let overlapBottom = brick.y + brick.height - (ballPosition.y - ballRadius)

                    let minOverlapX = min(overlapLeft, overlapRight)
                    let minOverlapY = min(overlapTop, overlapBottom)

                    if minOverlapX < minOverlapY {
                        ballVelocity.x = -ballVelocity.x
                    } else {
                        ballVelocity.y = -ballVelocity.y
                    }

                    break
                }
            }
        }

        // Check win
        if bricks.allSatisfy({ !$0.isActive }) {
            isGameWon = true
            isGameRunning = false
            stopTimer()
        }
    }
}

struct Brick: Identifiable {
    let id: Int
    let x: CGFloat
    let y: CGFloat
    let width: CGFloat
    let height: CGFloat
    let color: Color
    var isActive: Bool
}
