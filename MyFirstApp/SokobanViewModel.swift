//
//  SokobanViewModel.swift
//  MyFirstApp
//
//  Sokoban Game ViewModel
//

import SwiftUI
import Combine

class SokobanViewModel: ObservableObject {
    @Published var grid: [[SokobanCell]] = []
    @Published var playerPosition: (row: Int, col: Int) = (0, 0)
    @Published var moves: Int = 0
    @Published var isLevelComplete: Bool = false
    @Published var currentLevel: Int = 0

    // Level definitions: 0=empty, 1=wall, 2=box, 3=goal, 4=player, 5=box on goal, 6=player on goal
    let levels: [[[Int]]] = [
        // Level 1 - Simple
        [
            [1,1,1,1,1,1,1],
            [1,0,0,0,0,0,1],
            [1,0,4,2,0,3,1],
            [1,0,0,0,0,0,1],
            [1,1,1,1,1,1,1]
        ],
        // Level 2
        [
            [1,1,1,1,1,1,1],
            [1,3,0,0,1,0,1],
            [1,0,2,0,1,0,1],
            [1,0,2,4,0,0,1],
            [1,0,0,3,0,0,1],
            [1,1,1,1,1,1,1]
        ],
        // Level 3
        [
            [1,1,1,1,1,1,1,1],
            [1,1,1,0,0,0,1,1],
            [1,3,4,2,0,0,1,1],
            [1,1,1,0,2,3,1,1],
            [1,3,1,1,2,0,1,1],
            [1,0,1,0,3,0,0,1],
            [1,2,0,5,0,0,2,1],
            [1,1,1,1,1,1,1,1]
        ]
    ]

    init() {
        startNewGame()
    }

    func startNewGame() {
        loadLevel(currentLevel)
    }

    func loadLevel(_ level: Int) {
        guard level < levels.count else {
            currentLevel = 0
            loadLevel(0)
            return
        }

        let levelData = levels[level]
        grid = []

        for (row, rowData) in levelData.enumerated() {
            var gridRow: [SokobanCell] = []
            for (col, value) in rowData.enumerated() {
                var cell = SokobanCell()
                cell.isWall = (value == 1)
                cell.isBox = (value == 2 || value == 5)
                cell.isGoal = (value == 3 || value == 5 || value == 6)
                cell.isPlayer = (value == 4 || value == 6)
                gridRow.append(cell)

                if cell.isPlayer {
                    playerPosition = (row, col)
                }
            }
            grid.append(gridRow)
        }

        moves = 0
        isLevelComplete = false
    }

    func movePlayer(direction: SokobanDirection) {
        guard !isLevelComplete else { return }

        let (newRow, newCol) = getNextPosition(from: playerPosition, direction: direction)

        guard isValidPosition(row: newRow, col: newCol) else { return }

        let targetCell = grid[newRow][newCol]

        // Check if moving into wall
        if targetCell.isWall { return }

        // Check if moving into box
        if targetCell.isBox {
            let (boxNewRow, boxNewCol) = getNextPosition(from: (newRow, newCol), direction: direction)

            guard isValidPosition(row: boxNewRow, col: boxNewCol) else { return }

            let boxTargetCell = grid[boxNewRow][boxNewCol]

            // Can't push box into wall or another box
            if boxTargetCell.isWall || boxTargetCell.isBox { return }

            // Move box
            grid[boxNewRow][boxNewCol].isBox = true
            grid[newRow][newCol].isBox = false

            // Check if box is on goal
            if boxTargetCell.isGoal {
                grid[boxNewRow][boxNewCol].isGoal = true
            }
        }

        // Move player
        grid[playerPosition.row][playerPosition.col].isPlayer = false
        grid[newRow][newCol].isPlayer = true
        playerPosition = (newRow, newCol)

        moves += 1

        checkWin()
    }

    private func getNextPosition(from position: (row: Int, col: Int), direction: SokobanDirection) -> (row: Int, col: Int) {
        switch direction {
        case .up:
            return (position.row - 1, position.col)
        case .down:
            return (position.row + 1, position.col)
        case .left:
            return (position.row, position.col - 1)
        case .right:
            return (position.row, position.col + 1)
        }
    }

    private func isValidPosition(row: Int, col: Int) -> Bool {
        return row >= 0 && row < grid.count && col >= 0 && col < grid[0].count
    }

    private func checkWin() {
        var allGoalsCovered = true

        for row in grid {
            for cell in row {
                if cell.isGoal && !cell.isBox {
                    allGoalsCovered = false
                    break
                }
            }
        }

        if allGoalsCovered {
            isLevelComplete = true
        }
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

struct SokobanCell: Identifiable {
    let id = UUID()
    var isWall: Bool = false
    var isBox: Bool = false
    var isGoal: Bool = false
    var isPlayer: Bool = false
}

enum SokobanDirection {
    case up, down, left, right
}
