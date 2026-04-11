//
//  Game2048ClassicViewModel.swift
//  MyFirstApp
//
//  ViewModel for 2048 Classic Mode
//

import SwiftUI
import Combine

enum ClassicDirection {
    case up, down, left, right
}

enum ClassicStatus {
    case playing
    case won
    case lost
}

struct ClassicTile: Identifiable, Equatable {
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

class Game2048ClassicViewModel: ObservableObject {
    @Published var grid: [[ClassicTile]] = []
    @Published var score: Int = 0
    @Published var bestScore: Int = 0
    @Published var gameStatus: ClassicStatus = .playing
    @Published var showGameOver = false
    @Published var canUndo = false

    private var previousGrid: [[ClassicTile]] = []
    private let gridSize = 4

    init() {
        bestScore = UserDefaults.standard.integer(forKey: "bestScore2048Classic")
        startNewGame()
    }

    func startNewGame() {
        grid = Array(repeating: Array(repeating: ClassicTile(value: 0, row: 0, col: 0), count: gridSize), count: gridSize)
        score = 0
        gameStatus = .playing
        showGameOver = false
        canUndo = false
        previousGrid = []

        addRandomTile()
        addRandomTile()
    }

    func restart() {
        startNewGame()
    }

    func move(direction: Game2048Direction) {
        guard gameStatus == .playing else { return }

        // Save current state for undo
        savePreviousState()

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

    private func savePreviousState() {
        previousGrid = grid.map { row in
            row.map { tile in
                ClassicTile(value: tile.value, row: tile.row, col: tile.col)
            }
        }
        canUndo = true
    }

    func undo() {
        guard canUndo else { return }

        grid = previousGrid
        canUndo = false
    }

    private func moveLeft() -> Bool {
        var moved = false

        for row in 0..<gridSize {
            let originalRow = grid[row].map { $0.value }
            var rowTiles = grid[row].filter { $0.value != 0 }
            var merged: [ClassicTile] = []

            for i in 0..<rowTiles.count {
                if i + 1 < rowTiles.count && rowTiles[i].value == rowTiles[i + 1].value {
                    let newValue = rowTiles[i].value * 2
                    score += newValue
                    merged.append(ClassicTile(value: newValue, row: row, col: merged.count))
                    rowTiles[i + 1] = ClassicTile(value: 0, row: rowTiles[i + 1].row, col: rowTiles[i + 1].col)
                } else {
                    merged.append(ClassicTile(value: rowTiles[i].value, row: row, col: merged.count))
                }
            }

            while merged.count < gridSize {
                merged.append(ClassicTile(value: 0, row: row, col: merged.count))
            }

            grid[row] = merged

            if grid[row].map({ $0.value }) != originalRow {
                moved = true
            }
        }

        return moved
    }

    private func moveRight() -> Bool {
        var moved = false

        for row in 0..<gridSize {
            let originalRow = grid[row].map { $0.value }
            var rowTiles = Array(grid[row].filter { $0.value != 0 }.reversed())
            var merged: [ClassicTile] = []

            for i in 0..<rowTiles.count {
                if i + 1 < rowTiles.count && rowTiles[i].value == rowTiles[i + 1].value {
                    let newValue = rowTiles[i].value * 2
                    score += newValue
                    merged.append(ClassicTile(value: newValue, row: row, col: gridSize - 1 - merged.count))
                    rowTiles[i + 1] = ClassicTile(value: 0, row: rowTiles[i + 1].row, col: rowTiles[i + 1].col)
                } else {
                    merged.append(ClassicTile(value: rowTiles[i].value, row: row, col: gridSize - 1 - merged.count))
                }
            }

            var result = Array(repeating: ClassicTile(value: 0, row: row, col: 0), count: gridSize)
            for (index, tile) in merged.enumerated() {
                result[gridSize - 1 - index] = tile
            }

            grid[row] = result

            if grid[row].map({ $0.value }) != originalRow {
                moved = true
            }
        }

        return moved
    }

    private func moveUp() -> Bool {
        var moved = false

        for col in 0..<gridSize {
            let originalCol = (0..<gridSize).map { grid[$0][col].value }
            var colTiles = (0..<gridSize).filter { grid[$0][col].value != 0 }.map { grid[$0][col] }
            var merged: [ClassicTile] = []

            for i in 0..<colTiles.count {
                if i + 1 < colTiles.count && colTiles[i].value == colTiles[i + 1].value {
                    let newValue = colTiles[i].value * 2
                    score += newValue
                    merged.append(ClassicTile(value: newValue, row: merged.count, col: col))
                    colTiles[i + 1] = ClassicTile(value: 0, row: colTiles[i + 1].row, col: colTiles[i + 1].col)
                } else {
                    merged.append(ClassicTile(value: colTiles[i].value, row: merged.count, col: col))
                }
            }

            for row in 0..<gridSize {
                if row < merged.count {
                    grid[row][col] = merged[row]
                } else {
                    grid[row][col] = ClassicTile(value: 0, row: row, col: col)
                }
            }

            let newCol = (0..<gridSize).map { grid[$0][col].value }
            if newCol != originalCol {
                moved = true
            }
        }

        return moved
    }

    private func moveDown() -> Bool {
        var moved = false

        for col in 0..<gridSize {
            let originalCol = (0..<gridSize).map { grid[$0][col].value }
            var colTiles = Array((0..<gridSize).filter { grid[$0][col].value != 0 }.map { grid[$0][col] }.reversed())
            var merged: [ClassicTile] = []

            for i in 0..<colTiles.count {
                if i + 1 < colTiles.count && colTiles[i].value == colTiles[i + 1].value {
                    let newValue = colTiles[i].value * 2
                    score += newValue
                    merged.append(ClassicTile(value: newValue, row: gridSize - 1 - merged.count, col: col))
                    colTiles[i + 1] = ClassicTile(value: 0, row: colTiles[i + 1].row, col: colTiles[i + 1].col)
                } else {
                    merged.append(ClassicTile(value: colTiles[i].value, row: gridSize - 1 - merged.count, col: col))
                }
            }

            for row in 0..<gridSize {
                let targetRow = gridSize - 1 - row
                if row < merged.count {
                    grid[targetRow][col] = merged[row]
                } else {
                    grid[targetRow][col] = ClassicTile(value: 0, row: targetRow, col: col)
                }
            }

            let newCol = (0..<gridSize).map { grid[$0][col].value }
            if newCol != originalCol {
                moved = true
            }
        }

        return moved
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
        grid[row][col] = ClassicTile(value: newValue, row: row, col: col, isNew: true)
    }

    private func checkGameStatus() {
        // Check for win
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if grid[row][col].value == 2048 && gameStatus != .won {
                    gameStatus = .won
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
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if grid[row][col].value == 0 {
                    return true
                }
            }
        }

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
            UserDefaults.standard.set(bestScore, forKey: "bestScore2048Classic")
        }
    }
}
