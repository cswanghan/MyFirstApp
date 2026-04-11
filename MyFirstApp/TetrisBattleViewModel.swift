//
//  TetrisBattleViewModel.swift
//  MyFirstApp
//
//  Tetris Battle Game ViewModel
//

import SwiftUI
import Combine

// MARK: - Tetromino Types
enum BattleTetrominoType: Int, CaseIterable {
    case I = 0
    case O = 1
    case T = 2
    case S = 3
    case Z = 4
    case J = 5
    case L = 6

    var color: Color {
        switch self {
        case .I: return Color(red: 0.0, green: 0.87, blue: 0.87)   // Cyan
        case .O: return Color(red: 1.0, green: 0.84, blue: 0.0)    // Yellow
        case .T: return Color(red: 0.69, green: 0.0, blue: 0.69)    // Purple
        case .S: return Color(red: 0.0, green: 0.87, blue: 0.0)     // Green
        case .Z: return Color(red: 1.0, green: 0.0, blue: 0.0)      // Red
        case .J: return Color(red: 0.0, green: 0.0, blue: 1.0)       // Blue
        case .L: return Color(red: 1.0, green: 0.65, blue: 0.0)     // Orange
        }
    }

    var shape: [[Int]] {
        switch self {
        case .I:
            return [
                [0, 0, 0, 0],
                [1, 1, 1, 1],
                [0, 0, 0, 0],
                [0, 0, 0, 0]
            ]
        case .O:
            return [
                [1, 1],
                [1, 1]
            ]
        case .T:
            return [
                [0, 1, 0],
                [1, 1, 1],
                [0, 0, 0]
            ]
        case .S:
            return [
                [0, 1, 1],
                [1, 1, 0],
                [0, 0, 0]
            ]
        case .Z:
            return [
                [1, 1, 0],
                [0, 1, 1],
                [0, 0, 0]
            ]
        case .J:
            return [
                [1, 0, 0],
                [1, 1, 1],
                [0, 0, 0]
            ]
        case .L:
            return [
                [0, 0, 1],
                [1, 1, 1],
                [0, 0, 0]
            ]
        }
    }
}

// MARK: - Tetromino
struct BattleTetromino {
    var type: BattleTetrominoType
    var shape: [[Int]]
    var x: Int
    var y: Int

    init(type: BattleTetrominoType) {
        self.type = type
        self.shape = type.shape
        self.x = 3
        self.y = 0
    }

    mutating func rotate() {
        let n = shape.count
        var newShape = Array(repeating: Array(repeating: 0, count: n), count: n)
        for i in 0..<n {
            for j in 0..<n {
                newShape[j][n - 1 - i] = shape[i][j]
            }
        }
        shape = newShape
    }
}

// MARK: - Player
class TetrisPlayer: ObservableObject {
    let columns = 10
    let rows = 20

    @Published var grid: [[Int]] = []
    @Published var currentPiece: BattleTetromino?
    @Published var nextPieceType: BattleTetrominoType = .I
    @Published var score: Int = 0
    @Published var lines: Int = 0
    @Published var level: Int = 1
    @Published var isGameOver: Bool = false

    var dropInterval: TimeInterval = 1.0

    init() {
        grid = Array(repeating: Array(repeating: 0, count: columns), count: rows)
    }

    func reset() {
        grid = Array(repeating: Array(repeating: 0, count: columns), count: rows)
        score = 0
        lines = 0
        level = 1
        dropInterval = 1.0
        isGameOver = false
        nextPieceType = BattleTetrominoType.allCases.randomElement() ?? .I
        spawnNewPiece()
    }

    func spawnNewPiece() {
        let type = nextPieceType
        nextPieceType = BattleTetrominoType.allCases.randomElement() ?? .I
        currentPiece = BattleTetromino(type: type)

        if !canMove(piece: currentPiece!, dx: 0, dy: 0) {
            isGameOver = true
        }
    }

    func canMove(piece: BattleTetromino, dx: Int, dy: Int) -> Bool {
        let shape = piece.shape
        for i in 0..<shape.count {
            for j in 0..<shape[i].count {
                if shape[i][j] == 1 {
                    let newX = piece.x + j + dx
                    let newY = piece.y + i + dy

                    if newX < 0 || newX >= columns || newY >= rows {
                        return false
                    }

                    if newY >= 0 && grid[newY][newX] != 0 {
                        return false
                    }
                }
            }
        }
        return true
    }

    func moveLeft() {
        guard let piece = currentPiece, !isGameOver else { return }
        if canMove(piece: piece, dx: -1, dy: 0) {
            currentPiece?.x -= 1
        }
    }

    func moveRight() {
        guard let piece = currentPiece, !isGameOver else { return }
        if canMove(piece: piece, dx: 1, dy: 0) {
            currentPiece?.x += 1
        }
    }

    func rotatePiece() {
        guard var piece = currentPiece, !isGameOver else { return }

        let oldShape = piece.shape
        piece.rotate()

        if canMove(piece: piece, dx: 0, dy: 0) {
            currentPiece?.rotate()
        } else if canMove(piece: piece, dx: -1, dy: 0) {
            currentPiece?.x -= 1
            currentPiece?.rotate()
        } else if canMove(piece: piece, dx: 1, dy: 0) {
            currentPiece?.x += 1
            currentPiece?.rotate()
        }
    }

