//
//  SudokuMasterViewModel.swift
//  MyFirstApp
//
//  Sudoku Master Game ViewModel
//

import SwiftUI
import Combine

class SudokuMasterViewModel: ObservableObject {
    @Published var grid: [[Int]] = Array(repeating: Array(repeating: 0, count: 9), count: 9)
    @Published var fixedCells: [Bool] = Array(repeating: false, count: 81)
    @Published var selectedRow: Int = -1
    @Published var selectedCol: Int = -1
    @Published var selectedNumber: Int = 0
    @Published var errors: Int = 0
    @Published var hintsUsed: Int = 0
    @Published var isCompleted: Bool = false
    @Published var elapsedTime: Int = 0
    @Published var mistakeMode: Bool = false
    @Published var notes: [Int] = Array(repeating: 0, count: 81)

    private var solution: [[Int]] = Array(repeating: Array(repeating: 0, count: 9), count: 9)
    private var timer: Timer?
    private var difficulty: Int = 4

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
        newGame()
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
        generateSudoku()
        // Master level - very few given numbers
        difficulty = 4
        createPuzzle()

        selectedRow = -1
        selectedCol = -1
        selectedNumber = 0
        errors = 0
        hintsUsed = 0
        isCompleted = false
        mistakeMode = false

        timer?.invalidate()
        startTimer()
    }

    private func generateSudoku() {
        solution = Array(repeating: Array(repeating: 0, count: 9), count: 9)

        // Fill diagonal 3x3 boxes first (they are independent)
        fillDiagonalBoxes()

        // Solve the rest
        solveSudoku()

        // Copy to grid
        for i in 0..<9 {
            for j in 0..<9 {
                grid[i][j] = solution[i][j]
            }
        }
    }

    private func fillDiagonalBoxes() {
        for box in 0..<3 {
            fillBox(row: box * 3, col: box * 3)
        }
    }

    private func fillBox(row: Int, col: Int) {
        var nums = [1, 2, 3, 4, 5, 6, 7, 8, 9].shuffled()
        for i in 0..<3 {
            for j in 0..<3 {
                solution[row + i][col + j] = nums.removeLast()
            }
        }
    }

    private func solveSudoku() -> Bool {
        for i in 0..<9 {
            for j in 0..<9 {
                if solution[i][j] == 0 {
                    let nums = getPossibleNumbers(row: i, col: j).shuffled()
                    for num in nums {
                        solution[i][j] = num
                        if solveSudoku() {
                            return true
                        }
                        solution[i][j] = 0
                    }
                    return false
                }
            }
        }
        return true
    }

    private func getPossibleNumbers(row: Int, col: Int) -> [Int] {
        var possible = Set(1...9)

        // Check row
        for j in 0..<9 {
            possible.remove(solution[row][j])
        }

        // Check column
        for i in 0..<9 {
            possible.remove(solution[i][col])
        }

        // Check 3x3 box
        let boxRow = (row / 3) * 3
        let boxCol = (col / 3) * 3
        for i in boxRow..<(boxRow + 3) {
            for j in boxCol..<(boxCol + 3) {
                possible.remove(solution[i][j])
            }
        }

        return Array(possible)
    }

    private func createPuzzle() {
        // At master level, only keep 17-20 numbers (very hard)
        let numbersToKeep = Int.random(in: 17...20)

        // First, fill the grid with the solution
        for i in 0..<9 {
            for j in 0..<9 {
                grid[i][j] = solution[i][j]
            }
        }

        // Create a list of all positions
        var positions = [(Int, Int)]()
        for i in 0..<9 {
            for j in 0..<9 {
                positions.append((i, j))
            }
        }
        positions.shuffle()

        // Remove numbers
        for i in 0..<(81 - numbersToKeep) {
            let (row, col) = positions[i]
            grid[row][col] = 0
        }

        // Mark fixed cells
        fixedCells = Array(repeating: false, count: 81)
        for i in 0..<9 {
            for j in 0..<9 {
                if grid[i][j] != 0 {
                    fixedCells[i * 9 + j] = true
                }
            }
        }
    }

    func selectCell(row: Int, col: Int) {
        selectedRow = row
        selectedCol = col
    }

    func selectNumber(_ num: Int) {
        guard selectedRow >= 0 && selectedCol >= 0 else { return }

        let index = selectedRow * 9 + selectedCol
        guard !fixedCells[index] else { return }

        if selectedNumber == num {
            // Toggle off if same number
            selectedNumber = 0
        } else {
            selectedNumber = num
        }
    }

    func fillSelectedCell() {
        guard selectedRow >= 0 && selectedCol >= 0 else { return }
        guard selectedNumber > 0 else { return }

        let index = selectedRow * 9 + selectedCol
        guard !fixedCells[index] else { return }

        // Check if correct
        if selectedNumber == solution[selectedRow][selectedCol] {
            grid[selectedRow][selectedCol] = selectedNumber
            selectedNumber = 0
            checkCompletion()
        } else {
            // Wrong answer
            if mistakeMode {
                errors += 1
            } else {
                grid[selectedRow][selectedCol] = selectedNumber
                errors += 1
                if errors >= 3 {
                    // Show game over
                    grid[selectedRow][selectedCol] = 0
                }
            }
        }
    }

    func useHint() {
        guard selectedRow >= 0 && selectedCol >= 0 else { return }

        let index = selectedRow * 9 + selectedCol
        guard !fixedCells[index] else { return }

        // Fill with correct number
        grid[selectedRow][selectedCol] = solution[selectedRow][selectedCol]
        fixedCells[index] = true
        hintsUsed += 1
        checkCompletion()
    }

    func toggleNoteMode() {
        guard selectedRow >= 0 && selectedCol >= 0 else { return }

        let index = selectedRow * 9 + selectedCol
        guard !fixedCells[index] else { return }

        if selectedNumber > 0 {
            let noteIndex = selectedNumber - 1
            notes[index] = notes[index] ^ (1 << noteIndex)
        }
    }

    private func checkCompletion() {
        for i in 0..<9 {
            for j in 0..<9 {
                if grid[i][j] != solution[i][j] {
                    return
                }
            }
        }

        isCompleted = true
        timer?.invalidate()
    }

    func isFixed(row: Int, col: Int) -> Bool {
        return fixedCells[row * 9 + col]
    }

    func isSelected(row: Int, col: Int) -> Bool {
        return selectedRow == row && selectedCol == col
    }

    func isSameRowOrCol(row: Int, col: Int) -> Bool {
        return selectedRow == row || selectedCol == col
    }

    func isSameBox(row: Int, col: Int) -> Bool {
        let boxRow = (selectedRow / 3) * 3
        let boxCol = (selectedCol / 3) * 3
        return row >= boxRow && row < boxRow + 3 && col >= boxCol && col < boxCol + 3
    }

    func isSameNumber(row: Int, col: Int) -> Bool {
        return selectedNumber > 0 && grid[row][col] == selectedNumber
    }

    func getNotes(row: Int, col: Int) -> [Int] {
        let index = row * 9 + col
        var result: [Int] = []
        for i in 0..<9 {
            if (notes[index] & (1 << i)) != 0 {
                result.append(i + 1)
            }
        }
        return result
    }
}
