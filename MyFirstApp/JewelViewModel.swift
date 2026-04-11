//
//  JewelViewModel.swift
//  MyFirstApp
//
//  Jewel Match-3 Game ViewModel
//

import SwiftUI
import Combine

class JewelViewModel: ObservableObject {
    @Published var board: [[Int]]
    @Published var score: Int = 0
    @Published var level: Int = 1
    @Published var targetScore: Int = 1000
    @Published var moves: Int = 20
    @Published var isGameOver: Bool = false
    @Published var isLevelComplete: Bool = false
    @Published var selectedTile: (row: Int, col: Int)?
    @Published var animatingTiles: Set<String> = []

    private let rows = 8
    private let cols = 8
    private let jewelTypes = 7

    var canMove: Bool {
        return moves > 0 && hasValidMoves()
    }

    init() {
        self.board = Array(repeating: Array(repeating: 0, count: cols), count: rows)
        startNewGame()
    }

    func startNewGame() {
        score = 0
        moves = 20
        isGameOver = false
        isLevelComplete = false
        selectedTile = nil
        animatingTiles.removeAll()
        targetScore = level * 1000

        for row in 0..<rows {
            for col in 0..<cols {
                board[row][col] = Int.random(in: 1...jewelTypes)
            }
        }

        eliminateInitialMatches()
    }

    func selectTile(row: Int, col: Int) {
        guard moves > 0 && board[row][col] > 0 else { return }

        if let selected = selectedTile {
            if selected.row == row && selected.col == col {
                selectedTile = nil
            } else if isAdjacent(selected.row, selected.col, row, col) {
                swapTiles(selected.row, selected.col, row, col)
                selectedTile = nil
                moves -= 1

                if !checkAndClearMatches() {
                    swapTiles(selected.row, selected.col, row, col)
                    moves += 1
                }
            } else {
                selectedTile = (row, col)
            }
        } else {
            selectedTile = (row, col)
        }

        checkGameState()
    }

    func isSelected(row: Int, col: Int) -> Bool {
        guard let selected = selectedTile else { return false }
        return selected.row == row && selected.col == col
    }

    func getColor(_ value: Int) -> Color {
        switch value {
        case 1: return Color(red: 1.0, green: 0.0, blue: 0.0)     // 红宝石
        case 2: return Color(red: 0.0, green: 1.0, blue: 0.0)     // 绿宝石
        case 3: return Color(red: 0.0, green: 0.0, blue: 1.0)     // 蓝宝石
        case 4: return Color(red: 1.0, green: 1.0, blue: 0.0)     // 黄宝石
        case 5: return Color(red: 1.0, green: 0.5, blue: 0.0)     // 橙宝石
        case 6: return Color(red: 0.5, green: 0.0, blue: 1.0)     // 紫宝石
        case 7: return Color(red: 0.0, green: 1.0, blue: 1.0)     // 白宝石
        default: return .clear
        }
    }

    func getJewelIcon(_ value: Int) -> String {
        switch value {
        case 1: return "circle.fill"
        case 2: return "diamond.fill"
        case 3: return "square.fill"
        case 4: return "triangle.fill"
        case 5: return "hexagon.fill"
        case 6: return "star.fill"
        case 7: return "pentagon.fill"
        default: return ""
        }
    }

    private func isAdjacent(_ r1: Int, _ c1: Int, _ r2: Int, _ c2: Int) -> Bool {
        return (abs(r1 - r2) == 1 && c1 == c2) || (abs(c1 - c2) == 1 && r1 == r2)
    }

    private func swapTiles(_ r1: Int, _ c1: Int, _ r2: Int, _ c2: Int) {
        let temp = board[r1][c1]
        board[r1][c1] = board[r2][c2]
        board[r2][c2] = temp
    }

    @discardableResult
    private func checkAndClearMatches() -> Bool {
        let matched = findMatches()

        if matched.isEmpty {
            return false
        }

        // 计算分数
        var points = matched.count * 15
        if matched.count >= 4 {
            points += (matched.count - 3) * 25  // 4连以上额外加分
        }
        score += points

        for (row, col) in matched {
            animatingTiles.insert("\(row)-\(col)")
            board[row][col] = 0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.animatingTiles.removeAll()
            self?.dropTiles()
            self?.checkAndClearMatches()
        }

        return true
    }

    private func findMatches() -> [(Int, Int)] {
        var matched = Set<String>()

        // 水平匹配
        for row in 0..<rows {
            var count = 1
            for col in 1..<cols {
                if board[row][col] > 0 && board[row][col] == board[row][col-1] {
                    count += 1
                } else {
                    if count >= 3 {
                        for i in 0..<count {
                            matched.insert("\(row)-\(col-1-i)")
                        }
                    }
                    count = 1
                }
            }
            if count >= 3 {
                for i in 0..<count {
                    matched.insert("\(row)-\(cols-1-i)")
                }
            }
        }

        // 垂直匹配
        for col in 0..<cols {
            var count = 1
            for row in 1..<rows {
                if board[row][col] > 0 && board[row][col] == board[row-1][col] {
                    count += 1
                } else {
                    if count >= 3 {
                        for i in 0..<count {
                            matched.insert("\(row-1-i)-\(col)")
                        }
                    }
                    count = 1
                }
            }
            if count >= 3 {
                for i in 0..<count {
                    matched.insert("\(rows-1-i)-\(col)")
                }
            }
        }

        return matched.map { key in
            let parts = key.split(separator: "-")
            return (Int(parts[0])!, Int(parts[1])!)
        }
    }

    private func dropTiles() {
        for col in 0..<cols {
            var newCol: [Int] = []
            for row in 0..<rows {
                if board[row][col] > 0 {
                    newCol.append(board[row][col])
                }
            }

            while newCol.count < rows {
                newCol.insert(Int.random(in: 1...jewelTypes), at: 0)
            }

            for row in 0..<rows {
                board[row][col] = newCol[row]
            }
        }
    }

    private func eliminateInitialMatches() {
        var hasMatches = true
        while hasMatches {
            hasMatches = checkAndClearMatches()
            if hasMatches {
                Thread.sleep(forTimeInterval: 0.35)
            }
        }
    }

    private func hasValidMoves() -> Bool {
        for row in 0..<rows {
            for col in 0..<cols-1 {
                if board[row][col] > 0 {
                    swapTiles(row, col, row, col + 1)
                    let hasMatch = !findMatches().isEmpty
                    swapTiles(row, col, row, col + 1)
                    if hasMatch { return true }
                }
            }
        }

        for col in 0..<cols {
            for row in 0..<rows-1 {
                if board[row][col] > 0 {
                    swapTiles(row, col, row + 1, col)
                    let hasMatch = !findMatches().isEmpty
                    swapTiles(row, col, row + 1, col)
                    if hasMatch { return true }
                }
            }
        }

        return false
    }

    private func checkGameState() {
        // 检查是否过关
        if score >= targetScore {
            isLevelComplete = true
        }

        // 检查是否游戏结束
        if moves <= 0 {
            isGameOver = true
        }
    }

    func nextLevel() {
        level += 1
        startNewGame()
    }
}
