//
//  ChineseChessViewModel.swift
//  MyFirstApp
//
//  Chinese Chess (Xiangqi) Game ViewModel
//

import Foundation
import SwiftUI
import Combine

enum ChineseChessPlayer: String {
    case red = "红方"
    case black = "黑方"

    var color: Color {
        switch self {
        case .red: return .red
        case .black: return .black
        }
    }

    var next: ChineseChessPlayer {
        switch self {
        case .red: return .black
        case .black: return .red
        }
    }
}

enum ChessPiece: String, CaseIterable {
    // Red pieces
    case redAdvisor = "仕R"
    case redElephant = "相R"
    case redHorse = "马R"
    case redChariot = "车R"
    case redCannon = "炮R"
    case redPawn = "兵R"
    case redGeneral = "帅R"

    // Black pieces
    case blackAdvisor = "士B"
    case blackElephant = "象B"
    case blackHorse = "马B"
    case blackChariot = "车B"
    case blackCannon = "炮B"
    case blackPawn = "卒B"
    case blackGeneral = "将B"

    var displayName: String {
        switch self {
        case .redAdvisor: return "仕"
        case .redElephant: return "相"
        case .redHorse: return "马"
        case .redChariot: return "车"
        case .redCannon: return "炮"
        case .redPawn: return "兵"
        case .redGeneral: return "帅"
        case .blackAdvisor: return "士"
        case .blackElephant: return "象"
        case .blackHorse: return "马"
        case .blackChariot: return "车"
        case .blackCannon: return "炮"
        case .blackPawn: return "卒"
        case .blackGeneral: return "将"
        }
    }

    var isRed: Bool {
        switch self {
        case .redAdvisor, .redElephant, .redHorse, .redChariot, .redCannon, .redPawn, .redGeneral:
            return true
        default:
            return false
        }
    }

    var isBlack: Bool {
        return !isRed
    }

    var canMove: (Int, Int, ChineseChessPlayer, [[ChessPiece?]]) -> Bool {
        return { row, col, player, board in
            let piece = board[row][col]
            guard let piece = piece else { return false }
            let isRedPlayer = player == .red

            // Only move own pieces
            if isRedPlayer && piece.isBlack { return false }
            if !isRedPlayer && piece.isRed { return false }

            return true
        }
    }
}

struct ChessPosition: Equatable {
    var row: Int
    var col: Int
}

class ChineseChessViewModel: ObservableObject {
    @Published var board: [[ChessPiece?]] = Array(repeating: Array(repeating: nil, count: 9), count: 10)
    @Published var currentPlayer: ChineseChessPlayer = .red
    @Published var selectedPiece: ChessPosition?
    @Published var validMoves: [ChessPosition] = []
    @Published var gameOver: Bool = false
    @Published var winner: ChineseChessPlayer?
    @Published var lastMove: (from: ChessPosition, to: ChessPosition)?

    init() {
        setupBoard()
    }

    func setupBoard() {
        // Clear board
        board = Array(repeating: Array(repeating: nil, count: 9), count: 10)

        // Setup red pieces (bottom)
        // Row 0 (top in display, black pieces)
        board[0] = [
            .blackChariot, .blackHorse, .blackElephant, .blackAdvisor,
            .blackGeneral, .blackAdvisor, .blackElephant, .blackHorse, .blackChariot
        ]

        // Row 2
        board[2] = [
            nil, .blackCannon, nil, nil, nil, nil, nil, .blackCannon, nil
        ]

        // Row 3
        board[3] = [
            .blackPawn, nil, .blackPawn, nil, .blackPawn, nil, .blackPawn, nil, .blackPawn
        ]

        // Row 6
        board[6] = [
            .redPawn, nil, .redPawn, nil, .redPawn, nil, .redPawn, nil, .redPawn
        ]

        // Row 7
        board[7] = [
            nil, .redCannon, nil, nil, nil, nil, nil, .redCannon, nil
        ]

        // Row 9 (bottom, red pieces)
        board[9] = [
            .redChariot, .redHorse, .redElephant, .redAdvisor,
            .redGeneral, .redAdvisor, .redElephant, .redHorse, .redChariot
        ]

        currentPlayer = .red
        gameOver = false
        winner = nil
        selectedPiece = nil
        validMoves = []
    }

