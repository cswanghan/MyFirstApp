//
//  BlockEliminationViewModel.swift
//  MyFirstApp
//
//  Block Elimination Game ViewModel
//

import SwiftUI
import Combine

class BlockEliminationViewModel: ObservableObject {
    @Published var blocks: [BlockEliminationBlock] = []
    @Published var score: Int = 0
    @Published var moves: Int = 30
    @Published var combo: Int = 0
    @Published var isGameOver: Bool = false
    @Published var selectedBlock: BlockEliminationBlock? = nil

    private let gridSize = 8
    private let colors: [Color] = [
        Color(red: 1.0, green: 0.3, blue: 0.3),   // Red
        Color(red: 0.3, green: 0.7, blue: 1.0),   // Blue
        Color(red: 0.3, green: 0.9, blue: 0.3),    // Green
        Color(red: 1.0, green: 0.8, blue: 0.2),    // Yellow
        Color(red: 0.8, green: 0.4, blue: 1.0),     // Purple
        Color(red: 1.0, green: 0.5, blue: 0.2)     // Orange
    ]

    func startNewGame() {
        score = 0
        moves = 30
        combo = 0
        isGameOver = false
        selectedBlock = nil

        generateBlocks()
    }

    private func generateBlocks() {
        blocks = []

        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let colorIndex = Int.random(in: 0..<colors.count)
                let number = Int.random(in: 1...9)

                blocks.append(BlockEliminationBlock(
                    id: UUID(),
                    row: row,
                    col: col,
                    number: number,
                    color: colors[colorIndex],
                    isSelected: false
                ))
            }
        }

        // Check for initial matches and regenerate if needed
        checkAndRemoveMatches()
    }

    func selectBlock(row: Int, col: Int) {
        guard moves > 0, !isGameOver else { return }

        guard let tappedBlock = blocks.first(where: { $0.row == row && $0.col == col }) else {
            return
        }

        if let selected = selectedBlock {
            // Check if adjacent
            let isAdjacent = (abs(selected.row - row) == 1 && selected.col == col) ||
                            (abs(selected.col - col) == 1 && selected.row == row)

            if isAdjacent {
                // Try to make a move
                if selected.number == tappedBlock.number {
                    // Same number - can swap
                    swapBlocks(selected, tappedBlock)

                    // Check for matches
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        if !self.checkAndRemoveMatches() {
                            // No match, swap back
                            self.swapBlocks(selected, tappedBlock)
                            self.moves -= 1
                            self.combo = 0
                            self.checkGameOver()
                        }
                    }
                } else {
                    // Different number - select new block
                    deselectAll()
                    markBlockAsSelected(row: row, col: col)
                }
            } else {
                // Not adjacent - select new block
                deselectAll()
                markBlockAsSelected(row: row, col: col)
            }
        } else {
            // First selection
            markBlockAsSelected(row: row, col: col)
        }
    }

    private func markBlockAsSelected(row: Int, col: Int) {
        if let index = blocks.firstIndex(where: { $0.row == row && $0.col == col }) {
            blocks[index].isSelected = true
            selectedBlock = blocks[index]
        }
    }

    private func deselectAll() {
        for i in blocks.indices {
            blocks[i].isSelected = false
        }
        selectedBlock = nil
    }

    private func swapBlocks(_ block1: BlockEliminationBlock, _ block2: BlockEliminationBlock) {
        guard let index1 = blocks.firstIndex(where: { $0.row == block1.row && $0.col == block1.col }),
              let index2 = blocks.firstIndex(where: { $0.row == block2.row && $0.col == block2.col }) else {
            return
        }

        // Swap row and col
        let tempRow = blocks[index1].row
        let tempCol = blocks[index1].col

        blocks[index1].row = blocks[index2].row
        blocks[index1].col = blocks[index2].col

        blocks[index2].row = tempRow
        blocks[index2].col = tempCol

        // Deselect
        blocks[index1].isSelected = false
        blocks[index2].isSelected = false
        selectedBlock = nil
    }

    @discardableResult
    private func checkAndRemoveMatches() -> Bool {
        var matched = false
        combo = 0

        // Check for horizontal matches
        for row in 0..<gridSize {
            var col = 0
            while col < gridSize {
                let block = blocks.first { $0.row == row && $0.col == col }
                if let block = block {
                    var matchLength = 1
                    while col + matchLength < gridSize {
                        let nextBlock = blocks.first { $0.row == row && $0.col == col + matchLength }
                        if let next = nextBlock, next.number == block.number {
                            matchLength += 1
                        } else {
                            break
                        }
                    }

                    if matchLength >= 3 {
                        matched = true
                        combo += 1
                        let points = block.number * matchLength * 10 * combo

                        // Remove matched blocks
                        for i in 0..<matchLength {
                            blocks.removeAll { $0.row == row && $0.col == col + i }
                        }

                        score += points

                        // Add new blocks from top
                        for i in 0..<matchLength {
                            let colorIndex = Int.random(in: 0..<colors.count)
                            let number = Int.random(in: 1...9)
                            blocks.append(BlockEliminationBlock(
                                id: UUID(),
                                row: row,
                                col: col + i,
                                number: number,
                                color: colors[colorIndex],
                                isSelected: false
                            ))
                        }
                    }
                    col += matchLength
                } else {
                    col += 1
                }
            }
        }

        // Check for vertical matches
        for col in 0..<gridSize {
            var row = 0
            while row < gridSize {
                let block = blocks.first { $0.row == row && $0.col == col }
                if let block = block {
                    var matchLength = 1
                    while row + matchLength < gridSize {
                        let nextBlock = blocks.first { $0.row == row + matchLength && $0.col == col }
                        if let next = nextBlock, next.number == block.number {
                            matchLength += 1
                        } else {
                            break
                        }
                    }

                    if matchLength >= 3 {
                        matched = true
                        combo += 1
                        let points = block.number * matchLength * 10 * combo

                        // Remove matched blocks
                        for i in 0..<matchLength {
                            blocks.removeAll { $0.row == row + i && $0.col == col }
                        }

                        score += points

                        // Add new blocks from top
                        for i in 0..<matchLength {
                            let colorIndex = Int.random(in: 0..<colors.count)
                            let number = Int.random(in: 1...9)
                            blocks.append(BlockEliminationBlock(
                                id: UUID(),
                                row: row + i,
                                col: col,
                                number: number,
                                color: colors[colorIndex],
                                isSelected: false
                            ))
                        }
                    }
                    row += matchLength
                } else {
                    row += 1
                }
            }
        }

        if matched {
            // Recursively check for more matches
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.checkAndRemoveMatches()
            }
        }

        return matched
    }

    private func checkGameOver() {
        if moves <= 0 {
            isGameOver = true
        }
    }
}

// MARK: - Models

struct BlockEliminationBlock: Identifiable {
    let id: UUID
    var row: Int
    var col: Int
    var number: Int
    var color: Color
    var isSelected: Bool
}
