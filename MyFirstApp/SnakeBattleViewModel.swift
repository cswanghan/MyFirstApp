//
//  SnakeBattleViewModel.swift
//  MyFirstApp
//
//  Snake Battle Game ViewModel
//

import SwiftUI
import Combine

class SnakeBattleViewModel: ObservableObject {
    @Published var playerSnake: [SnakeSegment] = []
    @Published var enemySnakes: [EnemySnake] = []
    @Published var food: [Food] = []
    @Published var score: Int = 0
    @Published var gameOver: Bool = false
    @Published var isPlaying: Bool = false
    @Published var gridSize: Int = 20
    @Published var cellSize: CGFloat = 15

    private var timer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500

    private var playerDirection: Direction = .right
    private var lastMoveTime: Date = Date()
    private let moveInterval: TimeInterval = 0.15

    enum Direction {
        case up, down, left, right

        var offset: CGPoint {
            switch self {
            case .up: return CGPoint(x: 0, y: -1)
            case .down: return CGPoint(x: 0, y: 1)
            case .left: return CGPoint(x: -1, y: 0)
            case .right: return CGPoint(x: 1, y: 0)
            }
        }
    }

    struct SnakeSegment: Identifiable {
        let id: Int
        var x: Int
        var y: Int
    }

    struct EnemySnake: Identifiable {
        let id: Int
        var segments: [SnakeSegment]
        var direction: Direction
        var color: Color
    }

    struct Food: Identifiable {
        let id: Int
        var x: Int
        var y: Int
        var value: Int
    }

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        cellSize = min(width, height) / CGFloat(gridSize)
    }

    func resetGame() {
        score = 0
        gameOver = false
        isPlaying = false

        // Initialize player snake
        playerSnake = [
            SnakeSegment(id: 0, x: 5, y: 10),
            SnakeSegment(id: 1, x: 4, y: 10),
            SnakeSegment(id: 2, x: 3, y: 10)
        ]
        playerDirection = .right

        // Initialize enemy snakes
        enemySnakes = [
            EnemySnake(
                id: 0,
                segments: [
                    SnakeSegment(id: 100, x: 15, y: 5),
                    SnakeSegment(id: 101, x: 14, y: 5)
                ],
                direction: .right,
                color: .red
            ),
            EnemySnake(
                id: 1,
                segments: [
                    SnakeSegment(id: 200, x: 15, y: 15),
                    SnakeSegment(id: 201, x: 14, y: 15)
                ],
                direction: .right,
                color: .purple
            )
        ]

        // Initialize food
        food.removeAll()
        for _ in 0..<5 {
            spawnFood()
        }

        stopTimer()
    }

    func startGame() {
        guard !isPlaying else { return }
        isPlaying = true
        startTimer()
    }

    func changeDirection(_ newDirection: Direction) {
        // Prevent 180 degree turns
        switch (playerDirection, newDirection) {
        case (.up, .down), (.down, .up), (.left, .right), (.right, .left):
            return
        default:
            playerDirection = newDirection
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
        guard isPlaying else { return }

        let now = Date()
        guard now.timeIntervalSince(lastMoveTime) >= moveInterval else { return }
        lastMoveTime = now

        movePlayer()
        moveEnemies()
        checkCollisions()
    }

    private func movePlayer() {
        guard let head = playerSnake.first else { return }

        let newX = head.x + Int(playerDirection.offset.x)
        let newY = head.y + Int(playerDirection.offset.y)

        // Check wall collision
        if newX < 0 || newX >= gridSize || newY < 0 || newY >= gridSize {
            gameOver = true
            stopTimer()
            return
        }

        // Check self collision
        for segment in playerSnake {
            if segment.x == newX && segment.y == newY {
                gameOver = true
                stopTimer()
                return
            }
        }

        // Check enemy collision
        for enemy in enemySnakes {
            for segment in enemy.segments {
                if segment.x == newX && segment.y == newY {
                    gameOver = true
                    stopTimer()
                    return
                }
            }
        }

        // Add new head
        playerSnake.insert(SnakeSegment(id: Int(Date().timeIntervalSince1970 * 1000), x: newX, y: newY), at: 0)

        // Check food collision
        var ateFood = false
        for (index, f) in food.enumerated() {
            if f.x == newX && f.y == newY {
                ateFood = true
                score += f.value
                food.remove(at: index)
                spawnFood()
                break
            }
        }

        // Remove tail if didn't eat
        if !ateFood {
            playerSnake.removeLast()
        }
    }

    private func moveEnemies() {
        for i in 0..<enemySnakes.count {
            var enemy = enemySnakes[i]

            // Simple AI: move toward food or random
            var newDirection = enemy.direction

            if let head = enemy.segments.first {
                // Check if next move is safe
                let nextX = head.x + Int(newDirection.offset.x)
                let nextY = head.y + Int(newDirection.offset.y)

                if nextX < 0 || nextX >= gridSize || nextY < 0 || nextY >= gridSize ||
                   isPositionOccupiedByPlayer(nextX, nextY) {
                    // Change direction
                    let directions: [Direction] = [.up, .down, .left, .right]
                    newDirection = directions.randomElement()!
                }
            }

            enemy.direction = newDirection

            guard let head = enemy.segments.first else { continue }

            let newX = head.x + Int(newDirection.offset.x)
            let newY = head.y + Int(newDirection.offset.y)

            // Don't move if blocked
            if newX >= 0 && newX < gridSize && newY >= 0 && newY < gridSize &&
               !isPositionOccupiedByPlayer(newX, newY) {
                enemy.segments.insert(SnakeSegment(id: Int(Date().timeIntervalSince1970 * 1000) + i, x: newX, y: newY), at: 0)
                enemy.segments.removeLast()
            }

            enemySnakes[i] = enemy
        }
    }

    private func isPositionOccupiedByPlayer(_ x: Int, _ y: Int) -> Bool {
        for segment in playerSnake {
            if segment.x == x && segment.y == y {
                return true
            }
        }
        return false
    }

    private func spawnFood() {
        var x: Int
        var y: Int

        repeat {
            x = Int.random(in: 0..<gridSize)
            y = Int.random(in: 0..<gridSize)
        } while isPositionOccupied(x, y)

        let values = [1, 2, 3, 5]
        food.append(Food(
            id: Int(Date().timeIntervalSince1970 * 1000),
            x: x,
            y: y,
            value: values.randomElement()!
        ))
    }

    private func isPositionOccupied(_ x: Int, _ y: Int) -> Bool {
        // Check player
        for segment in playerSnake {
            if segment.x == x && segment.y == y { return true }
        }

        // Check enemies
        for enemy in enemySnakes {
            for segment in enemy.segments {
                if segment.x == x && segment.y == y { return true }
            }
        }

        // Check food
        for f in food {
            if f.x == x && f.y == y { return true }
        }

        return false
    }

    private func checkCollisions() {
        // Check if player head hits enemy
        guard let head = playerSnake.first else { return }

        for enemy in enemySnakes {
            for segment in enemy.segments {
                if head.x == segment.x && head.y == segment.y {
                    gameOver = true
                    stopTimer()
                    return
                }
            }
        }
    }
}