    func resetGame() {
        setupBoard()
    }

    func selectPiece(row: Int, col: Int) {
        guard !gameOver else { return }

        let piece = board[row][col]

        // If clicking on own piece, select it
        if let piece = piece {
            let isRedPiece = piece.isRed
            if (currentPlayer == .red && isRedPiece) || (currentPlayer == .black && piece.isBlack) {
                selectedPiece = ChessPosition(row: row, col: col)
                validMoves = getValidMoves(for: row, col: col)
                return
            }
        }

        // If a piece is selected and clicking on valid move position
        if let selected = selectedPiece, validMoves.contains(ChessPosition(row: row, col: col)) {
            makeMove(from: selected, to: ChessPosition(row: row, col: col))
            return
        }

        // Deselect
        selectedPiece = nil
        validMoves = []
    }

    private func isBlack(piece: ChessPiece) -> Bool {
        return piece.isBlack
    }

    func makeMove(from: ChessPosition, to: ChessPosition) {
        guard !gameOver else { return }

        // Move piece
        board[to.row][to.col] = board[from.row][from.col]
        board[from.row][from.col] = nil

        lastMove = (from: from, to: to)

        // Check for win condition (capture general)
        if let targetPiece = board[to.row][to.col] {
            if targetPiece == .redGeneral {
                gameOver = true
                winner = .black
            } else if targetPiece == .blackGeneral {
                gameOver = true
                winner = .red
            }
        }

        // Switch player
        currentPlayer = currentPlayer.next
        selectedPiece = nil
        validMoves = []
    }

    func getValidMoves(for row: Int, col: Int) -> [ChessPosition] {
        guard let piece = board[row][col] else { return [] }

        var moves: [ChessPosition] = []
        let isRedPiece = piece.isRed

        switch piece {
        case .redGeneral, .blackGeneral:
            moves = getGeneralMoves(row: row, col: col, isRed: isRedPiece)
        case .redAdvisor, .blackAdvisor:
            moves = getAdvisorMoves(row: row, col: col, isRed: isRedPiece)
        case .redElephant, .blackElephant:
            moves = getElephantMoves(row: row, col: col, isRed: isRedPiece)
        case .redHorse, .blackHorse:
            moves = getHorseMoves(row: row, col: col)
        case .redChariot, .blackChariot:
            moves = getChariotMoves(row: row, col: col)
        case .redCannon, .blackCannon:
            moves = getCannonMoves(row: row, col: col)
        case .redPawn, .blackPawn:
            moves = getPawnMoves(row: row, col: col, isRed: isRedPiece)
        }

        // Filter out moves that would leave general in check
        return moves.filter { move in
            !wouldBeInCheck(afterMove: (from: ChessPosition(row: row, col: col), to: move), player: isRedPiece ? .red : .black)
        }
    }

    private func getGeneralMoves(row: Int, col: Int, isRed: Bool) -> [ChessPosition] {
        var moves: [ChessPosition] = []
        let palaceColRange = 3...5
        let redRowRange = 7...9
        let blackRowRange = 0...2

        let rowRange = isRed ? redRowRange : blackRowRange

        // Vertical move (1 step)
        for dr in [-1, 1] {
            let newRow = row + dr
            if rowRange.contains(newRow) {
                if let target = board[newRow][col] {
                    if isRed && target.isBlack || !isRed && target.isRed {
                        moves.append(ChessPosition(row: newRow, col: col))
                    }
                } else {
                    moves.append(ChessPosition(row: newRow, col: col))
                }
            }
        }

        // Horizontal move (1 step)
        for dc in [-1, 1] {
            let newCol = col + dc
            if palaceColRange.contains(newCol) {
                if let target = board[row][newCol] {
                    if isRed && target.isBlack || !isRed && target.isRed {
                        moves.append(ChessPosition(row: row, col: newCol))
                    }
                } else {
                    moves.append(ChessPosition(row: row, col: newCol))
                }
            }
        }

        return moves
    }