    func dropPiece() {
        guard let piece = currentPiece, !isGameOver else { return }

        if canMove(piece: piece, dx: 0, dy: 1) {
            currentPiece?.y += 1
        } else {
            lockPiece()
            let cleared = checkLines()
            if cleared > 0 {
                score += [0, 100, 300, 500, 800][cleared] * level
                lines += cleared

                let newLevel = lines / 10 + 1
                if newLevel > level {
                    level = newLevel
                    dropInterval = max(0.1, 1.0 - Double(level - 1) * 0.1)
                }
            }
            spawnNewPiece()
        }
    }

    func hardDrop() {
        guard let piece = currentPiece, !isGameOver else { return }

        var dropDistance = 0
        while canMove(piece: piece, dx: 0, dy: dropDistance + 1) {
            dropDistance += 1
            if dropDistance > rows { break }
        }

        currentPiece?.y += dropDistance
        lockPiece()
        let cleared = checkLines()
        if cleared > 0 {
            score += [0, 100, 300, 500, 800][cleared] * level
            lines += cleared
        }
        spawnNewPiece()
    }

    func lockPiece() {
        guard let piece = currentPiece else { return }

        let shape = piece.shape
        for i in 0..<shape.count {
            for j in 0..<shape[i].count {
                if shape[i][j] == 1 {
                    let x = piece.x + j
                    let y = piece.y + i

                    if y >= 0 && y < rows && x >= 0 && x < columns {
                        grid[y][x] = piece.type.rawValue + 1
                    }
                }
            }
        }
    }

    func checkLines() -> Int {
        var linesCleared = 0

        for y in 0..<rows {
            var fullLine = true
            for x in 0..<columns {
                if grid[y][x] == 0 {
                    fullLine = false
                    break
                }
            }

            if fullLine {
                linesCleared += 1
                for x in 0..<columns {
                    grid[y][x] = 0
                }

                for y2 in stride(from: y - 1, through: 0, by: -1) {
                    for x in 0..<columns {
                        grid[y2 + 1][x] = grid[y2][x]
                        grid[y2][x] = 0
                    }
                }
            }
        }

        return linesCleared
    }

    func getCellColor(value: Int) -> Color {
        if value == 0 {
            return Color.emptyCellColor
        }
        let type = BattleTetrominoType(rawValue: value - 1) ?? .T
        return type.color
    }

    func addGarbageLines(_ count: Int) {
        // Remove top lines and add garbage at bottom
        for _ in 0..<count {
            // Shift everything up
            for y in 1..<rows {
                for x in 0..<columns {
                    grid[y - 1][x] = grid[y][x]
                }
            }
            // Add garbage line at bottom (with one random hole)
            let hole = Int.random(in: 0..<columns)
            for x in 0..<columns {
                grid[rows - 1][x] = (x == hole) ? 0 : 8
            }
        }
    }
}

// MARK: - Game State
enum TetrisBattleGameState {
    case ready
    case playing
    case paused
    case player1Win
    case player2Win
    case draw
}

// MARK: - Tetris Battle ViewModel
class TetrisBattleViewModel: ObservableObject {
    @Published var player1 = TetrisPlayer()
    @Published var player2 = TetrisPlayer()
    @Published var gameState: TetrisBattleGameState = .ready
    @Published var winner: String = ""
    @Published var isPaused: Bool = false

    private var timer1: Timer?
    private var timer2: Timer?

    var columns: Int { player1.columns }
    var rows: Int { player1.rows }

    func startGame() {
        player1.reset()
        player2.reset()
        gameState = .playing
        isPaused = false

        startTimers()
    }

    func startTimers() {
        stopTimers()

        timer1 = Timer.scheduledTimer(withTimeInterval: player1.dropInterval, repeats: true) { [weak self] _ in
            self?.player1Drop()
        }

        timer2 = Timer.scheduledTimer(withTimeInterval: player2.dropInterval, repeats: true) { [weak self] _ in
            self?.player2Drop()
        }
    }

    func stopTimers() {
        timer1?.invalidate()
        timer1 = nil
        timer2?.invalidate()
        timer2 = nil
    }

    func pauseGame() {
        if gameState == .playing {
            isPaused = true
            stopTimers()
        }
    }

    func resumeGame() {
        if isPaused {
            isPaused = false
            startTimers()
        }
    }

    func player1Drop() {
        guard gameState == .playing else { return }

        player1.dropPiece()

        if player1.isGameOver {
            gameState = .player2Win
            winner = "玩家2"
            stopTimers()
        }
    }

    func player2Drop() {
        guard gameState == .playing else { return }

        player2.dropPiece()

        if player2.isGameOver {
            gameState = .player1Win
            winner = "玩家1"
            stopTimers()
        }
    }

    // Player 1 controls
    func player1MoveLeft() {
        player1.moveLeft()
    }

    func player1MoveRight() {
        player1.moveRight()
    }

    func player1Rotate() {
        player1.rotatePiece()
    }

    func player1HardDrop() {
        player1.hardDrop()
    }

    // Player 2 controls
    func player2MoveLeft() {
        player2.moveLeft()
    }

    func player2MoveRight() {
        player2.moveRight()
    }

    func player2Rotate() {
        player2.rotatePiece()
    }

    func player2HardDrop() {
        player2.hardDrop()
    }

    // Attack opponent
    func attackOpponent() {
        // When player clears 2+ lines, send garbage to opponent
        let linesCleared = 2 // Simplified: always attack

        if player1.lines >= 2 {
            player2.addGarbageLines(1)
        }
        if player2.lines >= 2 {
            player1.addGarbageLines(1)
        }
    }

    func resetGame() {
        stopTimers()
        player1.reset()
        player2.reset()
        gameState = .ready
        isPaused = false
    }
}
