//
//  Match3AdvancedViewModel.swift
//  MyFirstApp
//
//  Match-3 Advanced Game ViewModel
//

import SwiftUI
import Combine

enum AdvancedTileType: Int, CaseIterable {
    case gem1 = 1
    case gem2 = 2
    case gem3 = 3
    case gem4 = 4
    case gem5 = 5
    case gem6 = 6
    case gem7 = 7
    case bomb = 8
    case rainbow = 9

    var icon: String {
        switch self {
        case .gem1: return "diamond.fill"
        case .gem2: return "circle.fill"
        case .gem3: return "square.fill"
        case .gem4: return "triangle.fill"
        case .gem5: return "hexagon.fill"
        case .gem6: return "star.fill"
        case .gem7: return "heart.fill"
        case .bomb: return "bolt.fill"
        case .rainbow: return "sparkles"
        }
    }

    var color: Color {
        switch self {
        case .gem1: return .red
        case .gem2: return .blue
        case .gem3: return .green
        case .gem4: return .yellow
        case .gem5: return .purple
        case .gem6: return .orange
        case .gem7: return .pink
        case .bomb: return .black
        case .rainbow: return .white
        }
    }

    static var normal: [AdvancedTileType] {
        return [.gem1, .gem2, .gem3, .gem4, .gem5, .gem6, .gem7]
    }
}

struct AdvancedTile: Identifiable {
    let id = UUID()
    var type: AdvancedTileType
    var row: Int
    var col: Int
    var isMatched: Bool = false
    var isSelected: Bool = false
    var isFalling: Bool = false
}

class Match3AdvancedViewModel: ObservableObject {
    @Published var grid: [[AdvancedTile]] = []
    @Published var score: Int = 0
    @Published var moves: Int = 30
    @Published var level: Int = 1
    @Published var selectedTile: AdvancedTile?
    @Published var isProcessing: Bool = false
    @Published var gameOver: Bool = false
    @Published var gameWon: Bool = false
    @Published var message: String = ""
    @Published var showMessage: Bool = false

    let gridSize = 8
    let targetScore = 3000

    init() {
        startNewGame()
    }

    func startNewGame() {
        grid = []
        score = 0
        moves = 30 + level * 5
        gameOver = false
        gameWon = false
        selectedTile = nil
        isProcessing = false

        // Initialize grid
        for row in 0..<gridSize {
            var rowTiles: [AdvancedTile] = []
            for col in 0..<gridSize {
                let type = AdvancedTileType.normal.randomElement()!
                rowTiles.append(AdvancedTile(type: type, row: row, col: col))
            }
            grid.append(rowTiles)
        }

        // Remove initial matches
        removeInitialMatches()
    }

    func removeInitialMatches() {
        var hasMatches = true
        while hasMatches {
            hasMatches = false
            for row in 0..<gridSize {
                for col in 0..<gridSize {
                    if checkMatchAt(row: row, col: col) {
                        hasMatches = true
                        grid[row][col].type = AdvancedTileType.normal.randomElement()!
                    }
                }
            }
        }
    }

    func checkMatchAt(row: Int, col: Int) -> Bool {
        let tile = grid[row][col]

        // Check horizontal
        if col >= 2 {
            if grid[row][col-1].type == tile.type && grid[row][col-2].type == tile.type {
                return true
            }
        }

        // Check vertical
        if row >= 2 {
            if grid[row-1][col].type == tile.type && grid[row-2][col].type == tile.type {
                return true
            }
        }

        return false
    }

    func selectTile(at row: Int, col: Int) {
        guard !isProcessing else { return }
        guard moves > 0 else { return }
        guard !gameOver && !gameWon else { return }

        if let selected = selectedTile {
            // Check if adjacent
            let rowDiff = abs(selected.row - row)
            let colDiff = abs(selected.col - col)

            if (rowDiff == 1 && colDiff == 0) || (rowDiff == 0 && colDiff == 1) {
                // Try to swap
                swapTiles(selected, with: grid[row][col])
                selectedTile = nil
            } else {
                // Deselect
                if let sRow = findTileRow(selected), let sCol = findTileCol(selected) {
                    grid[sRow][sCol].isSelected = false
                }
                selectedTile = grid[row][col]
                grid[row][col].isSelected = true
            }
        } else {
            selectedTile = grid[row][col]
            grid[row][col].isSelected = true
        }
    }

