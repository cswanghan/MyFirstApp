//
//  Match3ViewModel.swift
//  MyFirstApp
//
//  Match-3 Game ViewModel
//

import SwiftUI
import Combine

class Match3ViewModel: ObservableObject {
    @Published var board: [[Int]] = []
    @Published var score: Int = 0
    @Published var moves: Int = 30
    @Published var selectedTile: (row: Int, col: Int)?
    @Published var isProcessing: Bool = false
    @Published var isGameOver: Bool = false
    @Published var gameStarted: Bool = false
    @Published var combo: Int = 0

    private let gridSize = 8
    private let candyColors = [1, 2, 3, 4, 5, 6]

    init() {
        startNewGame()
    }

    func startNewGame() {
        board = Array(repeating: Array(repeating: 0, count: gridSize), count: gridSize)
        fillBoard()
        score = 0
        moves = 30
        selectedTile = nil
        isProcessing = false
        isGameOver = false
        gameStarted = false
        combo = 0

        // Remove initial matches
        while findMatches().count > 0 {
            fillBoard()
        }
    }

    private func fillBoard() {
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if board[row][col] == 0 {
                    board[row][col] = candyColors.randomElement()!
                }
            }
        }
    }

    func selectTile(row: Int, col: Int) {
        guard !isProcessing, moves > 0 else { return }

        if let selected = selectedTile {
            // Check if adjacent
            let rowDiff = abs(selected.row - row)
            let colDiff = abs(selected.col - col)

            if (rowDiff == 1 && colDiff == 0) || (rowDiff == 0 && colDiff == 1) {
                // Swap
                swapTiles(selected, with: (row, col))
                selectedTile = nil
            } else {
                selectedTile = (row, col)
            }
        } else {
            selectedTile = (row, col)
            if !gameStarted && moves == 30 {
                gameStarted = true
            }
        }
    }

    private func swapTiles(_ pos1: (row: Int, col: Int), with pos2: (row: Int, col: Int)) {
        guard moves > 0 else { return }

        isProcessing = true
        moves -= 1

        // Swap
        let temp = board[pos1.row][pos1.col]
        board[pos1.row][pos1.col] = board[pos2.row][pos2.col]
        board[pos2.row][pos2.col] = temp

        // Check for matches
        let matches = findMatches()

        if matches.isEmpty {
            // Swap back
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                let temp = self.board[pos1.row][pos1.col]
                self.board[pos1.row][pos1.col] = self.board[pos2.row][pos2.col]
                self.board[pos2.row][pos2.col] = temp
                self.isProcessing = false
            }
        } else {
            // Process matches
            combo = 0
            processMatches()
        }

        checkGameOver()
    }

    private func findMatches() -> [(row: Int, col: Int)] {
        var matches: [(row: Int, col: Int)] = []

        // Check horizontal
        for row in 0..<gridSize {
            for col in 0..<gridSize - 2 {
                if board[row][col] != 0 &&
                   board[row][col] == board[row][col + 1] &&
                   board[row][col] == board[row][col + 2] {
                    if !matches.contains(where: { $0.row == row && $0.col == col }) {
                        matches.append((row, col))
                    }
                    if !matches.contains(where: { $0.row == row && $0.col == col + 1 }) {
                        matches.append((row, col + 1))
                    }
                    if !matches.contains(where: { $0.row == row && $0.col == col + 2 }) {
                        matches.append((row, col + 2))
                    }
                }
            }
        }

        // Check vertical
        for row in 0..<gridSize - 2 {
            for col in 0..<gridSize {
                if board[row][col] != 0 &&
                   board[row][col] == board[row + 1][col] &&
                   board[row][col] == board[row + 2][col] {
                    if !matches.contains(where: { $0.row == row && $0.col == col }) {
                        matches.append((row, col))
                    }
                    if !matches.contains(where: { $0.row == row + 1 && $0.col == col }) {
                        matches.append((row + 1, col))
                    }
                    if !matches.contains(where: { $0.row == row + 2 && $0.col == col }) {
                        matches.append((row + 2, col))
                    }
                }
            }
        }

        return matches
    }

    private func processMatches() {
        let matches = findMatches()

        if matches.isEmpty {
            isProcessing = false
            return
        }

        combo += 1

        // Calculate score
        let matchScore = matches.count * 10 * combo
        score += matchScore

        // Remove matches
        for match in matches {
            board[match.row][match.col] = 0
        }

        // Drop candies
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.dropCandies()
        }
    }

    private func dropCandies() {
        // Move candies down
        for col in 0..<gridSize {
            var emptySpaces = 0
            for row in (0..<gridSize).reversed() {
                if board[row][col] == 0 {
                    emptySpaces += 1
                } else if emptySpaces > 0 {
                    board[row + emptySpaces][col] = board[row][col]
                    board[row][col] = 0
                }
            }

            // Fill top with new candies
            for row in 0..<emptySpaces {
                board[row][col] = candyColors.randomElement()!
            }
        }

        // Check for new matches
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            if self.findMatches().count > 0 {
                self.processMatches()
            } else {
                self.isProcessing = false
                self.checkGameOver()
            }
        }
    }

    private func checkGameOver() {
        if moves <= 0 && !isProcessing {
            isGameOver = true
        }
    }

    func isSelected(row: Int, col: Int) -> Bool {
        guard let selected = selectedTile else { return false }
        return selected.row == row && selected.col == col
    }

    func getColor(_ value: Int) -> Color {
        switch value {
        case 1: return .red
        case 2: return .orange
        case 3: return .yellow
        case 4: return .green
        case 5: return .blue
        case 6: return .purple
        default: return .gray
        }
    }
}
