//
//  GameViewModel.swift
//  MyFirstApp
//
//  Game logic and state management
//

import Foundation
import SwiftUI
import Combine

enum GameDirection {
    case up, down, left, right
}

enum GameStatus {
    case playing
    case won
    case lost
}

@MainActor
class GameViewModel: ObservableObject {
    @Published var tiles: [[GameTile?]] = Array(repeating: Array(repeating: nil, count: GameConstants.gridSize), count: GameConstants.gridSize)
    @Published var score: Int = 0
    @Published var bestScore: Int = 0
    @Published var gameStatus: GameStatus = .playing
    @Published var showGameOver: Bool = false

    private var gameHistory: [[[Int?]]] = []
    private var scoreHistory: [Int] = []

    private let settings = SettingsManager.shared

    init() {
        loadBestScore()
    }

    // MARK: - Game Control

    func startNewGame() {
        tiles = Array(repeating: Array(repeating: nil, count: GameConstants.gridSize), count: GameConstants.gridSize)
        score = 0
        gameStatus = .playing
        gameHistory.removeAll()
        scoreHistory.removeAll()

        addRandomTile()
        addRandomTile()
        saveGameState()
    }

    func restart() {
        startNewGame()
    }

    // MARK: - Move Logic

    func move(direction: GameDirection) {
        guard gameStatus == .playing else { return }

        // Save state before move
        saveStateForUndo()

        // Create a copy to detect changes
        let oldTiles = copyTiles()

        var moved = false

        switch direction {
        case .up:
            moved = moveUp()
        case .down:
            moved = moveDown()
        case .left:
            moved = moveLeft()
        case .right:
            moved = moveRight()
        }

        // Check if anything changed
        let changed = hasChanged(oldTiles: oldTiles, newTiles: tiles)

        if changed {
            addRandomTile()
            updateGameStatus()
            saveGameState()
            updateBestScore()
            triggerHapticFeedback()
        } else {
            // Undo the saved state since no move happened
            if !gameHistory.isEmpty {
                gameHistory.removeLast()
                scoreHistory.removeLast()
            }
        }
    }

    private func copyTiles() -> [[Int?]] {
        var copy: [[Int?]] = Array(repeating: Array(repeating: nil, count: GameConstants.gridSize), count: GameConstants.gridSize)
        for row in 0..<GameConstants.gridSize {
            for col in 0..<GameConstants.gridSize {
                copy[row][col] = tiles[row][col]?.value
            }
        }
        return copy
    }

    private func hasChanged(oldTiles: [[Int?]], newTiles: [[GameTile?]]) -> Bool {
        for row in 0..<GameConstants.gridSize {
            for col in 0..<GameConstants.gridSize {
                let oldValue = oldTiles[row][col]
                let newValue = newTiles[row][col]?.value
                if oldValue != newValue {
                    return true
                }
            }
        }
        return false
    }

    private func moveUp() -> Bool {
        var anyMoved = false

        for col in 0..<GameConstants.gridSize {
            // Get non-nil values from column
            var values: [Int] = []
            for row in 0..<GameConstants.gridSize {
                if let tile = tiles[row][col] {
                    values.append(tile.value)
                }
            }

            // Process the values
            let (newValues, moved) = mergeLine(values)
            if moved { anyMoved = true }

            // Write back
            for row in 0..<GameConstants.gridSize {
                if row < newValues.count {
                    if tiles[row][col] == nil || tiles[row][col]?.value != newValues[row] {
                        if newValues[row] != 0 {
                            tiles[row][col] = GameTile(value: newValues[row], row: row, column: col)
                        } else {
                            tiles[row][col] = nil
                        }
                    }
                } else {
                    tiles[row][col] = nil
                }
            }
        }

        return anyMoved
    }

