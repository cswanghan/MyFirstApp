//
//  BubbleShooterViewModel.swift
//  MyFirstApp
//
//  Bubble Shooter Game ViewModel - 泡泡龙
//

import SwiftUI
import Combine

class BubbleShooterViewModel: ObservableObject {
    // Game state
    @Published var score: Int = 0
    @Published var level: Int = 1
    @Published var gameOver: Bool = false
    @Published var gameStarted: Bool = false

    // Bubble grid
    @Published var bubbles: [[Bubble]] = []
    @Published var currentBubble: Bubble? = nil
    @Published var nextBubble: Bubble? = nil

    // Shooter
    @Published var shooterAngle: Double = -90

    // Game settings
    let bubbleColors: [Color] = [.red, .blue, .green, .yellow, .purple, .orange]
    let gridColumns: Int = 8
    let gridRows: Int = 10
    var bubbleRadius: CGFloat = 20
    var gameWidth: CGFloat = 320
    var gameHeight: CGFloat = 500

    // Animation
    @Published var shootingBubble: Bubble? = nil
    @Published var shootingDirection: CGPoint = .zero

    // Falling bubbles
    @Published var fallingBubbles: [Bubble] = []

    init() {
        setupNewGame()
    }

    func setGameSize(width: CGFloat, height: CGFloat) {
        gameWidth = width
        gameHeight = height
        bubbleRadius = min(width / CGFloat(gridColumns) / 2, 25)
    }

    func startGame() {
        gameStarted = true
        setupNewGame()
    }

    func setupNewGame() {
        score = 0
        gameOver = false
        bubbles = []
        fallingBubbles = []

        // Initialize bubble grid
        for row in 0..<gridRows {
            bubbles.append([])
            for col in 0..<gridColumns {
                // Staggered rows
                let offset = row % 2 == 1 ? 1 : 0
                if col < gridColumns - (row % 2 == 1 ? 1 : 0) {
                    // First few rows have bubbles
                    if row < 5 {
                        let colorIndex = Int.random(in: 0..<bubbleColors.count)
                        let bubble = Bubble(
                            row: row,
                            col: col,
                            colorIndex: colorIndex,
                            x: 0,
                            y: 0
                        )
                        bubbles[row].append(bubble)
                    } else {
                        bubbles[row].append(Bubble(row: row, col: col, colorIndex: -1, x: 0, y: 0))
                    }
                }
            }
        }

        updateBubblePositions()
        spawnNewBubble()
        spawnNextBubble()
    }

    func updateBubblePositions() {
        let diameter = bubbleRadius * 2
        let horizontalSpacing = diameter
        let verticalSpacing = diameter * 0.866 // Hexagonal packing

        for row in 0..<bubbles.count {
            let offset = row % 2 == 1 ? bubbleRadius : 0
            for col in 0..<bubbles[row].count {
                let x = CGFloat(col) * horizontalSpacing + offset + bubbleRadius
                let y = CGFloat(row) * verticalSpacing + bubbleRadius
                bubbles[row][col].x = x
                bubbles[row][col].y = y
            }
        }
    }

    func spawnNewBubble() {
        let colorIndex = Int.random(in: 0..<bubbleColors.count)
        currentBubble = Bubble(
            row: -1,
            col: -1,
            colorIndex: colorIndex,
            x: gameWidth / 2,
            y: gameHeight - bubbleRadius - 10
        )
    }

    func spawnNextBubble() {
        let colorIndex = Int.random(in: 0..<bubbleColors.count)
        nextBubble = Bubble(
            row: -1,
            col: -1,
            colorIndex: colorIndex,
            x: gameWidth - 40,
            y: gameHeight - bubbleRadius - 10
        )
    }

    func shoot() {
        guard gameStarted, !gameOver, currentBubble != nil else { return }

        let radians = shooterAngle * .pi / 180
        shootingDirection = CGPoint(x: cos(radians), y: sin(radians))
        shootingBubble = currentBubble
        currentBubble = nil
    }

