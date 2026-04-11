//
//  KlotskiViewModel.swift
//  MyFirstApp
//
//  Klotski (Huarong Dao) Game ViewModel
//

import SwiftUI
import Combine

class KlotskiViewModel: ObservableObject {
    @Published var grid: [[KlotskiCell]] = []
    @Published var moves: Int = 0
    @Published var isLevelComplete: Bool = false

    // Block types: 0=empty, 1=horizontal large (caocao), 2=vertical large, 3=small horizontal, 4=small vertical, 5=empty space
    // Level layout: Classic Huarong Dao
    // Using simpler levels for iOS
    let levels: [[[Int]]] = [
        // Level 1 - Simple
        [
            [1, 1, 1, 1],
            [1, 2, 2, 1],
            [3, 2, 2, 4],
            [3, 5, 5, 4],
            [1, 4, 4, 1]
        ],
        // Level 2
        [
            [1, 1, 1, 1],
            [1, 2, 2, 1],
            [3, 2, 2, 4],
            [3, 4, 4, 5],
            [1, 5, 5, 1]
        ],
        // Level 3
        [
            [1, 1, 1, 1],
            [1, 2, 2, 1],
            [3, 2, 2, 4],
            [3, 5, 4, 4],
            [1, 5, 5, 1]
        ]
    ]

    var currentLevel: Int = 0

    // Track block positions: key = block id, value = (row, col)
    var blockPositions: [Int: (row: Int, col: Int)] = [:]
    var blockSizes: [Int: (width: Int, height: Int)] = [:]
    var blockTypes: [Int: Int] = [:] // 1=caocao(2x2), 2=vertical(1x2), 3=horizontal(2x1), 4=small(1x1)

    init() {
        startNewGame()
    }

    func startNewGame() {
        loadLevel(currentLevel)
    }

    func loadLevel(_ level: Int) {
        guard level < levels.count else { return }

        // Initialize block positions based on level
        // Level 1 layout for classic Huarong Dao
        // Cao Cao (2x2) at top center
        // Two vertical guards (1x2) at sides
        // etc.
        initializeBlocks(for: level)

        moves = 0
        isLevelComplete = false
    }

    private func initializeBlocks(for level: Int) {
        // Classic Huarong Dao layout
        // Block IDs: 1=CaoCao(2x2), 2=Guanyu(2x1), 3=ZhangFei(1x2), 4=ZhaoYun(1x2), 5=MaChao(1x2), 6-9=soldiers(1x1)
        // For simplicity, we'll use a grid representation

        blockPositions = [:]
        blockSizes = [:]
        blockTypes = [:]

        switch level {
        case 0:
            // Level 1 - Simple version
            // Row 0: Cao Cao (2x2) at (0,1)
            blockPositions[1] = (0, 1)
            blockSizes[1] = (2, 2)
            blockTypes[1] = 1

            // Row 1: Vertical blocks at (1,0) and (1,3)
            blockPositions[2] = (1, 0)
            blockSizes[2] = (1, 2)
            blockTypes[2] = 2

            blockPositions[3] = (1, 3)
            blockSizes[3] = (1, 2)
            blockTypes[3] = 2

            // Row 2: Horizontal blocks at (2,0) and (2,3)
            blockPositions[4] = (2, 0)
            blockSizes[4] = (2, 1)
            blockTypes[4] = 3

            blockPositions[5] = (2, 3)
            blockSizes[5] = (2, 1)
            blockTypes[5] = 3

            // Row 3: Soldier blocks
            blockPositions[6] = (3, 1)
            blockSizes[6] = (1, 1)
            blockTypes[6] = 4

            blockPositions[7] = (3, 2)
            blockSizes[7] = (1, 1)
            blockTypes[7] = 4

            // Row 4: Soldier blocks
            blockPositions[8] = (4, 1)
            blockSizes[8] = (1, 1)
            blockTypes[8] = 4

            blockPositions[9] = (4, 2)
            blockSizes[9] = (1, 1)
            blockTypes[9] = 4

        case 1:
            // Level 2
            blockPositions[1] = (0, 1)
            blockSizes[1] = (2, 2)
            blockTypes[1] = 1

            blockPositions[2] = (1, 0)
            blockSizes[2] = (1, 2)
            blockTypes[2] = 2

            blockPositions[3] = (1, 3)
            blockSizes[3] = (1, 2)
            blockTypes[3] = 2

            blockPositions[4] = (2, 0)
            blockSizes[4] = (2, 1)
            blockTypes[4] = 3

            blockPositions[5] = (3, 3)
            blockSizes[5] = (1, 2)
            blockTypes[5] = 2

            blockPositions[6] = (3, 1)
            blockSizes[6] = (1, 1)
            blockTypes[6] = 4

            blockPositions[7] = (3, 2)
            blockSizes[7] = (1, 1)
            blockTypes[7] = 4

            blockPositions[8] = (4, 1)
            blockSizes[8] = (1, 1)
            blockTypes[8] = 4

            blockPositions[9] = (4, 2)
            blockSizes[9] = (1, 1)
            blockTypes[9] = 4

        default:
            // Default to level 1
            initializeBlocks(for: 0)
        }
    }

