//
//  SnakeViewModel.swift
//  MyFirstApp
//
//  Snake Game ViewModel
//

import SwiftUI
import Combine

// MARK: - Direction
enum SnakeDirection {
    case up
    case down
    case left
    case right
}

// MARK: - Snake Game State
enum SnakeGameState {
    case playing
    case paused
    case gameOver
}

// MARK: - Snake ViewModel
class SnakeViewModel: ObservableObject {
    // Grid: 20x20
    let gridSize = 20

    @Published var snake: [[Int]] = []
    @Published var food: (x: Int, y: Int) = (0, 0)
    @Published var direction: SnakeDirection = .right
    @Published var nextDirection: SnakeDirection = .right
    @Published var score: Int = 0
    @Published var gameState: SnakeGameState = .playing
    @Published var isPaused: Bool = false
    @Published var speed: Double = 0.3

    private var timer: Timer?

    init() {
        resetGame()
    }

    func resetGame() {
        // Initialize snake in the middle
        snake = [[10, 10], [10, 11], [10, 12]]
        direction = .right
        nextDirection = .right
        score = 0
        gameState = .playing
        isPaused = false
        speed = 0.3

        spawnFood()
        startTimer()
    }

    func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: speed, repeats: true) { [weak self] _ in
            self?.moveSnake()
        }
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    func pauseGame() {
        if gameState == .playing {
            isPaused = true
            stopTimer()
        }
    }

    func resumeGame() {
        if isPaused {
            isPaused = false
            startTimer()
        }
    }

    func spawnFood() {
        var validPosition = false
        while !validPosition {
            let x = Int.random(in: 0..<gridSize)
            let y = Int.random(in: 0..<gridSize)

            validPosition = true
            for segment in snake {
                if segment[0] == x && segment[1] == y {
                    validPosition = false
                    break
                }
            }

            if validPosition {
                food = (x, y)
            }
        }
    }

    func moveSnake() {
        guard gameState == .playing, !isPaused else { return }

        // Update direction
        direction = nextDirection

        // Calculate new head position
        var newHead = [snake[0][0], snake[0][1]]

        switch direction {
        case .up:
            newHead[1] -= 1
        case .down:
            newHead[1] += 1
        case .left:
            newHead[0] -= 1
        case .right:
            newHead[0] += 1
        }

        // Check collision with walls
        if newHead[0] < 0 || newHead[0] >= gridSize || newHead[1] < 0 || newHead[1] >= gridSize {
            gameState = .gameOver
            stopTimer()
            return
        }

        // Check collision with self
        for segment in snake {
            if segment[0] == newHead[0] && segment[1] == newHead[1] {
                gameState = .gameOver
                stopTimer()
                return
            }
        }

        // Add new head
        snake.insert(newHead, at: 0)

        // Check food collision
        if newHead[0] == food.x && newHead[1] == food.y {
            score += 10
            spawnFood()

            // Increase speed slightly
            if speed > 0.1 {
                speed -= 0.005
                startTimer()
            }
        } else {
            // Remove tail
            snake.removeLast()
        }
    }

    func changeDirection(_ newDirection: SnakeDirection) {
        // Prevent reversing
        switch (direction, newDirection) {
        case (.up, .down), (.down, .up), (.left, .right), (.right, .left):
            return
        default:
            nextDirection = newDirection
        }
    }

    func getCellColor(x: Int, y: Int) -> Color {
        // Check if it's food
        if x == food.x && y == food.y {
            return Color.red
        }

        // Check if it's snake head
        if snake[0][0] == x && snake[0][1] == y {
            return Color.green
        }

        // Check if it's snake body
        for (index, segment) in snake.enumerated() {
            if index > 0 && segment[0] == x && segment[1] == y {
                return Color(red: 0.2, green: 0.7, blue: 0.2)
            }
        }

        return Color.emptyCellColor
    }
}