    func updateShootingBubble() {
        guard var bubble = shootingBubble else { return }

        let speed: CGFloat = 15
        bubble.x += shootingDirection.x * speed
        bubble.y += shootingDirection.y * speed

        // Wall collision
        if bubble.x <= bubbleRadius || bubble.x >= gameWidth - bubbleRadius {
            shootingDirection.x *= -1
            bubble.x = max(bubbleRadius, min(gameWidth - bubbleRadius, bubble.x))
        }

        // Ceiling collision
        if bubble.y <= bubbleRadius {
            snapBubbleToGrid(bubble)
            return
        }

        // Bubble collision
        for row in 0..<bubbles.count {
            for col in 0..<bubbles[row].count {
                let existing = bubbles[row][col]
                if existing.colorIndex >= 0 {
                    let dx = bubble.x - existing.x
                    let dy = bubble.y - existing.y
                    let distance = sqrt(dx * dx + dy * dy)
                    if distance < bubbleRadius * 2 - 5 {
                        snapBubbleToGrid(bubble)
                        return
                    }
                }
            }
        }

        shootingBubble = bubble
    }

    func snapBubbleToGrid(_ bubble: Bubble) {
        let diameter = bubbleRadius * 2
        let horizontalSpacing = diameter
        let verticalSpacing = diameter * 0.866

        // Find closest grid position
        var bestRow = 0
        var bestCol = 0
        var bestDistance: CGFloat = .infinity

        for row in 0..<gridRows {
            let offset = row % 2 == 1 ? bubbleRadius : 0
            for col in 0..<gridColumns {
                let x = CGFloat(col) * horizontalSpacing + offset + bubbleRadius
                let y = CGFloat(row) * verticalSpacing + bubbleRadius
                let dx = bubble.x - x
                let dy = bubble.y - y
                let distance = sqrt(dx * dx + dy * dy)

                // Check if position is empty
                let isEmpty = row >= bubbles.count || col >= bubbles[row].count ||
                    bubbles[row][col].colorIndex < 0

                if isEmpty && distance < bestDistance {
                    bestDistance = distance
                    bestRow = row
                    bestCol = col
                }
            }
        }

        // Add bubble to grid
        while bubbles.count <= bestRow {
            bubbles.append([])
        }
        while bubbles[bestRow].count <= bestCol {
            bubbles[bestRow].append(Bubble(row: bestRow, col: bestCol, colorIndex: -1, x: 0, y: 0))
        }

        let newBubble = Bubble(
            row: bestRow,
            col: bestCol,
            colorIndex: shootingBubble?.colorIndex ?? 0,
            x: 0,
            y: 0
        )
        bubbles[bestRow][bestCol] = newBubble

        updateBubblePositions()

        // Check for matches
        checkAndRemoveMatches()

        // Check for floating bubbles
        checkFloatingBubbles()

        // Check game over
        checkGameOver()

        // Reset shooting
        shootingBubble = nil
        spawnNewBubble()
        spawnNextBubble()
    }