    private func getAdvisorMoves(row: Int, col: Int, isRed: Bool) -> [ChessPosition] {
        var moves: [ChessPosition] = []
        let palaceColRange = 3...5
        let redRowRange = 7...9
        let blackRowRange = 0...2

        let rowRange = isRed ? redRowRange : blackRowRange

        // Diagonal moves (1 step)
        for dr in [-1, 1] {
            for dc in [-1, 1] {
                let newRow = row + dr
                let newCol = col + dc

                if rowRange.contains(newRow) && palaceColRange.contains(newCol) {
                    if let target = board[newRow][newCol] {
                        if isRed && target.isBlack || !isRed && target.isRed {
                            moves.append(ChessPosition(row: newRow, col: newCol))
                        }
                    } else {
                        moves.append(ChessPosition(row: newRow, col: newCol))
                    }
                }
            }
        }

        return moves
    }

    private func getElephantMoves(row: Int, col: Int, isRed: Bool) -> [ChessPosition] {
        var moves: [ChessPosition] = []
        let redRowRange = 0...4
        let blackRowRange = 5...9

        let rowRange = isRed ? redRowRange : blackRowRange

        // Elephant moves 2 steps diagonally with a blocking check
        for dr in [-2, 2] {
            for dc in [-2, 2] {
                let newRow = row + dr
                let newCol = col + dc
                let midRow = row + dr / 2
                let midCol = col + dc / 2

                if newRow >= 0 && newRow < 10 && newCol >= 0 && newCol < 9 &&
                    rowRange.contains(newRow) && board[midRow][midCol] == nil {
                    if let target = board[newRow][newCol] {
                        if isRed && target.isBlack || !isRed && target.isRed {
                            moves.append(ChessPosition(row: newRow, col: newCol))
                        }
                    } else {
                        moves.append(ChessPosition(row: newRow, col: newCol))
                    }
                }
            }
        }

        return moves
    }

    private func getHorseMoves(row: Int, col: Int) -> [ChessPosition] {
        var moves: [ChessPosition] = []

        // Horse moves (leg moves)
        let horseMoves = [
            (-2, -1), (-2, 1), (-1, -2), (-1, 2),
            (1, -2), (1, 2), (2, -1), (2, 1)
        ]

        let blockOffsets = [
            (-1, 0), (-1, 0), (0, -1), (0, -1),
            (0, -1), (0, -1), (1, 0), (1, 0)
        ]

        for (index, (dr, dc)) in horseMoves.enumerated() {
            let newRow = row + dr
            let newCol = col + dc
            let block = blockOffsets[index]
            let blockRow = row + block.0
            let blockCol = col + block.1

            if newRow >= 0 && newRow < 10 && newCol >= 0 && newCol < 9 {
                // Check blocking piece
                if board[blockRow][blockCol] != nil {
                    continue
                }

                if let target = board[newRow][newCol] {
                    let isRedPiece = board[row][col]?.isRed ?? false
                    if (isRedPiece && target.isBlack) || (!isRedPiece && target.isRed) {
                        moves.append(ChessPosition(row: newRow, col: newCol))
                    }
                } else {
                    moves.append(ChessPosition(row: newRow, col: newCol))
                }
            }
        }

        return moves
    }

