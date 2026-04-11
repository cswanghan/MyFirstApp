//
//  PopStarViewModel.swift
//  MyFirstApp
//
//  PopStar Game ViewModel
//

import SwiftUI
import Combine

class PopStarViewModel: ObservableObject {
    @Published var board: [[Int]]
    @Published var score: Int = 0
    @Published var isGameOver: Bool = false
    @Published var selectedTile: (row: Int, col: Int)?
    @Published var animatingTiles: Set<String> = []
    @Published var combo: Int = 0

    private let rows = 10
    private let cols = 10
    private let starColors = 5
    private var comboCounter = 0

    var canMove: Bool {
        return hasValidMoves()
    }

    init() {
        self.board = Array(repeating: Array(repeating: 0, count: cols), count: rows)
        startNewGame()
    }

    func startNewGame() {
        score = 0
        isGameOver = false
        selectedTile = nil
        combo = 0
        comboCounter = 0

        for row in 0..<rows {
            for col in 0..<cols {
                board[row][col] = Int.random(in: 1...starColors)
            }
        }

        // 消除初始的匹配
        eliminateMatches()
    }

    func selectTile(row: Int, col: Int) {
        guard board[row][col] > 0 else { return }

        if let selected = selectedTile {
            if selected.row == row && selected.col == col {
                // 取消选择
                selectedTile = nil
            } else if isAdjacent(selected.row, selected.col, row, col) {
                // 交换
                swapTiles(selected.row, selected.col, row, col)
                selectedTile = nil

                // 检查是否有匹配
                if !checkAndClearMatches() {
                    // 没有匹配，换回来
                    swapTiles(selected.row, selected.col, row, col)
                }
            } else {
                // 选择新的
                selectedTile = (row, col)
            }
        } else {
            selectedTile = (row, col)
        }
    }

    func isSelected(row: Int, col: Int) -> Bool {
        guard let selected = selectedTile else { return false }
        return selected.row == row && selected.col == col
    }

    func getColor(_ value: Int) -> Color {
        switch value {
        case 1: return .red
        case 2: return .blue
        case 3: return .green
        case 4: return .yellow
        case 5: return .purple
        default: return .clear
        }
    }

    func getStarIcon(_ value: Int) -> String {
        return "star.fill"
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
        var matched = findMatches()

        if matched.isEmpty {
            return false
        }

        comboCounter += 1
        combo = comboCounter

        // 计算分数：连击数 * 匹配的星星数量
        let points = matched.count * matched.count * comboCounter
        score += points

        // 标记动画
        for (row, col) in matched {
            animatingTiles.insert("\(row)-\(col)")
            board[row][col] = 0
        }

        // 延迟下落
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.animatingTiles.removeAll()
            self?.dropTiles()
            self?.eliminateMatches()
        }

        return true
    }

    private func findMatches() -> [(Int, Int)] {
        var matched = Set<String>()

        // 检查水平匹配
        for row in 0..<rows {
            var count = 1
            for col in 1..<cols {
                if board[row][col] > 0 && board[row][col] == board[row][col-1] {
                    count += 1
                } else {
                    if count >= 2 {
                        for i in 0..<count {
                            matched.insert("\(row)-\(col-1-i)")
                        }
                    }
                    count = 1
                }
            }
            if count >= 2 {
                for i in 0..<count {
                    matched.insert("\(row)-\(cols-1-i)")
                }
            }
        }

        // 检查垂直匹配
        for col in 0..<cols {
            var count = 1
            for row in 1..<rows {
                if board[row][col] > 0 && board[row][col] == board[row-1][col] {
                    count += 1
                } else {
                    if count >= 2 {
                        for i in 0..<count {
                            matched.insert("\(row-1-i)-\(col)")
                        }
                    }
                    count = 1
                }
            }
            if count >= 2 {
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

            // 补充新星星
            while newCol.count < rows {
                newCol.insert(Int.random(in: 1...starColors), at: 0)
            }

            for row in 0..<rows {
                board[row][col] = newCol[row]
            }
        }

        // 重置连击
        comboCounter = 0
        combo = 0
    }

    private func eliminateMatches() {
        // 递归消除直到没有匹配
        while checkAndClearMatches() {
            // 等待动画完成
            Thread.sleep(forTimeInterval: 0.35)
        }

        // 检查是否有有效移动
        if !hasValidMoves() && !boardIsEmpty() {
            isGameOver = true
        }
    }

    private func hasValidMoves() -> Bool {
        // 检查是否有相邻的相同颜色
        for row in 0..<rows {
            for col in 0..<cols-1 {
                if board[row][col] == board[row][col+1] && board[row][col] > 0 {
                    return true
                }
            }
        }

        for col in 0..<cols {
            for row in 0..<rows-1 {
                if board[row][col] == board[row+1][col] && board[row][col] > 0 {
                    return true
                }
            }
        }

        return false
    }

    private func boardIsEmpty() -> Bool {
        for row in 0..<rows {
            for col in 0..<cols {
                if board[row][col] > 0 {
                    return false
                }
            }
        }
        return true
    }
}