    func checkAndRemoveMatches() {
        guard let bubble = shootingBubble else { return }

        var matchedBubbles: [Bubble] = []
        var visited = Set<String>()

        func findMatches(row: Int, col: Int, colorIndex: Int) {
            let key = "\(row),\(col)"
            if visited.contains(key) { return }
            if row < 0 || row >= bubbles.count || col < 0 || col >= bubbles[row].count { return }
            if bubbles[row][col].colorIndex != colorIndex { return }

            visited.insert(key)
            matchedBubbles.append(bubbles[row][col])

            // Check 6 neighbors (hexagonal grid)
            let neighbors: [(Int, Int)]
            if row % 2 == 0 {
                neighbors = [
                    (row - 1, col - 1), (row - 1, col),
                    (row, col - 1), (row, col + 1),
                    (row + 1, col - 1), (row + 1, col)
                ]
            } else {
                neighbors = [
                    (row - 1, col), (row - 1, col + 1),
                    (row, col - 1), (row, col + 1),
                    (row + 1, col), (row + 1, col + 1)
                ]
            }

            for (r, c) in neighbors {
                findMatches(row: r, col: c, colorIndex: colorIndex)
            }
        }

        findMatches(row: bubble.row, col: bubble.col, colorIndex: bubble.colorIndex)

        if matchedBubbles.count >= 3 {
            // Remove matched bubbles
            for matched in matchedBubbles {
                if matched.row < bubbles.count && matched.col < bubbles[matched.row].count {
                    bubbles[matched.row][matched.col].colorIndex = -1
                }
            }
            score += matchedBubbles.count * 10
        }
    }

    func checkFloatingBubbles() {
        // Find all bubbles connected to top row
        var connected = Set<String>()
        var queue: [Bubble] = []

        // Add top row bubbles
        for col in 0..<bubbles[0].count {
            if bubbles[0][col].colorIndex >= 0 {
                queue.append(bubbles[0][col])
                connected.insert("0,\(col)")
            }
        }

        // BFS to find all connected bubbles
        while !queue.isEmpty {
            let bubble = queue.removeFirst()
            let neighbors = getNeighbors(row: bubble.row, col: bubble.col)

            for (r, c) in neighbors {
                let key = "\(r),\(c)"
                if !connected.contains(key) && r < bubbles.count && c < bubbles[r].count {
                    if bubbles[r][c].colorIndex >= 0 {
                        connected.insert(key)
                        queue.append(bubbles[r][c])
                    }
                }
            }
        }

        // Remove floating bubbles
        for row in 0..<bubbles.count {
            for col in 0..<bubbles[row].count {
                let key = "\(row),\(col)"
                if bubbles[row][col].colorIndex >= 0 && !connected.contains(key) {
                    // Add to falling bubbles
                    var falling = bubbles[row][col]
                    fallingBubbles.append(falling)
                    bubbles[row][col].colorIndex = -1
                    score += 20 // Bonus for dropping bubbles
                }
            }
        }
    }

    func getNeighbors(row: Int, col: Int) -> [(Int, Int)] {
        if row % 2 == 0 {
            return [
                (row - 1, col - 1), (row - 1, col),
                (row, col - 1), (row, col + 1),
                (row + 1, col - 1), (row + 1, col)
            ]
        } else {
            return [
                (row - 1, col), (row - 1, col + 1),
                (row, col - 1), (row, col + 1),
                (row + 1, col), (row + 1, col + 1)
            ]
        }
    }

    func checkGameOver() {
        // Check if any bubble reaches the bottom
        let bottomRow = gridRows - 2
        for row in (bubbles.count > bottomRow ? bottomRow : bubbles.count - 1)..<bubbles.count {
            for bubble in bubbles[row] {
                if bubble.colorIndex >= 0 && bubble.y > gameHeight - bubbleRadius * 4 {
                    gameOver = true
                    return
                }
            }
        }

        // Check if no more bubbles
        var hasBubbles = false
        for row in bubbles {
            for bubble in row {
                if bubble.colorIndex >= 0 {
                    hasBubbles = true
                    break
                }
            }
        }
        if !hasBubbles {
            // Level complete
            level += 1
            setupNewGame()
        }
    }

    func updateFallingBubbles() {
        for i in fallingBubbles.indices {
            fallingBubbles[i].y += 5
        }
        fallingBubbles.removeAll { $0.y > gameHeight }
    }

    func nextLevel() {
        level += 1
        setupNewGame()
    }
}

struct Bubble: Identifiable {
    let id = UUID()
    var row: Int
    var col: Int
    var colorIndex: Int
    var x: CGFloat
    var y: CGFloat
}
