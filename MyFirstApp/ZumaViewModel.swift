//
//  ZumaViewModel.swift
//  MyFirstApp
//
//  Zuma Game ViewModel
//

import SwiftUI
import Combine

class ZumaViewModel: ObservableObject {
    @Published var balls: [Ball] = []
    @Published var shooterAngle: Double = 0
    @Published var currentBallColor: BallColor = .red
    @Published var nextBallColor: BallColor = .blue
    @Published var score: Int = 0
    @Published var lives: Int = 3
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false
    @Published var chainCount: Int = 0
    @Published var spiralPath: [CGPoint] = []

    private var timer: Timer?
    private var gameWidth: CGFloat = 300
    private let gameHeight: CGFloat = 500
    private let ballRadius: CGFloat = 12
    private var shooterPosition: CGPoint = CGPoint(x: 150, y: 450)
    private var pathProgress: CGFloat = 0
    private let pathSpeed: CGFloat = 0.5

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        shooterPosition = CGPoint(x: width / 2, y: height - 50)
        generateSpiralPath()
    }

    private func generateSpiralPath() {
        spiralPath = []
        let centerX = gameWidth / 2
        let centerY = gameHeight / 3
        let turns = 2.5
        let maxRadius: CGFloat = 120

        for i in 0..<500 {
            let t = CGFloat(i) / 500.0
            let angle = t * turns * 2 * .pi
            let radius = maxRadius * t
            let x = centerX + radius * cos(angle)
            let y = centerY + radius * sin(angle) * 0.6
            spiralPath.append(CGPoint(x: x, y: y))
        }
    }

    func startNewGame() {
        score = 0
        lives = 3
        isGameOver = false
        gameStarted = false
        balls.removeAll()
        chainCount = 0
        pathProgress = 0
        currentBallColor = BallColor.allCases.randomElement()!
        nextBallColor = BallColor.allCases.randomElement()!
        stopTimers()
    }

    func startGame() {
        guard !gameStarted else { return }
        gameStarted = true
        spawnInitialBalls()
        startTimers()
    }

    private func spawnInitialBalls() {
        for i in 0..<30 {
            let index = min(i, spiralPath.count - 1)
            let position = spiralPath[index]
            let color = BallColor.allCases[i % BallColor.allCases.count]
            balls.append(Ball(
                id: Date().timeIntervalSince1970 + Double(i),
                position: position,
                color: color,
                pathIndex: index
            ))
        }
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

        // Move balls along path
        pathProgress += pathSpeed
        if pathProgress >= 1 {
            pathProgress = 0
            // Add new ball at start
            if spiralPath.count > 0 {
                let color = BallColor.allCases.randomElement()!
                balls.append(Ball(
                    id: Date().timeIntervalSince1970,
                    position: spiralPath[0],
                    color: color,
                    pathIndex: 0
                ))
            }
        }

        // Update ball positions
        for i in 0..<balls.count {
            let newIndex = balls[i].pathIndex + Int(pathProgress)
            if newIndex < spiralPath.count {
                balls[i].position = spiralPath[newIndex]
                balls[i].pathIndex = newIndex
            }
        }

        // Check if balls reached the end (skull)
        if let firstBall = balls.first, firstBall.pathIndex > spiralPath.count - 20 {
            lives -= 1
            balls.removeFirst()
            if lives <= 0 {
                isGameOver = true
                stopTimers()
            }
        }
    }

    func shootBall(at targetPoint: CGPoint) {
        guard gameStarted else { return }

        let dx = targetPoint.x - shooterPosition.x
        let dy = targetPoint.y - shooterPosition.y
        let angle = atan2(dy, dx)

        let velocity = CGPoint(
            x: cos(angle) * 15,
            y: sin(angle) * 15
        )

        let shotBall = Ball(
            id: Date().timeIntervalSince1970,
            position: shooterPosition,
            color: currentBallColor,
            pathIndex: -1,
            velocity: velocity,
            isShot: true
        )

        balls.append(shotBall)

        // Swap colors
        let temp = currentBallColor
        currentBallColor = nextBallColor
        nextBallColor = temp
    }

    func updateShotBalls() {
        var indicesToRemove: [Double] = []

        for i in 0..<balls.count {
            guard balls[i].isShot else { continue }

            balls[i].position.x += balls[i].velocity?.x ?? 0
            balls[i].position.y += balls[i].velocity?.y ?? 0

            // Check collision with path balls
            for j in 0..<balls.count {
                guard !balls[j].isShot else { continue }

                let dx = balls[i].position.x - balls[j].position.x
                let dy = balls[i].position.y - balls[j].position.y
                let distance = sqrt(dx * dx + dy * dy)

                if distance < ballRadius * 2 {
                    // Collision! Insert ball into chain
                    indicesToRemove.append(balls[i].id)
                    insertBallIntoChain(shotBall: balls[i], targetBall: balls[j])
                    break
                }
            }

            // Check out of bounds
            if balls[i].position.x < 0 || balls[i].position.x > gameWidth ||
               balls[i].position.y < 0 || balls[i].position.y > gameHeight {
                indicesToRemove.append(balls[i].id)
            }
        }

        balls.removeAll { indicesToRemove.contains($0.id) }
    }

    private func insertBallIntoChain(shotBall: Ball, targetBall: Ball) {
        // Find the target ball index
        guard let targetIndex = balls.firstIndex(where: { $0.id == targetBall.id }) else { return }

        // Find insertion position on the path
        let insertIndex = targetBall.pathIndex

        // Remove balls of same color in a row (check both directions)
        checkAndRemoveMatches(from: targetIndex)
    }

    private func checkAndRemoveMatches(from index: Int) {
        guard index >= 0 && index < balls.count else { return }

        let color = balls[index].color
        var matchIndices: [Int] = [index]

        // Check forward
        for i in (index + 1)..<balls.count {
            if balls[i].color == color && !balls[i].isShot {
                matchIndices.append(i)
            } else {
                break
            }
        }

        // Check backward
        for i in stride(from: index - 1, through: 0, by: -1) {
            if balls[i].color == color && !balls[i].isShot {
                matchIndices.append(i)
            } else {
                break
            }
        }

        // If 3 or more in a row, remove them
        if matchIndices.count >= 3 {
            chainCount += 1
            let points = matchIndices.count * 10 * chainCount
            score += points

            // Remove matched balls
            let idsToRemove = matchIndices.map { balls[$0].id }
            balls.removeAll { idsToRemove.contains($0.id) }

            // Check for chain reaction after a delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.checkChainReaction()
            }
        } else {
            chainCount = 0
        }
    }

    private func checkChainReaction() {
        // After balls are removed, check if new matches form
        var matchFound = false

        for i in 0..<balls.count {
            let color = balls[i].color
            var matchCount = 1

            for j in (i + 1)..<balls.count {
                if balls[j].color == color && !balls[j].isShot {
                    matchCount += 1
                } else {
                    break
                }
            }

            if matchCount >= 3 {
                matchFound = true
                chainCount += 1
                let points = matchCount * 10 * chainCount
                score += points

                // Remove matched balls
                var idsToRemove: [Double] = []
                for j in i..<(i + matchCount) {
                    idsToRemove.append(balls[j].id)
                }
                balls.removeAll { idsToRemove.contains($0.id) }
                break
            }
        }

        if matchFound {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.checkChainReaction()
            }
        } else {
            chainCount = 0
        }
    }

    func updateShooterAngle(to targetPoint: CGPoint) {
        let dx = targetPoint.x - shooterPosition.x
        let dy = targetPoint.y - shooterPosition.y
        shooterAngle = atan2(dy, dx) * 180 / .pi
    }

    func stopGame() {
        stopTimers()
    }
}

struct Ball: Identifiable {
    let id: Double
    var position: CGPoint
    let color: BallColor
    var pathIndex: Int
    var velocity: CGPoint?
    var isShot: Bool = false
}

enum BallColor: CaseIterable {
    case red
    case blue
    case green
    case yellow
    case purple

    var uiColor: Color {
        switch self {
        case .red: return Color(red: 1.0, green: 0.3, blue: 0.3)
        case .blue: return Color(red: 0.3, green: 0.5, blue: 1.0)
        case .green: return Color(red: 0.3, green: 0.9, blue: 0.3)
        case .yellow: return Color(red: 1.0, green: 0.9, blue: 0.2)
        case .purple: return Color(red: 0.7, green: 0.3, blue: 0.9)
        }
    }
}
