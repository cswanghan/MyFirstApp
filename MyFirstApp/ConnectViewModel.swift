//
//  ConnectViewModel.swift
//  MyFirstApp
//
//  Connect (Onet/Lianliankan) Game ViewModel
//

import Foundation
import SwiftUI
import Combine

// Tile types for the connect game
enum ConnectTile: Int, CaseIterable, Identifiable {
    case apple = 1
    case banana = 2
    case orange = 3
    case grape = 4
    case watermelon = 5
    case strawberry = 6
    case cherry = 7
    case peach = 8
    case pineapple = 9
    case mango = 10

    var id: Int { rawValue }

    var icon: String {
        switch self {
        case .apple: return "🍎"
        case .banana: return "🍌"
        case .orange: return "🍊"
        case .grape: return "🍇"
        case .watermelon: return "🍉"
        case .strawberry: return "🍓"
        case .cherry: return "🍒"
        case .peach: return "🍑"
        case .pineapple: return "🍍"
        case .mango: return "🥭"
        }
    }

    var color: Color {
        switch self {
        case .apple: return .red
        case .banana: return .yellow
        case .orange: return .orange
        case .grape: return .purple
        case .watermelon: return .green
        case .strawberry: return .pink
        case .cherry: return .red
        case .peach: return .orange
        case .pineapple: return .yellow
        case .mango: return .orange
        }
    }
}

struct ConnectPoint: Equatable, Hashable {
    let row: Int
    let col: Int
}

class ConnectViewModel: ObservableObject {
    @Published var board: [[ConnectTile?]] = []
    @Published var selectedTile: ConnectPoint?
    @Published var matchedTiles: Set<ConnectPoint> = []
    @Published var pathPoints: [ConnectPoint] = []
    @Published var gameOver: Bool = false
    @Published var score: Int = 0
    @Published var pairsLeft: Int = 0

    let rows = 8
    let cols = 12
    let totalPairs: Int

    init() {
        totalPairs = (rows * cols) / 2
        resetGame()
    }

    func resetGame() {
        // Create pairs of tiles
        var tiles: [ConnectTile] = []
        let numPairs = (rows * cols) / 2

        for i in 0..<numPairs {
            let tileType = ConnectTile(rawValue: (i % 10) + 1)!
            tiles.append(tileType)
            tiles.append(tileType)
        }

        // Shuffle tiles
        tiles.shuffle()

        // Fill the board
        board = Array(repeating: Array(repeating: nil, count: cols), count: rows)
        var tileIndex = 0
        for row in 0..<rows {
            for col in 0..<cols {
                board[row][col] = tiles[tileIndex]
                tileIndex += 1
            }
        }

        selectedTile = nil
        matchedTiles = []
        pathPoints = []
        gameOver = false
        score = 0
        pairsLeft = numPairs
    }

    func selectTile(row: Int, col: Int) {
        guard board[row][col] != nil else { return }
        guard !matchedTiles.contains(ConnectPoint(row: row, col: col)) else { return }

        if let selected = selectedTile {
            if selected.row == row && selected.col == col {
                // Deselect
                selectedTile = nil
                pathPoints = []
                return
            }

            // Check if same type
            if board[selected.row][selected.col] == board[row][col] {
                // Check if can connect
                if let path = findPath(from: selected, to: ConnectPoint(row: row, col: col)) {
                    // Match found
                    pathPoints = path
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                        self?.matchedTiles.insert(selected)
                        self?.matchedTiles.insert(ConnectPoint(row: row, col: col))
                        self?.selectedTile = nil
                        self?.pathPoints = []
                        self?.score += 10 * path.count
                        self?.pairsLeft -= 1

                        if self?.pairsLeft == 0 {
                            self?.gameOver = true
                        }
                    }
                    return
                }
            }

            // Different type or no path - select new tile
            selectedTile = ConnectPoint(row: row, col: col)
            pathPoints = []
        } else {
            selectedTile = ConnectPoint(row: row, col: col)
        }
    }

    func isSelected(row: Int, col: Int) -> Bool {
        guard let selected = selectedTile else { return false }
        return selected.row == row && selected.col == col
    }

    func isMatched(row: Int, col: Int) -> Bool {
        matchedTiles.contains(ConnectPoint(row: row, col: col))
    }

    func isInPath(row: Int, col: Int) -> Bool {
        pathPoints.contains(ConnectPoint(row: row, col: col))
    }

    // BFS to find path between two points
    func findPath(from start: ConnectPoint, to end: ConnectPoint) -> [ConnectPoint]? {
        var queue: [(ConnectPoint, [ConnectPoint])] = [(start, [start])]
        var visited = Set<ConnectPoint>()
        visited.insert(start)

        let directions = [
            (0, 1), (0, -1), (1, 0), (-1, 0)
        ]

        while !queue.isEmpty {
            let (current, path) = queue.removeFirst()

            if current.row == end.row && current.col == end.col {
                return path
            }

            for (dr, dc) in directions {
                let newRow = current.row + dr
                let newCol = current.col + dc
                let newPoint = ConnectPoint(row: newRow, col: newCol)

                // Check bounds (including outer boundary)
                if newRow >= -1 && newRow <= rows && newCol >= -1 && newCol <= cols {
                    if !visited.contains(newPoint) && isPassable(row: newRow, col: newCol, start: start, end: end) {
                        visited.insert(newPoint)
                        queue.append((newPoint, path + [newPoint]))
                    }
                }
            }
        }

        return nil
    }

    func isPassable(row: Int, col: Int, start: ConnectPoint, end: ConnectPoint) -> Bool {
        // Out of bounds is passable
        if row < 0 || row >= rows || col < 0 || col >= cols {
            return true
        }

        // Start and end points are passable
        if (row == start.row && col == start.col) || (row == end.row && col == end.col) {
            return true
        }

        // Already matched tiles are not passable
        if matchedTiles.contains(ConnectPoint(row: row, col: col)) {
            return false
        }

        // Empty cells are passable
        return board[row][col] == nil
    }

    func checkForAvailableMoves() -> Bool {
        // Simple check - look for any pair that can be connected
        var unmatchedPoints: [ConnectPoint] = []

        for row in 0..<rows {
            for col in 0..<cols {
                if board[row][col] != nil && !matchedTiles.contains(ConnectPoint(row: row, col: col)) {
                    unmatchedPoints.append(ConnectPoint(row: row, col: col))
                }
            }
        }

        // Check all pairs
        for i in 0..<unmatchedPoints.count {
            for j in (i + 1)..<unmatchedPoints.count {
                let p1 = unmatchedPoints[i]
                let p2 = unmatchedPoints[j]

                if board[p1.row][p1.col] == board[p2.row][p2.col] {
                    if findPath(from: p1, to: p2) != nil {
                        return true
                    }
                }
            }
        }

        return false
    }

    func shuffleRemainingTiles() {
        var remainingTiles: [ConnectTile] = []

        for row in 0..<rows {
            for col in 0..<cols {
                if let tile = board[row][col], !matchedTiles.contains(ConnectPoint(row: row, col: col)) {
                    remainingTiles.append(tile)
                }
            }
        }

        remainingTiles.shuffle()

        var index = 0
        for row in 0..<rows {
            for col in 0..<cols {
                if !matchedTiles.contains(ConnectPoint(row: row, col: col)) {
                    board[row][col] = remainingTiles[index]
                    index += 1
                }
            }
        }

        selectedTile = nil
        pathPoints = []
    }
}