    func moveBlock(_ blockId: Int, direction: KlotskiDirection) {
        guard let position = blockPositions[blockId],
              let size = blockSizes[blockId] else { return }

        var newRow = position.row
        var newCol = position.col

        switch direction {
        case .up: newRow -= 1
        case .down: newRow += 1
        case .left: newCol -= 1
        case .right: newCol += 1
        }

        // Check bounds
        if newRow < 0 || newCol < 0 || newRow + size.height > 5 || newCol + size.width > 4 {
            return
        }

        // Check collision with other blocks
        if isPositionOccupied(row: newRow, col: newCol, height: size.height, width: size.width, excludeBlock: blockId) {
            return
        }

        // Move the block
        blockPositions[blockId] = (newRow, newCol)
        moves += 1

        // Check win condition: Cao Cao (block 1) reaches bottom center (3,1)
        if blockId == 1 && newRow == 3 && newCol == 1 {
            isLevelComplete = true
        }
    }

    private func isPositionOccupied(row: Int, col: Int, height: Int, width: Int, excludeBlock: Int) -> Bool {
        for (blockId, position) in blockPositions {
            if blockId == excludeBlock { continue }

            let size = blockSizes[blockId]!

            // Check if the target area overlaps with any existing block
            let blockRow = position.row
            let blockCol = position.col
            let blockHeight = size.height
            let blockWidth = size.width

            // Check overlap
            if row < blockRow + blockHeight && row + height > blockRow &&
               col < blockCol + blockWidth && col + width > blockCol {
                return true
            }
        }
        return false
    }

    func getBlockAt(row: Int, col: Int) -> Int? {
        for (blockId, position) in blockPositions {
            let size = blockSizes[blockId]!
            if row >= position.row && row < position.row + size.height &&
               col >= position.col && col < position.col + size.width {
                return blockId
            }
        }
        return nil
    }

    func getBlockType(_ blockId: Int) -> Int {
        return blockTypes[blockId] ?? 4
    }

    func getBlockSize(_ blockId: Int) -> (width: Int, height: Int) {
        return blockSizes[blockId] ?? (1, 1)
    }

    func nextLevel() {
        currentLevel += 1
        if currentLevel >= levels.count {
            currentLevel = 0
        }
        startNewGame()
    }

    func previousLevel() {
        currentLevel -= 1
        if currentLevel < 0 {
            currentLevel = levels.count - 1
        }
        startNewGame()
    }
}

struct KlotskiCell {
    var type: Int = 0
}

enum KlotskiDirection {
    case up, down, left, right
}
