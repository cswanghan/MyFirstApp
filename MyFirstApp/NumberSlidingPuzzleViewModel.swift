//
//  NumberSlidingPuzzleViewModel.swift
//  MyFirstApp
//
//  Number Sliding Puzzle ViewModel
//

import SwiftUI
import Combine

class NumberSlidingPuzzleViewModel: ObservableObject {
    @Published var grid: [[Int]] = []
    @Published var moves: Int = 0
    @Published var bestScore: Int = 0
    @Published var isSolved: Bool = false
    @Published var gameStatus: GameStatus = .playing
    @Published var selectedCell: (row: Int, col: Int)?

    let gridSize = 4
    private var emptyRow: Int = 3
    private var emptyCol: Int = 3

    enum GameStatus {
        case playing
        case won
    }

    init() {
        loadBestScore()
        startNewGame()
    }

    func startNewGame() {
        // Create solved state first
        var numbers: [Int] = Array(1...15) + [0]
        grid = [[Int]](repeating: [Int](repeating: 0, count: gridSize), count: gridSize)

        var index = 0
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                grid[row][col] = numbers[index]
                if numbers[index] == 0 {
                    emptyRow = row
                    emptyCol = col
                }
                index += 1
            }
        }

        // Shuffle the puzzle
        shuffle()
        moves = 0
        isSolved = false
        gameStatus = .playing
        selectedCell = nil
    }

    private func shuffle() {
        // Perform random valid moves to ensure solvability
        let shuffleMoves = 100
        for _ in 0..<shuffleMoves {
            let neighbors = getNeighbors(row: emptyRow, col: emptyCol)
            if let randomNeighbor = neighbors.randomElement() {
                swap(row1: emptyRow, col1: emptyCol, row2: randomNeighbor.0, col2: randomNeighbor.1)
            }
        }
    }

    private func getNeighbors(row: Int, col: Int) -> [(Int, Int)] {
        var neighbors: [(Int, Int)] = []
        let directions = [(-1, 0), (1, 0), (0, -1), (0, 1)]

        for (dr, dc) in directions {
            let newRow = row + dr
            let newCol = col + dc
            if newRow >= 0 && newRow < gridSize && newCol >= 0 && newCol < gridSize {
                neighbors.append((newRow, newCol))
            }
        }
        return neighbors
    }

    private func swap(row1: Int, col1: Int, row2: Int, col2: Int) {
        let temp = grid[row1][col1]
        grid[row1][col1] = grid[row2][col2]
        grid[row2][col2] = temp

        if grid[row1][col1] == 0 {
            emptyRow = row1
            emptyCol = col1
        } else if grid[row2][col2] == 0 {
            emptyRow = row2
            emptyCol = col2
        }
    }

    func tapCell(row: Int, col: Int) {
        guard gameStatus == .playing else { return }

        // Check if cell is adjacent to empty cell
        let isAdjacent = (abs(row - emptyRow) == 1 && col == emptyCol) ||
                         (abs(col - emptyCol) == 1 && row == emptyRow)

        if isAdjacent {
            // Swap with empty cell
            swap(row1: row, col1: col, row2: emptyRow, col2: emptyCol)
            moves += 1
            checkWin()
        }
    }

    private func checkWin() {
        var expected = 1
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if row == gridSize - 1 && col == gridSize - 1 {
                    if grid[row][col] != 0 {
                        return
                    }
                } else {
                    if grid[row][col] != expected {
                        return
                    }
                    expected += 1
                }
            }
        }

        // Won!
        gameStatus = .won
        isSolved = true
        if moves < bestScore || bestScore == 0 {
            bestScore = moves
            saveBestScore()
        }
    }

    private func loadBestScore() {
        bestScore = UserDefaults.standard.integer(forKey: "numberSlidingPuzzleBestScore")
    }

    private func saveBestScore() {
        UserDefaults.standard.set(bestScore, forKey: "numberSlidingPuzzleBestScore")
    }

    func getTileColor(_ value: Int) -> Color {
        if value == 0 {
            return Color(red: 0.82, green: 0.80, blue: 0.78)
        }

        // Gradient colors for different numbers
        let colors: [Int: Color] = [
            1: Color(red: 0.96, green: 0.85, blue: 0.65),
            2: Color(red: 0.96, green: 0.80, blue: 0.60),
            3: Color(red: 0.96, green: 0.75, blue: 0.55),
            4: Color(red: 0.96, green: 0.70, blue: 0.50),
            5: Color(red: 0.96, green: 0.65, blue: 0.45),
            6: Color(red: 0.96, green: 0.60, blue: 0.40),
            7: Color(red: 0.96, green: 0.55, blue: 0.35),
            8: Color(red: 0.96, green: 0.50, blue: 0.30),
            9: Color(red: 0.96, green: 0.45, blue: 0.25),
            10: Color(red: 0.96, green: 0.40, blue: 0.20),
            11: Color(red: 0.96, green: 0.35, blue: 0.15),
            12: Color(red: 0.96, green: 0.30, blue: 0.10),
            13: Color(red: 0.96, green: 0.25, blue: 0.05),
            14: Color(red: 0.96, green: 0.20, blue: 0.00),
            15: Color(red: 0.96, green: 0.15, blue: 0.00),
        ]
        return colors[value] ?? Color(red: 0.96, green: 0.85, blue: 0.65)
    }
}
