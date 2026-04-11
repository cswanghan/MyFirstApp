//
//  SudokuViewModel.swift
//  MyFirstApp
//
//  Sudoku Game ViewModel
//

import SwiftUI
import Combine

class SudokuViewModel: ObservableObject {
    @Published var board: [[Int]] = Array(repeating: Array(repeating: 0, count: 9), count: 9)
    @Published var selectedCell: (row: Int, col: Int)?
    @Published var isGameWon: Bool = false
    @Published var isGameStarted: Bool = false
    @Published var mistakes: Int = 0
    @Published var hints: Int = 3

    private var solution: [[Int]] = Array(repeating: Array(repeating: 0, count: 9), count: 9)
    private var givenCells: Set<String> = []

    init() {
        startNewGame()
    }

    func startNewGame() {
        generatePuzzle()
        isGameWon = false
        isGameStarted = false
        mistakes = 0
        hints = 3
        selectedCell = nil
    }

    private func generatePuzzle() {
        // Generate a valid solved board
        generateSolvedBoard()
        // Create puzzle by removing numbers
        createPuzzle(difficulty: 40)
    }

    private func generateSolvedBoard() {
        solution = Array(repeating: Array(repeating: 0, count: 9), count: 9)
        fillBoard(solution)
    }

    private func fillBoard(_ board: [[Int]]) -> Bool {
        for row in 0..<9 {
            for col in 0..<9 {
                if board[row][col] == 0 {
                    let numbers = (1...9).shuffled()
                    for num in numbers {
                        if isValid(board: board, row: row, col: col, num: num) {
                            var newBoard = board
                            newBoard[row][col] = num
                            if fillBoard(newBoard) {
                                for r in 0..<9 { for c in 0..<9 { solution[r][c] = newBoard[r][c] } }
                                return true
                            }
                        }
                    }
                    return false
                }
            }
        }
        return true
    }

    private func isValid(board: [[Int]], row: Int, col: Int, num: Int) -> Bool {
        // Check row
        for c in 0..<9 {
            if board[row][c] == num { return false }
        }
        // Check column
        for r in 0..<9 {
            if board[r][col] == num { return false }
        }
        // Check 3x3 box
        let boxRow = (row / 3) * 3
        let boxCol = (col / 3) * 3
        for r in boxRow..<boxRow+3 {
            for c in boxCol..<boxCol+3 {
                if board[r][c] == num { return false }
            }
        }
        return true
    }

    private func createPuzzle(difficulty: Int) {
        board = solution
        givenCells.removeAll()

        var cellsToRemove = difficulty
        while cellsToRemove > 0 {
            let row = Int.random(in: 0..<9)
            let col = Int.random(in: 0..<9)
            if board[row][col] != 0 {
                board[row][col] = 0
                cellsToRemove -= 1
            }
        }

        // Mark given cells
        for row in 0..<9 {
            for col in 0..<9 {
                if board[row][col] != 0 {
                    givenCells.insert("\(row),\(col)")
                }
            }
        }
    }

    func selectCell(row: Int, col: Int) {
        selectedCell = (row, col)
        isGameStarted = true
    }

    func inputNumber(_ number: Int) {
        guard let cell = selectedCell else { return }
        let row = cell.row
        let col = cell.col

        // Can't modify given cells
        if givenCells.contains("\(row),\(col)") { return }

        // Check if correct
        if number == solution[row][col] {
            board[row][col] = number
            checkWin()
        } else {
            mistakes += 1
        }
    }

    func clearCell() {
        guard let cell = selectedCell else { return }
        let row = cell.row
        let col = cell.col

        if !givenCells.contains("\(row),\(col)") {
            board[row][col] = 0
        }
    }

    func useHint() {
        guard hints > 0, let cell = selectedCell else { return }
        let row = cell.row
        let col = cell.col

        if !givenCells.contains("\(row),\(col)") {
            board[row][col] = solution[row][col]
            hints -= 1
            checkWin()
        }
    }

    private func checkWin() {
        for row in 0..<9 {
            for col in 0..<9 {
                if board[row][col] != solution[row][col] {
                    return
                }
            }
        }
        isGameWon = true
    }

    func isGivenCell(row: Int, col: Int) -> Bool {
        return givenCells.contains("\(row),\(col)")
    }

    func isSelected(row: Int, col: Int) -> Bool {
        guard let cell = selectedCell else { return false }
        return cell.row == row && cell.col == col
    }

    func isSameRowOrCol(row: Int, col: Int) -> Bool {
        guard let cell = selectedCell else { return false }
        return cell.row == row || cell.col == col
    }

    func isSameBox(row: Int, col: Int) -> Bool {
        guard let cell = selectedCell else { return false }
        let boxRow1 = (cell.row / 3) * 3
        let boxCol1 = (cell.col / 3) * 3
        let boxRow2 = (row / 3) * 3
        let boxCol2 = (col / 3) * 3
        return boxRow1 == boxRow2 && boxCol1 == boxCol2
    }

    func isSameNumber(row: Int, col: Int) -> Bool {
        guard let cell = selectedCell, board[cell.row][cell.col] != 0 else { return false }
        return board[row][col] == board[cell.row][cell.col]
    }
}