    private func getChariotMoves(row: Int, col: Int) -> [ChessPosition] {
        var moves: [ChessPosition] = []

        // Horizontal moves
        for dc in -8...8 where dc != 0 {
            let newCol = col + dc
            if newCol >= 0 && newCol < 9 {
                var blocked = false
                if dc > 0 {
                    for c in (col + 1)..<newCol {
                        if board[row][c] != nil {
                            blocked = true
                            break
                        }
                    }
                } else {
                    for c in (newCol + 1)..<col {
                        if board[row][c] != nil {
                            blocked = true
                            break
                        }
                    }
                }

                if !blocked {
                    if let target = board[row][newCol] {
                        let isRedPiece = board[row][col]?.isRed ?? false
                        if (isRedPiece && target.isBlack) || (!isRedPiece && target.isRed) {
                            moves.append(ChessPosition(row: row, col: newCol))
                        }
                    } else {
                        moves.append(ChessPosition(row: row, col: newCol))
                    }
                }
            }
        }

        // Vertical moves
        for dr in -9...9 where dr != 0 {
            let newRow = row + dr
            if newRow >= 0 && newRow < 10 {
                var blocked = false
                if dr > 0 {
                    for r in (row + 1)..<newRow {
                        if board[r][col] != nil {
                            blocked = true
                            break
                        }
                    }
                } else {
                    for r in (newRow + 1)..<row {
                        if board[r][col] != nil {
                            blocked = true
                            break
                        }
                    }
                }

                if !blocked {
                    if let target = board[newRow][col] {
                        let isRedPiece = board[row][col]?.isRed ?? false
                        if (isRedPiece && target.isBlack) || (!isRedPiece && target.isRed) {
                            moves.append(ChessPosition(row: newRow, col: col))
                        }
                    } else {
                        moves.append(ChessPosition(row: newRow, col: col))
                    }
                }
            }
        }

        return moves
    }

    private func getCannonMoves(row: Int, col: Int) -> [ChessPosition] {
        var moves: [ChessPosition] = []

        // Horizontal moves
        for dc in -8...8 where dc != 0 {
            let newCol = col + dc
            if newCol >= 0 && newCol < 9 {
                var platformCount = 0
                var blocked = false

                if dc > 0 {
                    for c in (col + 1)..<newCol {
                        if board[row][c] != nil {
                            platformCount += 1
                        }
                    }
                    if platformCount > 1 {
                        blocked = true
                    }
                } else {
                    for c in (newCol + 1)..<col {
                        if board[row][c] != nil {
                            platformCount += 1
                        }
                    }
                    if platformCount > 1 {
                        blocked = true
                    }
                }

                if !blocked {
                    if let target = board[row][newCol] {
                        let isRedPiece = board[row][col]?.isRed ?? false
                        if platformCount == 1 {
                            if (isRedPiece && target.isBlack) || (!isRedPiece && target.isRed) {
                                moves.append(ChessPosition(row: row, col: newCol))
                            }
                        }
                    } else if platformCount == 0 {
                        moves.append(ChessPosition(row: row, col: newCol))
                    }
                }
            }
        }

        // Vertical moves
        for dr in -9...9 where dr != 0 {
            let newRow = row + dr
            if newRow >= 0 && newRow < 10 {
                var platformCount = 0
                var blocked = false

                if dr > 0 {
                    for r in (row + 1)..<newRow {
                        if board[r][col] != nil {
                            platformCount += 1
                        }
                    }
                    if platformCount > 1 {
                        blocked = true
                    }
                } else {
                    for r in (newRow + 1)..<row {
                        if board[r][col] != nil {
                            platformCount += 1
                        }
                    }
                    if platformCount > 1 {
                        blocked = true
                    }
                }

                if !blocked {
                    if let target = board[newRow][col] {
                        let isRedPiece = board[row][col]?.isRed ?? false
                        if platformCount == 1 {
                            if (isRedPiece && target.isBlack) || (!isRedPiece && target.isRed) {
                                moves.append(ChessPosition(row: newRow, col: col))
                            }
                        }
                    } else if platformCount == 0 {
                        moves.append(ChessPosition(row: newRow, col: col))
                    }
                }
            }
        }

        return moves
    }

