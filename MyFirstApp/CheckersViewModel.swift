//
//  CheckersViewModel.swift
//  MyFirstApp
//
//  Checkers Game ViewModel
//

import Foundation
import SwiftUI
import Combine

enum CheckersPlayer: String {
    case red = "红方"
    case black = "黑方"

    var color: Color {
        switch self {
        case .red: return Color.red
        case .black: return Color.black
        }
    }

    var direction: Int {
        switch self {
        case .red: return 1  // Move down
        case .black: return -1  // Move up
        }
    }
}

struct CheckersPiece {
    let player: CheckersPlayer
    var isKing: Bool

    init(player: CheckersPlayer, isKing: Bool = false) {
        self.player = player
        self.isKing = isKing
    }
}

struct Position: Hashable {
    let row: Int
    let col: Int
}

class CheckersViewModel: ObservableObject {
    @Published var board: [[CheckersPiece?]] = []
    @Published var currentPlayer: CheckersPlayer = .black
    @Published var selectedPosition: Position?
    @Published var validMoves: [Position] = []
    @Published var gameOver: Bool = false
    @Published var winner: CheckersPlayer?
    @Published var redPieces: Int = 0
    @Published var blackPieces: Int = 0

    let boardSize = 8
    private var mustCapture: Position?

    init() {
        resetGame()
    }

    func resetGame() {
        // Initialize board
        board = Array(repeating: Array(repeating: nil, count: boardSize), count: boardSize)

        // Place pieces
        for row in 0..<boardSize {
            for col in 0..<boardSize {
                if (row + col) % 2 == 1 {
                    if row < 3 {
                        board[row][col] = CheckersPiece(player: .black)
                    } else if row > 4 {
                        board[row][col] = CheckersPiece(player: .red)
                    }
                }
            }
        }

        currentPlayer = .black
        selectedPosition = nil
        validMoves = []
        gameOver = false
        winner = nil
        mustCapture = nil
        updatePieceCounts()
    }

    private func updatePieceCounts() {
        redPieces = 0
        blackPieces = 0
        for row in 0..<boardSize {
            for col in 0..<boardSize {
                if let piece = board[row][col] {
                    if piece.player == .red {
                        redPieces += 1
                    } else {
                        blackPieces += 1
                    }
                }
            }
        }
    }

    func handleTap(row: Int, col: Int) {
        // If we have a selected piece and tap on a valid move
        if let selected = selectedPosition, validMoves.contains(where: { $0.row == row && $0.col == col }) {
            movePiece(from: selected, to: Position(row: row, col: col))
            return
        }

        // If tap on current player's piece, select it
        if let piece = board[row][col], piece.player == currentPlayer {
            selectedPosition = Position(row: row, col: col)
            calculateValidMoves(for: row, col: col)
        } else {
            // Deselect
            selectedPosition = nil
            validMoves = []
        }
    }

    private func calculateValidMoves(for row: Int, col: Int) {
        validMoves = []
        guard let piece = board[row][col] else { return }

        let directions: [(Int, Int)] = [(-1, -1), (-1, 1), (1, -1), (1, 1)]

        // King can move in all directions, regular piece only in its direction
        let allowedDirections: [(Int, Int)]
        if piece.isKing {
            allowedDirections = directions
        } else {
            allowedDirections = directions.filter { $0.0 == piece.player.direction }
        }

        for (dRow, dCol) in allowedDirections {
            // Simple move
            let newRow = row + dRow
            let newCol = col + dCol

            if isValidPosition(row: newRow, col: newCol) && board[newRow][newCol] == nil {
                validMoves.append(Position(row: newRow, col: newCol))
            }

            // Capture move
            let captureRow = row + dRow * 2
            let captureCol = col + dCol * 2

            if isValidPosition(row: captureRow, col: captureCol) {
                let middlePiece = board[newRow][newCol]
                if let middlePiece = middlePiece, middlePiece.player != piece.player {
                    if board[captureRow][captureCol] == nil {
                        validMoves.append(Position(row: captureRow, col: captureCol))
                    }
                }
            }
        }
    }

    private func isValidPosition(row: Int, col: Int) -> Bool {
        return row >= 0 && row < boardSize && col >= 0 && col < boardSize
    }

    private func movePiece(from: Position, to: Position) {
        guard var piece = board[from.row][from.col] else { return }

        // Check if this is a capture move
        let isCapture = abs(to.row - from.row) == 2
        if isCapture {
            let capturedRow = (from.row + to.row) / 2
            let capturedCol = (from.col + to.col) / 2
            board[capturedRow][capturedCol] = nil
        }

        // Move piece
        board[to.row][to.col] = piece
        board[from.row][from.col] = nil

        // Check for king promotion
        if piece.player == .red && to.row == 0 {
            piece.isKing = true
            board[to.row][to.col] = piece
        } else if piece.player == .black && to.row == boardSize - 1 {
            piece.isKing = true
            board[to.row][to.col] = piece
        }

        // Switch player
        currentPlayer = currentPlayer == .red ? .black : .red

        // Clear selection
        selectedPosition = nil
        validMoves = []

        // Update piece counts
        updatePieceCounts()

        // Check for game over
        checkGameOver()
    }

    private func checkGameOver() {
        if redPieces == 0 {
            gameOver = true
            winner = .black
        } else if blackPieces == 0 {
            gameOver = true
            winner = .red
        } else {
            // Check if current player has any valid moves
            var hasValidMoves = false
            for row in 0..<boardSize {
                for col in 0..<boardSize {
                    if let piece = board[row][col], piece.player == currentPlayer {
                        calculateValidMoves(for: row, col: col)
                        if !validMoves.isEmpty {
                            hasValidMoves = true
                            break
                        }
                    }
                }
                if hasValidMoves { break }
            }

            if !hasValidMoves {
                gameOver = true
                winner = currentPlayer == .red ? .black : .red
            }
        }
    }
}
