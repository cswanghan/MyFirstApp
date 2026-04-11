//
//  GoViewModel.swift
//  MyFirstApp
//
//  Go (Weiqi) Game ViewModel
//

import Foundation
import SwiftUI
import Combine

enum GoPlayer: String {
    case black = "黑棋"
    case white = "白棋"

    var color: Color {
        switch self {
        case .black: return .black
        case .white: return .white
        }
    }

    var next: GoPlayer {
        switch self {
        case .black: return .white
        case .white: return .black
        }
    }
}

struct GoPosition: Hashable {
    let row: Int
    let col: Int
}

struct GoStone: Equatable {
    let player: GoPlayer
    let position: GoPosition
    var liberties: Int = 0
}

struct GoGroup: Hashable {
    let stones: Set<GoPosition>
    let player: GoPlayer
    var liberties: Int = 0
}

class GoViewModel: ObservableObject {
    @Published var board: [[GoPlayer?]] = []
    @Published var currentPlayer: GoPlayer = .black
    @Published var gameOver: Bool = false
    @Published var winner: GoPlayer?
    @Published var blackCaptures: Int = 0
    @Published var whiteCaptures: Int = 0
    @Published var lastMove: GoPosition?
    @Published var territory: [[GoPlayer?]] = []
    @Published var blackTerritory: Int = 0
    @Published var whiteTerritory: Int = 0
    @Published var blackScore: Int = 0
    @Published var whiteScore: Int = 0

    let boardSize = 19
    let komi: Double = 6.5  // komi for white

    init() {
        resetGame()
    }

    func resetGame() {
        board = Array(repeating: Array(repeating: nil, count: boardSize), count: boardSize)
        territory = Array(repeating: Array(repeating: nil, count: boardSize), count: boardSize)
        currentPlayer = .black
        gameOver = false
        winner = nil
        blackCaptures = 0
        whiteCaptures = 0
        lastMove = nil
        blackTerritory = 0
        whiteTerritory = 0
        blackScore = 0
        whiteScore = 0
    }

    func makeMove(row: Int, col: Int) {
        guard !gameOver else { return }
        guard row >= 0 && row < boardSize && col >= 0 && col < boardSize else { return }
        guard board[row][col] == nil else { return }

        // Try the move
        board[row][col] = currentPlayer

        // Check for captures
        let captures = checkCaptures(row: row, col: col)

        // Check for self-capture (suicide rule)
        let libertiesAfterMove = countLiberties(row: row, col: col)

        if libertiesAfterMove == 0 && captures == 0 {
            // Invalid move - suicide not allowed
            board[row][col] = nil
            return
        }

        // Update captures
        if currentPlayer == .black {
            whiteCaptures += captures
        } else {
            blackCaptures += captures
        }

        lastMove = GoPosition(row: row, col: col)

        // Switch player
        currentPlayer = currentPlayer.next
    }

    func undoMove() {
        guard let last = lastMove else { return }
        board[last.row][last.col] = nil

        // Switch back
        currentPlayer = currentPlayer.next
        lastMove = nil
    }

    private func checkCaptures(row: Int, col: Int) -> Int {
        var capturedCount = 0

        // Check all four adjacent positions for opponent stones
        let directions = [(0, 1), (0, -1), (1, 0), (-1, 0)]

        for (dr, dc) in directions {
            let newRow = row + dr
            let newCol = col + dc

            if newRow >= 0 && newRow < boardSize && newCol >= 0 && newCol < boardSize {
                if let opponent = board[newRow][newCol], opponent != currentPlayer {
                    // Check if this opponent group has no liberties
                    let group = getGroup(row: newRow, col: newCol)
                    if group.liberties == 0 {
                        // Capture this group
                        for stone in group.stones {
                            board[stone.row][stone.col] = nil
                            capturedCount += 1
                        }
                    }
                }
            }
        }

        return capturedCount
    }

    func getGroup(row: Int, col: Int) -> GoGroup {
        guard let player = board[row][col] else {
            return GoGroup(stones: [], player: .black, liberties: 0)
        }

        var visited = Set<GoPosition>()
        var stones = Set<GoPosition>()
        var queue = [GoPosition(row: row, col: col)]

        while !queue.isEmpty {
            let pos = queue.removeFirst()

            if visited.contains(pos) { continue }
            visited.insert(pos)

            guard board[pos.row][pos.col] == player else { continue }
            stones.insert(pos)

            // Add adjacent positions
            let directions = [(0, 1), (0, -1), (1, 0), (-1, 0)]
            for (dr, dc) in directions {
                let newRow = pos.row + dr
                let newCol = pos.col + dc
                if newRow >= 0 && newRow < boardSize && newCol >= 0 && newCol < boardSize {
                    if board[newRow][newCol] == nil || board[newRow][newCol] == player {
                        queue.append(GoPosition(row: newRow, col: newCol))
                    }
                }
            }
        }

        // Count liberties
        var liberties = 0
        var libertySet = Set<GoPosition>()
        for pos in stones {
            let directions = [(0, 1), (0, -1), (1, 0), (-1, 0)]
            for (dr, dc) in directions {
                let newRow = pos.row + dr
                let newCol = pos.col + dc
                if newRow >= 0 && newRow < boardSize && newCol >= 0 && newCol < boardSize {
                    if board[newRow][newCol] == nil {
                        libertySet.insert(GoPosition(row: newRow, col: newCol))
                    }
                }
            }
        }
        liberties = libertySet.count

        return GoGroup(stones: stones, player: player, liberties: liberties)
    }

