//
//  RacingViewModel.swift
//  MyFirstApp
//
//  Racing Game ViewModel
//

import SwiftUI
import Combine

class RacingViewModel: ObservableObject {
    @Published var playerX: CGFloat = 0
    @Published var obstacles: [Obstacle] = []
    @Published var score: Int = 0
    @Published var lives: Int = 3
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false
    @Published var distance: Int = 0
    @Published var speed: Double = 5.0
    @Published var roadLines: [RoadLine] = []

    // Aliases for compatibility
    var gameOver: Bool { isGameOver }
    var speedLevel: Int { Int(speed / 2) }
    var roadOffset: Double { Double(distance) }
    var playerOffsetX: CGFloat { playerX }

    func resetGame() {
        startNewGame()
    }

    func updatePlayerPosition(_ x: CGFloat, roadWidth: CGFloat) {
        movePlayer(to: x)
    }

    private var timer: Timer?
    private var gameWidth: CGFloat = 300
    private var gameHeight: CGFloat = 500
    private let carWidth: CGFloat = 40
    private let carHeight: CGFloat = 60
    private let laneCount: Int = 3
    private var laneWidth: CGFloat = 100

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        laneWidth = width / CGFloat(laneCount)
        playerX = width / 2
    }

    func startNewGame() {
        score = 0
        lives = 3
        distance = 0
        speed = 5.0
        isGameOver = false
        gameStarted = false
        obstacles.removeAll()
        roadLines.removeAll()
        playerX = gameWidth / 2
        stopTimers()
    }

    func startGame() {
        guard !gameStarted else { return }
        gameStarted = true
        startTimers()
    }

    func movePlayer(to x: CGFloat) {
        playerX = min(max(x, carWidth / 2), gameWidth - carWidth / 2)
    }

    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            self.updateGame()
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
    }

    private func updateGame() {
        guard gameStarted else { return }

        // Update distance
        distance += Int(speed)

        // Increase speed over time
        if distance % 500 == 0 {
            speed += 0.5
        }

        // Spawn obstacles
        if Int.random(in: 0..<60) == 0 {
            spawnObstacle()
        }

        // Move obstacles
        for i in 0..<obstacles.count {
            obstacles[i].y += speed
        }

        // Update road lines
        updateRoadLines()

        // Check collisions
        checkCollisions()

        // Remove off-screen obstacles
        obstacles.removeAll { $0.y > gameHeight + 50 }

        // Update score
        score = distance / 10
    }

    private func spawnObstacle() {
        let lane = Int.random(in: 0..<laneCount)
        let x = CGFloat(lane) * laneWidth + laneWidth / 2

        let types: [ObstacleType] = [.car, .truck, .barrier]
        let type = types.randomElement()!

        obstacles.append(Obstacle(
            id: Date().timeIntervalSince1970,
            x: x,
            y: -50,
            type: type
        ))
    }

    private func updateRoadLines() {
        // Add new road lines
        if roadLines.isEmpty || roadLines.last!.y > 50 {
            roadLines.append(RoadLine(
                id: Date().timeIntervalSince1970,
                y: -30
            ))
        }

        // Move road lines
        for i in 0..<roadLines.count {
            roadLines[i].y += speed
        }

        // Remove off-screen road lines
        roadLines.removeAll { $0.y > gameHeight + 30 }
    }

    private func checkCollisions() {
        let playerRect = CGRect(
            x: playerX - carWidth / 2,
            y: gameHeight - carHeight - 20,
            width: carWidth,
            height: carHeight
        )

        for obstacle in obstacles {
            let obstacleWidth: CGFloat = obstacle.type == .truck ? 50 : 35
            let obstacleHeight: CGFloat = obstacle.type == .truck ? 80 : 40

            let obstacleRect = CGRect(
                x: obstacle.x - obstacleWidth / 2,
                y: obstacle.y,
                width: obstacleWidth,
                height: obstacleHeight
            )

            if playerRect.intersects(obstacleRect) {
                lives -= 1

                // Remove the collided obstacle
                if let index = obstacles.firstIndex(where: { $0.id == obstacle.id }) {
                    obstacles.remove(at: index)
                }

                if lives <= 0 {
                    isGameOver = true
                    stopTimers()
                }
                break
            }
        }
    }

    func stopGame() {
        stopTimers()
    }
}

struct Obstacle: Identifiable {
    let id: Double
    var x: CGFloat
    var y: CGFloat
    let type: ObstacleType
}

enum ObstacleType {
    case car
    case truck
    case barrier

    var icon: String {
        switch self {
        case .car: return "car.fill"
        case .truck: return "bus.fill"
        case .barrier: return "exclamationmark.triangle.fill"
        }
    }

    var color: Color {
        switch self {
        case .car: return .red
        case .truck: return .orange
        case .barrier: return .yellow
        }
    }
}

struct RoadLine: Identifiable {
    let id: Double
    var y: CGFloat
}