    private func moveDown() -> Bool {
        var anyMoved = false

        for col in 0..<GameConstants.gridSize {
            var values: [Int] = []
            for row in (0..<GameConstants.gridSize).reversed() {
                if let tile = tiles[row][col] {
                    values.append(tile.value)
                }
            }

            let (newValues, moved) = mergeLine(values)
            if moved { anyMoved = true }

            // Write back
            for (index, row) in (0..<GameConstants.gridSize).reversed().enumerated() {
                if index < newValues.count {
                    if newValues[index] != 0 {
                        tiles[row][col] = GameTile(value: newValues[index], row: row, column: col)
                    } else {
                        tiles[row][col] = nil
                    }
                } else {
                    tiles[row][col] = nil
                }
            }
        }

        return anyMoved
    }

    private func moveLeft() -> Bool {
        var anyMoved = false

        for row in 0..<GameConstants.gridSize {
            var values: [Int] = []
            for col in 0..<GameConstants.gridSize {
                if let tile = tiles[row][col] {
                    values.append(tile.value)
                }
            }

            let (newValues, moved) = mergeLine(values)
            if moved { anyMoved = true }

            // Write back
            for col in 0..<GameConstants.gridSize {
                if col < newValues.count {
                    if newValues[col] != 0 {
                        tiles[row][col] = GameTile(value: newValues[col], row: row, column: col)
                    } else {
                        tiles[row][col] = nil
                    }
                } else {
                    tiles[row][col] = nil
                }
            }
        }

        return anyMoved
    }

    private func moveRight() -> Bool {
        var anyMoved = false

        for row in 0..<GameConstants.gridSize {
            var values: [Int] = []
            for col in (0..<GameConstants.gridSize).reversed() {
                if let tile = tiles[row][col] {
                    values.append(tile.value)
                }
            }

            let (newValues, moved) = mergeLine(values)
            if moved { anyMoved = true }

            // Write back (reverse back)
            for (index, col) in (0..<GameConstants.gridSize).reversed().enumerated() {
                if index < newValues.count {
                    if newValues[index] != 0 {
                        tiles[row][col] = GameTile(value: newValues[index], row: row, column: col)
                    } else {
                        tiles[row][col] = nil
                    }
                } else {
                    tiles[row][col] = nil
                }
            }
        }

        return anyMoved
    }

    // Merge line values and return new values and whether any change happened
    private func mergeLine(_ values: [Int]) -> ([Int], Bool) {
        var result: [Int] = []
        var merged = false
        var skipNext = false

        for i in 0..<values.count {
            if skipNext {
                skipNext = false
                continue
            }

            if i + 1 < values.count && values[i] == values[i + 1] {
                // Merge
                let newValue = values[i] * 2
                score += newValue
                merged = true
                result.append(newValue)
                skipNext = true
            } else {
                result.append(values[i])
            }
        }

        // Pad with zeros
        while result.count < GameConstants.gridSize {
            result.append(0)
        }

        return (result, merged)
    }

    // MARK: - Tile Management

    private func addRandomTile() {
        var emptyCells: [(Int, Int)] = []

        for row in 0..<GameConstants.gridSize {
            for column in 0..<GameConstants.gridSize {
                if tiles[row][column] == nil {
                    emptyCells.append((row, column))
                }
            }
        }

        guard !emptyCells.isEmpty else { return }

        let randomCell = emptyCells.randomElement()!
        let value = Int.random(in: 0..<10) < 9 ? 2 : 4

        var newTile = GameTile(value: value, row: randomCell.0, column: randomCell.1)
        newTile.isNew = true

        tiles[randomCell.0][randomCell.1] = newTile
    }

    // MARK: - Undo

    private func saveStateForUndo() {
        var tilesCopy = copyTiles()
        gameHistory.append(tilesCopy)
        scoreHistory.append(score)

        if gameHistory.count > 100 {
            gameHistory.removeFirst()
            scoreHistory.removeFirst()
        }
    }

