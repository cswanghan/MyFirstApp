//
//  SudokuAdvancedViewModel.swift
//  MyFirstApp
//
//  Sudoku Advanced Game ViewModel
//

import SwiftUI
import Combine

class SudokuAdvancedViewModel: ObservableObject {
    @Published var grid: [[Int]] = Array(repeating: Array(repeating: 0, count: 9), count: 9)
    @Published var fixedCells: [Bool] = Array(repeating: false, count: 81)
    @Published var selectedRow: Int = -1
    @Published var selectedCol: Int = -1
    @Published var selectedNumber: Int = 0
    @Published var errors: Int = 0
    @Published var hintsUsed: Int = 0
    @Published var isCompleted: Bool = false
    @Published var elapsedTime: Int = 0

    private var solution: [[Int]] = Array(repeating: Array(repeating: 0, count: 9), count: 9)
    private var timer: Timer?
    private var difficulty: Int = 0

    var difficultyText: String {
        switch difficulty {
        case 0: return "简单"
        case 1: return "中等"
        case 2: return "困难"
        case 3: return "专家"
        default: return "大师"
        }
    }

    var formattedTime: String {
        let minutes = elapsedTime / 60
        let seconds = elapsedTime % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    init() {
        startTimer()
    }

    deinit {
        timer?.invalidate()
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.elapsedTime += 1
        }
    }

    func newGame() {
        // Generate a new sudoku puzzle
        generateSudoku()

        // Set difficulty (number of empty cells)
        difficulty = min(Int.random(in: 2...4), 4)

        // Create puzzle by removing numbers
        createPuzzle()

        // Reset state
        selectedRow = -1
        selectedCol = -1
        selectedNumber = 0
        errors = 0
        hintsUsed = 0
        isCompleted = false

        timer?.invalidate()
        startTimer()
    }

    private func generateSudoku() {
        // Initialize empty grid
        solution = Array(repeating: Array(repeating: 0, count: 9), count: 9)

        // Fill diagonal 3x3 boxes first (they are independent)
        for i in stride(from: 0, to: 9, by: 3) {
            fillBox(row: i, col: i)
        }

        // Solve the rest
        solveSudoku()
    }

    private func fillBox(row: Int, col: Int) {
        var numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9].shuffled()
        for i in 0..<3 {
            for j in 0..<3 {
                solution[row + i][col + j] = numbers.removeLast()
            }
        }
    }

    private func solveSudoku() -> Bool {
        for row in 0..<9 {
            for col in 0..<9 {
                if solution[row][col] == 0 {
                    let numbers = (1...9).shuffled()
                    for num in numbers {
                        if isValid(row: row, col: col, num: num) {
                            solution[row][col] = num
                            if solveSudoku() {
                                return true
                            }
                            solution[row][col] = 0
                        }
                    }
                    return false
                }
            }
        }
        return true
    }

    private func isValid(row: Int, col: Int, num: Int) -> Bool {
        // Check row
        for i in 0..<9 {
            if solution[row][i] == num {
                return false
            }
        }

        // Check column
        for i in 0..<9 {
            if solution[i][col] == num {
                return false
            }
        }

        // Check 3x3 box
        let boxRow = (row / 3) * 3
        let boxCol = (col / 3) * 3
        for i in 0..<3 {
            for j in 0..<3 {
                if solution[boxRow + i][boxCol + j] == num {
                    return false
                }
            }
        }

        return true
    }

    private func createPuzzle() {
        // Copy solution to grid
        grid = solution.map { $0 }

        // Calculate number of cells to remove based on difficulty
        let cellsToRemove: Int
        switch difficulty {
        case 0: cellsToRemove = 30  // Easy
        case 1: cellsToRemove = 40  // Medium
        case 2: cellsToRemove = 50  // Hard
        default: cellsToRemove = 55 // Expert
        }

        // Remove random cells
        var positions = (0..<81).shuffled()
        var removed = 0

        fixedCells = Array(repeating: true, count: 81)

        while removed < cellsToRemove && !positions.isEmpty {
            let pos = positions.removeLast()
            let row = pos / 9
            let col = pos % 9

            if grid[row][col] != 0 {
                grid[row][col] = 0
                fixedCells[pos] = false
                removed += 1
            }
        }
    }

    func selectCell(row: Int, col: Int) {
        selectedRow = row
        selectedCol = col

        if grid[row][col] != 0 {
            selectedNumber = grid[row][col]
        } else {
            selectedNumber = 0
        }
    }

    func fillNumber(_ number: Int) {
        guard selectedRow >= 0 && selectedCol >= 0 else { return }
        guard !fixedCells[selectedRow * 9 + selectedCol] else { return }

        grid[selectedRow][selectedCol] = number
        selectedNumber = number

        checkCompletion()
    }

    func eraseNumber() {
        guard selectedRow >= 0 && selectedCol >= 0 else { return }
        guard !fixedCells[selectedRow * 9 + selectedCol] else { return }

        grid[selectedRow][selectedCol] = 0
        selectedNumber = 0
    }

    func useHint() {
        guard selectedRow >= 0 && selectedCol >= 0 else { return }
        guard !fixedCells[selectedRow * 9 + selectedCol] else { return }

        let correctAnswer = solution[selectedRow][selectedCol]
        grid[selectedRow][selectedCol] = correctAnswer
        selectedNumber = correctAnswer
        hintsUsed += 1

        checkCompletion()
    }

    func checkErrors() {
        errors = 0

        for row in 0..<9 {
            for col in 0..<9 {
                let index = row * 9 + col
                if !fixedCells[index] && grid[row][col] != 0 {
                    if grid[row][col] != solution[row][col] {
                        errors += 1
                    }
                }
            }
        }
    }

    private func checkCompletion() {
        for row in 0..<9 {
            for col in 0..<9 {
                if grid[row][col] != solution[row][col] {
                    return
                }
            }
        }

        isCompleted = true
        timer?.invalidate()
    }
}
