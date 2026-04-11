//
//  MazeViewModel.swift
//  MyFirstApp
//
//  Maze Game ViewModel
//

import SwiftUI
import Combine

class MazeViewModel: ObservableObject {
    @Published var maze: [[Int]] = []
    @Published var mazeWidth: Int = 15
    @Published var mazeHeight: Int = 15
    @Published var playerRow: Int = 0
    @Published var playerCol: Int = 0
    @Published var goalRow: Int = 0
    @Published var goalCol: Int = 0
    @Published var moves: Int = 0
    @Published var elapsedTime: Int = 0
    @Published var currentLevel: Int = 1
    @Published var hasWon: Bool = false
    @Published var gameStarted: Bool = false

    private var timer: Timer?

    var formattedTime: String {
        let minutes = elapsedTime / 60
        let seconds = elapsedTime % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    func generateMaze() {
        // Increase difficulty with level
        mazeWidth = 11 + currentLevel * 2
        mazeHeight = 11 + currentLevel * 2

        // Ensure odd dimensions for proper maze generation
        if mazeWidth % 2 == 0 { mazeWidth += 1 }
        if mazeHeight % 2 == 0 { mazeHeight += 1 }

        // Initialize maze with walls
        maze = Array(repeating: Array(repeating: 1, count: mazeWidth), count: mazeHeight)

        // Generate maze using recursive backtracking
        generateMazeDFS(row: 1, col: 1)

        // Set player start position
        playerRow = 1
        playerCol = 1
        maze[playerRow][playerCol] = 0

        // Set goal position (far from start)
        goalRow = mazeHeight - 2
        goalCol = mazeWidth - 2
        maze[goalRow][goalCol] = 0

        // Reset game state
        moves = 0
        elapsedTime = 0
        hasWon = false
        gameStarted = true

        // Start timer
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.elapsedTime += 1
        }
    }

    private func generateMazeDFS(row: Int, col: Int) {
        maze[row][col] = 0

        let directions: [(Int, Int)] = [(0, 2), (2, 0), (0, -2), (-2, 0)]
        var shuffled = directions.shuffled()

        for (dr, dc) in shuffled {
            let newRow = row + dr
            let newCol = col + dc

            if newRow > 0 && newRow < mazeHeight - 1 &&
               newCol > 0 && newCol < mazeWidth - 1 &&
               maze[newRow][newCol] == 1 {
                // Carve through wall
                maze[row + dr/2][col + dc/2] = 0
                generateMazeDFS(row: newRow, col: newCol)
            }
        }
    }

    func move(direction: Direction) {
        guard gameStarted, !hasWon else { return }

        var newRow = playerRow
        var newCol = playerCol

        switch direction {
        case .up:
            newRow -= 1
        case .down:
            newRow += 1
        case .left:
            newCol -= 1
        case .right:
            newCol += 1
        }

        // Check if move is valid
        if newRow >= 0 && newRow < mazeHeight &&
           newCol >= 0 && newCol < mazeWidth &&
           maze[newRow][newCol] == 0 {
            playerRow = newRow
            playerCol = newCol
            moves += 1

            // Check win condition
            if playerRow == goalRow && playerCol == goalCol {
                hasWon = true
                timer?.invalidate()
            }
        }
    }

    func nextLevel() {
        currentLevel += 1
        generateMaze()
    }

    func stopGame() {
        timer?.invalidate()
    }
}

enum Direction {
    case up, down, left, right
}
