//
//  GomokuViewModel.swift
//  MyFirstApp
//
//  Gomoku Game ViewModel
//

import Foundation
import SwiftUI
import Combine

enum GomokuPlayer: String {
    case black = "黑棋"
    case white = "白棋"

    var color: Color {
        switch self {
        case .black: return .black
        case .white: return .white
        }
    }

    var next: GomokuPlayer {
        switch self {
        case .black: return .white
        case .white: return .black
        }
    }
}

class GomokuViewModel: ObservableObject {
    @Published var board: [[GomokuPlayer?]] = []
    @Published var currentPlayer: GomokuPlayer = .black
    @Published var gameOver: Bool = false
    @Published var winner: GomokuPlayer?
    @Published var winningLine: [(Int, Int)] = []

    let boardSize = 15
    let winCount = 5

    init() {
        resetGame()
    }

    func resetGame() {
        board = Array(repeating: Array(repeating: nil, count: boardSize), count: boardSize)
        currentPlayer = .black
        gameOver = false
        winner = nil
        winningLine = []
    }

    func makeMove(row: Int, col: Int) {
        guard !gameOver else { return }
        guard board[row][col] == nil else { return }

        board[row][col] = currentPlayer

        if checkWin(row: row, col: col) {
            gameOver = true
            winner = currentPlayer
        } else {
            currentPlayer = currentPlayer.next
        }
    }

    func checkWin(row: Int, col: Int) -> Bool {
        let player = board[row][col]!

        // Check all four directions
        let directions = [(0, 1), (1, 0), (1, 1), (1, -1)]

        for (dx, dy) in directions {
            var count = 1
            var line = [(row, col)]

            // Positive direction
            var r = row + dx
            var c = col + dy
            while r >= 0 && r < boardSize && c >= 0 && c < boardSize && board[r][c] == player {
                count += 1
                line.append((r, c))
                r += dx
                c += dy
            }

            // Negative direction
            r = row - dx
            c = col - dy
            while r >= 0 && r < boardSize && c >= 0 && c < boardSize && board[r][c] == player {
                count += 1
                line.insert((r, c), at: 0)
                r -= dx
                c -= dy
            }

            if count >= winCount {
                winningLine = line
                return true
            }
        }

        return false
    }

    func isWinningCell(row: Int, col: Int) -> Bool {
        return winningLine.contains { $0.0 == row && $0.1 == col }
    }
}
