//
//  DiamondViewModel.swift
//  MyFirstApp
//
//  Diamond Match-3 Game ViewModel
//

import SwiftUI
import Combine

class DiamondViewModel: ObservableObject {
    @Published var board: [[Int]]
    @Published var score: Int = 0
    @Published var moves: Int = 30
    @Published var isGameOver: Bool = false
    @Published var selectedTile: (row: Int, col: Int)?
    @Published var animatingTiles: Set<String> = []

    private let rows = 8
    private let cols = 8
    private let gemTypes = 6

    var canMove: Bool {
        return moves > 0 && hasValidMoves()
    }

    init() {
        self.board = Array(repeating: Array(repeating: 0, count: cols), count: rows)
        startNewGame()
    }

    func startNewGame() {
        score = 0
        moves = 30
        isGameOver = false
        selectedTile = nil
        animatingTiles.removeAll()

        for row in 0..<rows {
            for col in 0..<cols {
                board[row][col] = Int.random(in: 1...gemTypes)
            }
        }

        // 消除初始匹配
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
                    // 没有匹配，换回来
                    swapTiles(selected.row, selected.col, row, col)
                    moves += 1
                }
            } else {
                selectedTile = (row, col)
            }
        } else {
            selectedTile = (row, col)
        }

        checkGameOver()
    }

    func isSelected(row: Int, col: Int) -> Bool {
        guard let selected = selectedTile else { return false }
        return selected.row == row && selected.col == col
    }

    func getColor(_ value: Int) -> Color {
        switch value {
        case 1: return Color(red: 0.0, green: 0.8, blue: 0.8)  // 青色
        case 2: return Color(red: 1.0, green: 0.84, blue: 0.0)  // 金色
        case 3: return Color(red: 0.8, green: 0.2, blue: 0.2)  // 红色
        case 4: return Color(red: 0.6, green: 0.2, blue: 0.8)  // 紫色
        case 5: return Color(red: 0.2, green: 0.8, blue: 0.2)   // 绿色
        case 6: return Color(red: 0.2, green: 0.4, blue: 1.0)   // 蓝色
        default: return .clear
        }
    }

    func getGemIcon(_ value: Int) -> String {
        switch value {
        case 1: return "diamond"
        case 2: return "star.fill"
        case 3: return "heart.fill"
        case 4: return "hexagon.fill"
        case 5: return "leaf.fill"
        case 6: return "circle.fill"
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

        // 计算分数：每个匹配的宝石10分，连排加分
        let points = matched.count * 10 + (matched.count > 3 ? (matched.count - 3) * 20 : 0)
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
                newCol.insert(Int.random(in: 1...gemTypes), at: 0)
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
                    // 尝试交换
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

    private func checkGameOver() {
        if moves <= 0 {
            isGameOver = true
        }
    }
}