    func findTileRow(_ tile: AdvancedTile) -> Int? {
        return grid.firstIndex(where: { $0.contains(where: { $0.id == tile.id }) })
    }

    func findTileCol(_ tile: AdvancedTile) -> Int? {
        for row in 0..<gridSize {
            if let col = grid[row].firstIndex(where: { $0.id == tile.id }) {
                return col
            }
        }
        return nil
    }

    func swapTiles(_ tile1: AdvancedTile, with tile2: AdvancedTile) {
        guard let row1 = findTileRow(tile1), let col1 = findTileCol(tile1),
              let row2 = findTileRow(tile2), let col2 = findTileCol(tile2) else { return }

        // Swap in grid
        grid[row1][col1] = tile2
        grid[row2][col2] = tile1

        // Update positions
        grid[row1][col1].row = row1
        grid[row1][col1].col = col1
        grid[row2][col2].row = row2
        grid[row2][col2].col = col2

        // Check for matches
        let matches = findMatches()

        if matches.isEmpty {
            // Swap back
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                self?.grid[row1][col1] = tile1
                self?.grid[row2][col2] = tile2
                self?.grid[row1][col1].row = row1
                self?.grid[row1][col1].col = col1
                self?.grid[row2][col2].row = row2
                self?.grid[row2][col2].col = col2
            }
            showMessage("无法交换")
        } else {
            moves -= 1
            processMatches()
        }
    }

    func findMatches() -> [[AdvancedTile]] {
        var matches: [[AdvancedTile]] = []

        // Check horizontal matches
        for row in 0..<gridSize {
            var col = 0
            while col < gridSize - 2 {
                let type = grid[row][col].type
                var matchLength = 1

                while col + matchLength < gridSize && grid[row][col + matchLength].type == type {
                    matchLength += 1
                }

                if matchLength >= 3 {
                    var match: [AdvancedTile] = []
                    for i in 0..<matchLength {
                        match.append(grid[row][col + i])
                    }
                    matches.append(match)
                    col += matchLength
                } else {
                    col += 1
                }
            }
        }

        // Check vertical matches
        for col in 0..<gridSize {
            var row = 0
            while row < gridSize - 2 {
                let type = grid[row][col].type
                var matchLength = 1

                while row + matchLength < gridSize && grid[row + matchLength][col].type == type {
                    matchLength += 1
                }

                if matchLength >= 3 {
                    var match: [AdvancedTile] = []
                    for i in 0..<matchLength {
                        match.append(grid[row + i][col])
                    }
                    matches.append(match)
                    row += matchLength
                } else {
                    row += 1
                }
            }
        }

        return matches
    }

    func processMatches() {
        isProcessing = true

        let matches = findMatches()

        guard !matches.isEmpty else {
            isProcessing = false
            checkGameState()
            return
        }

        // Calculate score
        var totalMatches = 0
        for match in matches {
            totalMatches += match.count
            let points = match.count * match.count * 10
            score += points
        }

        if totalMatches > 3 {
            showMessage("太好了！+\(totalMatches * 100) 分")
        }

        // Mark matched tiles
        for match in matches {
            for tile in match {
                if let row = findTileRow(tile), let col = findTileCol(tile) {
                    grid[row][col].isMatched = true
                }
            }
        }

        // Remove matched tiles and drop
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.removeAndDrop()
        }
    }

    func removeAndDrop() {
        // Remove matched tiles
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if grid[row][col].isMatched {
                    grid[row][col].type = AdvancedTileType.normal.randomElement()!
                    grid[row][col].isMatched = false
                }
            }
        }

        // Check for chain reactions
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            let newMatches = self?.findMatches() ?? []
            if !newMatches.isEmpty {
                self?.processMatches()
            } else {
                self?.isProcessing = false
                self?.checkGameState()
            }
        }
    }

    func checkGameState() {
        if score >= targetScore {
            gameWon = true
            showMessage("恭喜过关！进入下一关")
        } else if moves <= 0 {
            gameOver = true
        }
    }

    func nextLevel() {
        level += 1
        startNewGame()
    }

    func showMessage(_ msg: String) {
        message = msg
        showMessage = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.showMessage = false
        }
    }
}
