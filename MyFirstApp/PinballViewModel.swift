//
//  PinballViewModel.swift
//  MyFirstApp
//
//  Pinball Game ViewModel
//

import SwiftUI
import Combine

class PinballViewModel: ObservableObject {
    @Published var ballPosition: CGPoint = CGPoint(x: 0, y: 0)
    @Published var ballVelocity: CGPoint = CGPoint(x: 0, y: 0)
    @Published var flippers: [Flipper] = []
    @Published var bumpers: [Bumper] = []
    @Published var walls: [Wall] = []
    @Published var score: Int = 0
    @Published var isGameRunning: Bool = false
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false

    private var timer: Timer?
    private let ballRadius: CGFloat = 10
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500
    private var leftFlipperX: CGFloat = 0
    private var rightFlipperX: CGFloat = 0

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        leftFlipperX = width * 0.3
        rightFlipperX = width * 0.7
        setupGameElements()
    }

    func startNewGame() {
        score = 0
        isGameOver = false
        isGameRunning = false
        gameStarted = false

        setupGameElements()
        resetBall()
        stopTimer()
    }

    private func setupGameElements() {
        // Setup flippers
        flippers = [
            Flipper(id: 0, x: leftFlipperX, y: gameHeight - 60, isLeft: true, isUp: false),
            Flipper(id: 1, x: rightFlipperX, y: gameHeight - 60, isLeft: false, isUp: false)
        ]

        // Setup bumpers
        bumpers = [
            Bumper(id: 0, x: gameWidth / 2, y: 150, radius: 25, points: 50, color: .red),
            Bumper(id: 1, x: gameWidth / 3, y: 220, radius: 20, points: 30, color: .blue),
            Bumper(id: 2, x: gameWidth * 2 / 3, y: 220, radius: 20, points: 30, color: .blue),
            Bumper(id: 3, x: gameWidth / 4, y: 300, radius: 15, points: 20, color: .green),
            Bumper(id: 4, x: gameWidth * 3 / 4, y: 300, radius: 15, points: 20, color: .green)
        ]

        // Setup walls
        walls = [
            // Left wall
            Wall(x: 10, y: gameHeight / 2, width: 10, height: gameHeight - 100),
            // Right wall
            Wall(x: gameWidth - 10, y: gameHeight / 2, width: 10, height: gameHeight - 100),
            // Top wall
            Wall(x: gameWidth / 2, y: 20, width: gameWidth, height: 10),
            // Bottom (out)
            Wall(x: gameWidth / 2, y: gameHeight, width: gameWidth, height: 10)
        ]
    }

    private func resetBall() {
        ballPosition = CGPoint(x: gameWidth - 30, y: gameHeight - 40)
        ballVelocity = CGPoint(x: -2, y: -4)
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
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                self.flippers[index].isUp = false
            }
        }
    }

    func flipRight() {
        if let index = flippers.firstIndex(where: { !$0.isLeft }) {
            flippers[index].isUp = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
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
        ballVelocity.y += 0.3

        // Move ball
        ballPosition.x += ballVelocity.x
        ballPosition.y += ballVelocity.y

        // Wall collisions
        if ballPosition.x - ballRadius <= 10 {
            ballVelocity.x = abs(ballVelocity.x) * 0.9
            ballPosition.x = 10 + ballRadius
        }

        if ballPosition.x + ballRadius >= gameWidth - 10 {
            ballVelocity.x = -abs(ballVelocity.x) * 0.9
            ballPosition.x = gameWidth - 10 - ballRadius
        }

        if ballPosition.y - ballRadius <= 30 {
            ballVelocity.y = abs(ballVelocity.y) * 0.9
            ballPosition.y = 30 + ballRadius
        }

        // Bumper collisions
        for bumper in bumpers {
            let dx = ballPosition.x - bumper.x
            let dy = ballPosition.y - bumper.y
            let distance = sqrt(dx * dx + dy * dy)

            if distance < ballRadius + bumper.radius {
                // Bounce
                let angle = atan2(dy, dx)
                ballVelocity.x = cos(angle) * 10
                ballVelocity.y = sin(angle) * 10
                score += bumper.points
            }
        }

        // Flipper collisions
        for flipper in flippers {
            let flipperY: CGFloat = flipper.isUp ? flipper.y - 30 : flipper.y
            let flipperWidth: CGFloat = 60

            if ballPosition.y + ballRadius >= flipperY - 5 &&
               ballPosition.y - ballRadius <= flipperY + 5 &&
               ballPosition.x >= flipper.x - flipperWidth / 2 &&
               ballPosition.x <= flipper.x + flipperWidth / 2 {

                if flipper.isUp {
                    ballVelocity.y = -abs(ballVelocity.y) - 8
                    ballVelocity.x += flipper.isLeft ? 3 : -3
                } else {
                    ballVelocity.y = -abs(ballVelocity.y) * 0.8
                }
            }
        }

        // Bottom - lose ball
        if ballPosition.y - ballRadius >= gameHeight - 20 {
            isGameOver = true
            isGameRunning = false
            stopTimer()
        }
    }
}

struct Flipper: Identifiable {
    let id: Int
    let x: CGFloat
    let y: CGFloat
    let isLeft: Bool
    var isUp: Bool
}

struct Bumper: Identifiable {
    let id: Int
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat
    let points: Int
    let color: Color
}

struct Wall {
    let x: CGFloat
    let y: CGFloat
    let width: CGFloat
    let height: CGFloat
}