    func countLiberties(row: Int, col: Int) -> Int {
        guard let player = board[row][col] else { return 0 }
        let group = getGroup(row: row, col: col)
        return group.liberties
    }

    func pass() {
        currentPlayer = currentPlayer.next
    }

    func calculateScore() -> (black: Double, white: Double) {
        var blackStones = 0
        var whiteStones = 0
        var territoryBlack = 0
        var territoryWhite = 0

        var visited = Set<GoPosition>()

        for r in 0..<boardSize {
            for c in 0..<boardSize {
                if visited.contains(GoPosition(row: r, col: c)) { continue }

                if let player = board[r][c] {
                    if player == .black {
                        blackStones += 1
                    } else {
                        whiteStones += 1
                    }

                    // Mark all stones in this group as visited
                    let group = getGroup(row: r, col: c)
                    for stone in group.stones {
                        visited.insert(stone)
                    }
                } else {
                    // Empty point - count territory
                    let (owner, count) = countTerritory(row: r, col: c, visited: &visited)

                    if owner == .black {
                        territoryBlack += count
                    } else if owner == .white {
                        territoryWhite += count
                    }
                }
            }
        }

        let blackScore = Double(blackStones) + Double(territoryBlack)
        let whiteScore = Double(whiteStones) + Double(territoryWhite) + komi

        return (black: blackScore, white: whiteScore)
    }

    private func countTerritory(row: Int, col: Int, visited: inout Set<GoPosition>) -> (GoPlayer?, Int) {
        let pos = GoPosition(row: row, col: col)
        guard !visited.contains(pos) else { return (nil, 0) }

        var queue = [GoPosition]()
        var territoryStones = Set<GoPosition>()
        var boundaryBlack = false
        var boundaryWhite = false

        while !queue.isEmpty {
            let pos = queue.removeFirst()

            if visited.contains(pos) { continue }
            visited.insert(pos)

            if let player = board[pos.row][pos.col] {
                if player == .black {
                    boundaryBlack = true
                } else {
                    boundaryWhite = true
                }
                continue
            }

            territoryStones.insert(pos)

            let directions = [(0, 1), (0, -1), (1, 0), (-1, 0)]
            for (dr, dc) in directions {
                let newRow = pos.row + dr
                let newCol = pos.col + dc
                let newPos = GoPosition(row: newRow, col: newCol)

                if newRow >= 0 && newRow < boardSize && newCol >= 0 && newCol < boardSize {
                    if !visited.contains(newPos) && board[newRow][newCol] == nil {
                        queue.append(newPos)
                    }
                }
            }
        }

        if boundaryBlack && !boundaryWhite {
            return (.black, territoryStones.count)
        } else if boundaryWhite && !boundaryBlack {
            return (.white, territoryStones.count)
        }

        return (nil, territoryStones.count)
    }

    func endGame() {
        let scores = calculateScore()
        gameOver = true
        blackScore = Int(scores.black)
        whiteScore = Int(scores.white)

        // Calculate territory for display
        calculateTerritory()

        if scores.black > scores.white {
            winner = .black
        } else if scores.white > scores.black {
            winner = .white
        } else {
            winner = nil // Tie
        }
    }

    private func calculateTerritory() {
        territory = Array(repeating: Array(repeating: nil, count: boardSize), count: boardSize)
        blackTerritory = 0
        whiteTerritory = 0

        var visited = Set<GoPosition>()

        for r in 0..<boardSize {
            for c in 0..<boardSize {
                if visited.contains(GoPosition(row: r, col: c)) { continue }

                if board[r][c] == nil {
                    let (owner, _) = countTerritory(row: r, col: c, visited: &visited)
                    if owner == .black {
                        blackTerritory += 1
                    } else if owner == .white {
                        whiteTerritory += 1
                    }
                } else if let player = board[r][c] {
                    // Mark stone as visited
                    let group = getGroup(row: r, col: c)
                    for stone in group.stones {
                        visited.insert(stone)
                    }
                }
            }
        }
    }
}
