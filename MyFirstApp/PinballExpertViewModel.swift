//
//  PinballExpertViewModel.swift
//  MyFirstApp
//
//  Pinball Expert Game ViewModel
//

import SwiftUI
import Combine

class PinballExpertViewModel: ObservableObject {
    @Published var ballPosition: CGPoint = CGPoint(x: 0, y: 0)
    @Published var ballVelocity: CGPoint = CGPoint(x: 0, y: 0)
    @Published var flippers: [ExpertFlipper] = []
    @Published var bumpers: [ExpertBumper] = []
    @Published var score: Int = 0
    @Published var lives: Int = 3
    @Published var level: Int = 1
    @Published var isGameRunning: Bool = false
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false

    private var timer: Timer?
    private let ballRadius: CGFloat = 9
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500
    private var leftFlipperX: CGFloat = 0
    private var rightFlipperX: CGFloat = 0

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        leftFlipperX = width * 0.28
        rightFlipperX = width * 0.72
        setupGameElements()
    }

    func startNewGame() {
        score = 0
        lives = 3
        level = 1
        isGameOver = false
        isGameRunning = false
        gameStarted = false

        setupGameElements()
        resetBall()
        stopTimer()
    }

    private func setupGameElements() {
        // Setup flippers - more responsive positioning
        flippers = [
            ExpertFlipper(id: 0, x: leftFlipperX, y: gameHeight - 50, isLeft: true, isUp: false),
            ExpertFlipper(id: 1, x: rightFlipperX, y: gameHeight - 50, isLeft: false, isUp: false)
        ]

        // Setup bumpers - more interesting layout
        bumpers = [
            ExpertBumper(id: 0, x: gameWidth / 2, y: 120, radius: 28, points: 100, color: .red),
            ExpertBumper(id: 1, x: gameWidth / 3, y: 200, radius: 22, points: 50, color: .blue),
            ExpertBumper(id: 2, x: gameWidth * 2 / 3, y: 200, radius: 22, points: 50, color: .blue),
            ExpertBumper(id: 3, x: gameWidth / 4, y: 280, radius: 18, points: 30, color: .green),
            ExpertBumper(id: 4, x: gameWidth * 3 / 4, y: 280, radius: 18, points: 30, color: .green),
            ExpertBumper(id: 5, x: gameWidth / 2, y: 350, radius: 20, points: 40, color: .purple)
        ]
    }

    private func resetBall() {
        ballPosition = CGPoint(x: gameWidth - 25, y: gameHeight - 35)
        ballVelocity = CGPoint(x: -3, y: -5)
    }

    func startBall() {
        guard !isGameRunning else { return }

        gameStarted = true
        isGameRunning = true
        startTimer()
    }

    func flipLeft() {
        if let index = flippers.firstIndex(where: { $0.isLeft }) {
            flippers[index].isUp = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                self.flippers[index].isUp = false
            }
        }
    }

    func flipRight() {
        if let index = flippers.firstIndex(where: { !$0.isLeft }) {
            flippers[index].isUp = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                self.flippers[index].isUp = false
            }
        }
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

        // Apply gravity
        ballVelocity.y += 0.25

        // Update position
        ballPosition.x += ballVelocity.x
        ballPosition.y += ballVelocity.y

        // Wall collisions
        if ballPosition.x - ballRadius < 10 {
            ballPosition.x = 10 + ballRadius
            ballVelocity.x = abs(ballVelocity.x) * 0.8
        }
        if ballPosition.x + ballRadius > gameWidth - 10 {
            ballPosition.x = gameWidth - 10 - ballRadius
            ballVelocity.x = -abs(ballVelocity.x) * 0.8
        }
        if ballPosition.y - ballRadius < 30 {
            ballPosition.y = 30 + ballRadius
            ballVelocity.y = abs(ballVelocity.y) * 0.8
        }

        // Top boundary check
        if ballPosition.y - ballRadius < 30 {
            ballPosition.y = 30 + ballRadius
            ballVelocity.y = abs(ballVelocity.y)
        }

        // Bottom - lose life
        if ballPosition.y > gameHeight + 20 {
            loseLife()
        }

        // Bumper collisions
        for bumper in bumpers {
            let dx = ballPosition.x - bumper.x
            let dy = ballPosition.y - bumper.y
            let distance = sqrt(dx * dx + dy * dy)

            if distance < ballRadius + bumper.radius {
                // Bounce off bumper
                let angle = atan2(dy, dx)
                let speed = sqrt(ballVelocity.x * ballVelocity.x + ballVelocity.y * ballVelocity.y)
                ballVelocity.x = cos(angle) * speed * 1.2
                ballVelocity.y = sin(angle) * speed * 1.2
                score += bumper.points

                // Level up every 500 points
                let newLevel = score / 500 + 1
                if newLevel > level {
                    level = newLevel
                }
                break
            }
        }

        // Flipper collisions
        for flipper in flippers {
            let flipperTop = flipper.y - 7
            let flipperBottom = flipper.y + 7

            if ballPosition.y + ballRadius > flipperTop &&
               ballPosition.y - ballRadius < flipperBottom &&
               ballPosition.x > flipper.x - 40 &&
               ballPosition.x < flipper.x + 40 {

                // Check if flipper is moving up
                if flipper.isUp {
                    ballVelocity.y = -abs(ballVelocity.y) - 8
                    ballVelocity.x += flipper.isLeft ? -3 : 3
                    score += 10
                } else {
                    ballVelocity.y = -abs(ballVelocity.y) * 0.5
                    ballPosition.y = flipperTop - ballRadius - 1
                }
            }
        }

        // Clamp ball position
        ballPosition.x = max(ballRadius + 10, min(gameWidth - 10 - ballRadius, ballPosition.x))
        ballPosition.y = max(ballRadius + 30, ballPosition.y)
    }

    private func loseLife() {
        lives -= 1

        if lives <= 0 {
            isGameOver = true
            isGameRunning = false
            stopTimer()
        } else {
            // Reset ball position
            ballPosition = CGPoint(x: gameWidth - 25, y: gameHeight - 35)
            ballVelocity = CGPoint(x: -3, y: -5)
        }
    }
}

// MARK: - Models

struct ExpertFlipper: Identifiable {
    let id: Int
    var x: CGFloat
    var y: CGFloat
    var isLeft: Bool
    var isUp: Bool
}

struct ExpertBumper: Identifiable {
    let id: Int
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat
    let points: Int
    let color: Color
}
