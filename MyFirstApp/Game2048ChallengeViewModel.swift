//
//  Game2048ChallengeViewModel.swift
//  MyFirstApp
//
//  ViewModel for 2048 Challenge Mode
//

import SwiftUI
import Combine

enum Game2048Direction {
    case up, down, left, right
}

enum Game2048Status {
    case playing
    case won
    case lost
}

struct Game2048Tile: Identifiable, Equatable {
    let id = UUID()
    var value: Int
    var row: Int
    var col: Int
    var isNew = false
    var isMerged = false

    var color: Color {
        switch value {
        case 0: return Color(red: 0.82, green: 0.80, blue: 0.73)
        case 2: return Color(red: 0.93, green: 0.89, blue: 0.82)
        case 4: return Color(red: 0.93, green: 0.88, blue: 0.78)
        case 8: return Color(red: 0.95, green: 0.69, blue: 0.40)
        case 16: return Color(red: 0.96, green: 0.58, blue: 0.33)
        case 32: return Color(red: 0.97, green: 0.47, blue: 0.29)
        case 64: return Color(red: 0.97, green: 0.35, blue: 0.23)
        case 128: return Color(red: 0.74, green: 0.72, blue: 0.42)
        case 256: return Color(red: 0.74, green: 0.69, blue: 0.39)
        case 512: return Color(red: 0.73, green: 0.66, blue: 0.36)
        case 1024: return Color(red: 0.73, green: 0.63, blue: 0.33)
        case 2048: return Color(red: 0.72, green: 0.59, blue: 0.28)
        default: return Color(red: 0.60, green: 0.50, blue: 0.28)
        }
    }

    var textColor: Color {
        value <= 4 ? Color(red: 0.47, green: 0.44, blue: 0.40) : .white
    }

    var fontSize: CGFloat {
        switch value {
        case 0, 2: return 40
        case 4, 8, 16: return 32
        case 32, 64, 128: return 24
        default: return 20
        }
    }
}

class Game2048ChallengeViewModel: ObservableObject {
    @Published var grid: [[Game2048Tile]] = []
    @Published var score: Int = 0
    @Published var bestScore: Int = 0
    @Published var gameStatus: Game2048Status = .playing
    @Published var showGameOver = false
    @Published var timeRemaining: Int = 60  // 60 second challenge
    @Published var isPaused = false

    private var timer: Timer?
    private let gridSize = 4

    init() {
        bestScore = UserDefaults.standard.integer(forKey: "bestScore2048Challenge")
        startNewGame()
    }

    func startNewGame() {
        grid = Array(repeating: Array(repeating: Game2048Tile(value: 0, row: 0, col: 0), count: gridSize), count: gridSize)
        score = 0
        gameStatus = .playing
        timeRemaining = 60
        isPaused = false
        showGameOver = false

        addRandomTile()
        addRandomTile()

        startTimer()
    }

    func restart() {
        timer?.invalidate()
        startNewGame()
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.timeRemaining > 0 && !self.isPaused {
                self.timeRemaining -= 1
            } else if self.timeRemaining == 0 {
                self.gameStatus = .lost
                self.showGameOver = true
                self.timer?.invalidate()
            }
        }
    }

    func pause() {
        isPaused = true
    }

    func resume() {
        isPaused = false
    }

    func move(direction: Game2048Direction) {
        guard gameStatus == .playing && !isPaused else { return }

        var moved = false

        switch direction {
        case .left:
            moved = moveLeft()
        case .right:
            moved = moveRight()
        case .up:
            moved = moveUp()
        case .down:
            moved = moveDown()
        }

        if moved {
            addRandomTile()
            checkGameStatus()
        }
    }

    private func moveLeft() -> Bool {
        var moved = false

        for row in 0..<gridSize {
            var rowTiles = grid[row].map { $0 }
            let newRow = mergeTiles(rowTiles)
            grid[row] = newRow

            if rowTiles.map({ $0.value }) != newRow.map({ $0.value }) {
                moved = true
            }
        }

        return moved
    }

    private func moveRight() -> Bool {
        var moved = false

        for row in 0..<gridSize {
            var rowTiles = grid[row].reversed().map { $0 }
            let newRow = mergeTiles(rowTiles).reversed().map { $0 }
            grid[row] = Array(newRow)

            if grid[row].map({ $0.value }) != rowTiles.reversed().map({ $0.value }) {
                moved = true
            }
        }

        return moved
    }

    private func moveUp() -> Bool {
        var moved = false

        for col in 0..<gridSize {
            var colTiles = (0..<gridSize).map { grid[$0][col] }
            let newCol = mergeTiles(colTiles)

            for row in 0..<gridSize {
                if grid[row][col].value != newCol[row].value {
                    moved = true
                }
                grid[row][col] = newCol[row]
            }
        }

        return moved
    }

    private func moveDown() -> Bool {
        var moved = false

        for col in 0..<gridSize {
            var colTiles = (0..<gridSize).map { grid[$0][col] }.reversed()
            let newCol = Array(mergeTiles(Array(colTiles)).reversed())

            for row in 0..<gridSize {
                if grid[row][col].value != newCol[row].value {
                    moved = true
                }
                grid[row][col] = newCol[row]
            }
        }

        return moved
    }

    private func mergeTiles(_ tiles: [Game2048Tile]) -> [Game2048Tile] {
        var result = tiles.filter { $0.value != 0 }
        var merged: [Game2048Tile] = []

        for i in 0..<result.count {
            if i + 1 < result.count && result[i].value == result[i + 1].value {
                let newValue = result[i].value * 2
                score += newValue
                merged.append(Game2048Tile(value: newValue, row: result[i].row, col: result[i].col, isMerged: true))
                result[i + 1] = Game2048Tile(value: 0, row: result[i + 1].row, col: result[i + 1].col)
            } else {
                merged.append(result[i])
            }
        }

        while merged.count < gridSize {
            merged.append(Game2048Tile(value: 0, row: 0, col: 0))
        }

        return merged
    }

    private func addRandomTile() {
        var emptyCells: [(Int, Int)] = []

        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if grid[row][col].value == 0 {
                    emptyCells.append((row, col))
                }
            }
        }

        guard let (row, col) = emptyCells.randomElement() else { return }

        let newValue = Int.random(in: 0..<10) < 9 ? 2 : 4
        grid[row][col] = Game2048Tile(value: newValue, row: row, col: col, isNew: true)
    }

    private func checkGameStatus() {
        // Check for win
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if grid[row][col].value == 2048 && gameStatus != .won {
                    gameStatus = .won
                    showGameOver = true
                    saveBestScore()
                }
            }
        }

        // Check for loss
        if !canMove() {
            gameStatus = .lost
            showGameOver = true
            saveBestScore()
        }
    }

    private func canMove() -> Bool {
        // Check for empty cells
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if grid[row][col].value == 0 {
                    return true
                }
            }
        }

        // Check for possible merges
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let currentValue = grid[row][col].value

                if row + 1 < gridSize && grid[row + 1][col].value == currentValue {
                    return true
                }
                if col + 1 < gridSize && grid[row][col + 1].value == currentValue {
                    return true
                }
            }
        }

        return false
    }

    private func saveBestScore() {
        if score > bestScore {
            bestScore = score
            UserDefaults.standard.set(bestScore, forKey: "bestScore2048Challenge")
        }
    }

    deinit {
        timer?.invalidate()
    }
}