    private func getPawnMoves(row: Int, col: Int, isRed: Bool) -> [ChessPosition] {
        var moves: [ChessPosition] = []

        let forward = isRed ? -1 : 1
        let crossedRiver = isRed ? (row <= 4) : (row >= 5)

        // Forward move
        let newRow = row + forward
        if newRow >= 0 && newRow < 10 {
            if let target = board[newRow][col] {
                if isRed && target.isBlack || !isRed && target.isRed {
                    moves.append(ChessPosition(row: newRow, col: col))
                }
            } else {
                moves.append(ChessPosition(row: newRow, col: col))
            }
        }

        // Horizontal moves after crossing river
        if !crossedRiver {
            for dc in [-1, 1] {
                let newCol = col + dc
                if newCol >= 0 && newCol < 9 {
                    if let target = board[row][newCol] {
                        if isRed && target.isBlack || !isRed && target.isRed {
                            moves.append(ChessPosition(row: row, col: newCol))
                        }
                    } else {
                        moves.append(ChessPosition(row: row, col: newCol))
                    }
                }
            }
        }

        return moves
    }

    private func findGeneral(for player: ChineseChessPlayer) -> ChessPosition? {
        let targetPiece = player == .red ? ChessPiece.redGeneral : ChessPiece.blackGeneral

        for r in 0..<10 {
            for c in 0..<9 {
                if board[r][c] == targetPiece {
                    return ChessPosition(row: r, col: c)
                }
            }
        }
        return nil
    }

    func isInCheck(for player: ChineseChessPlayer) -> Bool {
        guard let generalPos = findGeneral(for: player) else { return false }

        let opponent = player == .red ? ChineseChessPlayer.black : ChineseChessPlayer.red

        // Check all opponent pieces for possible capture of general
        for r in 0..<10 {
            for c in 0..<9 {
                if let piece = board[r][c] {
                    let isOpponentPiece = (opponent == .red && piece.isRed) || (opponent == .black && piece.isBlack)
                    if isOpponentPiece {
                        let moves = getValidMovesWithoutCheck(for: r, col: c)
                        if moves.contains(where: { $0.row == generalPos.row && $0.col == generalPos.col }) {
                            return true
                        }
                    }
                }
            }
        }

        return false
    }

    private func getValidMovesWithoutCheck(for row: Int, col: Int) -> [ChessPosition] {
        guard let piece = board[row][col] else { return [] }

        var moves: [ChessPosition] = []
        let isRedPiece = piece.isRed

        switch piece {
        case .redGeneral, .blackGeneral:
            moves = getGeneralMoves(row: row, col: col, isRed: isRedPiece)
        case .redAdvisor, .blackAdvisor:
            moves = getAdvisorMoves(row: row, col: col, isRed: isRedPiece)
        case .redElephant, .blackElephant:
            moves = getElephantMoves(row: row, col: col, isRed: isRedPiece)
        case .redHorse, .blackHorse:
            moves = getHorseMoves(row: row, col: col)
        case .redChariot, .blackChariot:
            moves = getChariotMoves(row: row, col: col)
        case .redCannon, .blackCannon:
            moves = getCannonMoves(row: row, col: col)
        case .redPawn, .blackPawn:
            moves = getPawnMoves(row: row, col: col, isRed: isRedPiece)
        }

        return moves
    }

    private func wouldBeInCheck(afterMove move: (from: ChessPosition, to: ChessPosition), player: ChineseChessPlayer) -> Bool {
        // Make temporary move
        let savedPiece = board[move.to.row][move.to.col]
        board[move.to.row][move.to.col] = board[move.from.row][move.from.col]
        board[move.from.row][move.from.col] = nil

        let inCheck = isInCheck(for: player)

        // Restore
        board[move.from.row][move.from.col] = board[move.to.row][move.to.col]
        board[move.to.row][move.to.col] = savedPiece

        return inCheck
    }

    func hasValidMoves(for player: ChineseChessPlayer) -> Bool {
        for r in 0..<10 {
            for c in 0..<9 {
                if let piece = board[r][c] {
                    let isPlayerPiece = (player == .red && piece.isRed) || (player == .black && piece.isBlack)
                    if isPlayerPiece {
                        let moves = getValidMoves(for: r, col: c)
                        if !moves.isEmpty {
                            return true
                        }
                    }
                }
            }
        }
        return false
    }
}