    func undo() {
        guard !gameHistory.isEmpty else { return }

        let savedTiles = gameHistory.removeLast()
        score = scoreHistory.removeLast()

        // Restore tiles
        for row in 0..<GameConstants.gridSize {
            for col in 0..<GameConstants.gridSize {
                if let value = savedTiles[row][col], value != 0 {
                    tiles[row][col] = GameTile(value: value, row: row, column: col)
                } else {
                    tiles[row][col] = nil
                }
            }
        }

        gameStatus = .playing
        showGameOver = false

        saveGameState()
    }

    var canUndo: Bool {
        !gameHistory.isEmpty
    }

    // MARK: - Game Status

    private func updateGameStatus() {
        // Check for win
        for row in 0..<GameConstants.gridSize {
            for column in 0..<GameConstants.gridSize {
                if let tile = tiles[row][column], tile.value == 2048 {
                    if gameStatus != .won {
                        gameStatus = .won
                        showGameOver = true
                        triggerWinFeedback()
                        return
                    }
                }
            }
        }

        // Check for loss
        if isGameOver() {
            gameStatus = .lost
            showGameOver = true
            triggerLossFeedback()
        }
    }

    private func isGameOver() -> Bool {
        // Check for empty cells
        for row in 0..<GameConstants.gridSize {
            for column in 0..<GameConstants.gridSize {
                if tiles[row][column] == nil {
                    return false
                }
            }
        }

        // Check for possible merges
        for row in 0..<GameConstants.gridSize {
            for column in 0..<GameConstants.gridSize {
                guard let currentTile = tiles[row][column] else { continue }
                let currentValue = currentTile.value

                // Check right
                if column + 1 < GameConstants.gridSize {
                    if tiles[row][column + 1]?.value == currentValue {
                        return false
                    }
                }

                // Check down
                if row + 1 < GameConstants.gridSize {
                    if tiles[row + 1][column]?.value == currentValue {
                        return false
                    }
                }
            }
        }

        return true
    }

    // MARK: - Best Score

    private func loadBestScore() {
        bestScore = UserDefaults.standard.integer(forKey: UserDefaultsKeys.bestScore)
    }

    private func updateBestScore() {
        if score > bestScore {
            bestScore = score
            UserDefaults.standard.set(bestScore, forKey: UserDefaultsKeys.bestScore)
            NotificationCenter.default.post(name: .bestScoreDidChange, object: nil)
        }
    }

    // MARK: - Persistence

    private func saveGameState() {
        var tileValues: [[Int?]] = Array(repeating: Array(repeating: nil, count: GameConstants.gridSize), count: GameConstants.gridSize)
        for row in 0..<GameConstants.gridSize {
            for column in 0..<GameConstants.gridSize {
                tileValues[row][column] = tiles[row][column]?.value
            }
        }

        if let data = try? JSONEncoder().encode(tileValues) {
            UserDefaults.standard.set(data, forKey: UserDefaultsKeys.gameState)
        }

        UserDefaults.standard.set(score, forKey: "currentScore")
    }

    private func loadGameState() {
        loadBestScore()

        guard let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.gameState),
              let tileValues = try? JSONDecoder().decode([[Int?]].self, from: data) else {
            startNewGame()
            return
        }

        score = UserDefaults.standard.integer(forKey: "currentScore")

        for row in 0..<GameConstants.gridSize {
            for column in 0..<GameConstants.gridSize {
                if let value = tileValues[row][column] {
                    tiles[row][column] = GameTile(value: value, row: row, column: column)
                } else {
                    tiles[row][column] = nil
                }
            }
        }
    }

    // MARK: - Haptic Feedback

    private func triggerHapticFeedback() {
        guard settings.vibrationEnabled else { return }

        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    private func triggerWinFeedback() {
        guard settings.vibrationEnabled else { return }

        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    private func triggerLossFeedback() {
        guard settings.vibrationEnabled else { return }

        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }

    // MARK: - Helper

    func getTile(at row: Int, column: Int) -> GameTile? {
        guard row >= 0 && row < GameConstants.gridSize && column >= 0 && column < GameConstants.gridSize else {
            return nil
        }
        return tiles[row][column]
    }
}
