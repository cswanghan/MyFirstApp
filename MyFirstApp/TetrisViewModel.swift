//
//  TetrisViewModel.swift
//  MyFirstApp
//
//  Tetris Game ViewModel
//

import SwiftUI
import Combine

// MARK: - Tetromino Types
enum TetrominoType: Int, CaseIterable {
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
        case .Z: return Color(red: 1.0, green: 0.0, blue: 0.0)     // Red
        case .J: return Color(red: 0.0, green: 0.0, blue: 1.0)      // Blue
        case .L: return Color(red: 1.0, green: 0.65, blue: 0.0)    // Orange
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
struct Tetromino {
    var type: TetrominoType
    var shape: [[Int]]
    var x: Int
    var y: Int

    init(type: TetrominoType) {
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

// MARK: - Game State
enum TetrisGameState {
    case playing
    case paused
    case gameOver
}

// MARK: - Tetris ViewModel
class TetrisViewModel: ObservableObject {
    // Grid: 10 columns x 20 rows
    let columns = 10
    let rows = 20

    @Published var grid: [[Int]] = []
    @Published var currentPiece: Tetromino?
    @Published var nextPieceType: TetrominoType = .I
    @Published var score: Int = 0
    @Published var lines: Int = 0
    @Published var level: Int = 1
    @Published var gameState: TetrisGameState = .playing
    @Published var isPaused: Bool = false

    private var timer: Timer?
    private var dropInterval: TimeInterval = 1.0

    init() {
        grid = Array(repeating: Array(repeating: 0, count: columns), count: rows)
    }

    func startGame() {
        resetGame()
    }

    func resetGame() {
        grid = Array(repeating: Array(repeating: 0, count: columns), count: rows)
        score = 0
        lines = 0
        level = 1
        dropInterval = 1.0
        gameState = .playing
        isPaused = false

        nextPieceType = TetrominoType.allCases.randomElement() ?? .I
        spawnNewPiece()
        startTimer()
    }

    func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: dropInterval, repeats: true) { [weak self] _ in
            self?.dropPiece()
        }
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    func pauseGame() {
        if gameState == .playing {
            isPaused = true
            stopTimer()
        }
    }

    func resumeGame() {
        if isPaused {
            isPaused = false
            startTimer()
        }
    }

    func spawnNewPiece() {
        let type = nextPieceType
        nextPieceType = TetrominoType.allCases.randomElement() ?? .I
        currentPiece = Tetromino(type: type)

        // Check for game over
        if !canMove(piece: currentPiece!, dx: 0, dy: 0) {
            gameState = .gameOver
            stopTimer()
        }
    }

    func canMove(piece: Tetromino, dx: Int, dy: Int) -> Bool {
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
        guard let piece = currentPiece, gameState == .playing, !isPaused else { return }
        if canMove(piece: piece, dx: -1, dy: 0) {
            currentPiece?.x -= 1
        }
    }

    func moveRight() {
        guard let piece = currentPiece, gameState == .playing, !isPaused else { return }
        if canMove(piece: piece, dx: 1, dy: 0) {
            currentPiece?.x += 1
        }
    }

    func rotatePiece() {
        guard var piece = currentPiece, gameState == .playing, !isPaused else { return }

        let oldShape = piece.shape
        piece.rotate()

        // Try rotation, if fails try wall kicks
        if canMove(piece: piece, dx: 0, dy: 0) {
            currentPiece?.rotate()
        } else if canMove(piece: piece, dx: -1, dy: 0) {
            currentPiece?.x -= 1
            currentPiece?.rotate()
        } else if canMove(piece: piece, dx: 1, dy: 0) {
            currentPiece?.x += 1
            currentPiece?.rotate()
        } else if canMove(piece: piece, dx: -2, dy: 0) {
            currentPiece?.x -= 2
            currentPiece?.rotate()
        } else if canMove(piece: piece, dx: 2, dy: 0) {
            currentPiece?.x += 2
            currentPiece?.rotate()
        }
    }

    func dropPiece() {
        guard let piece = currentPiece, gameState == .playing, !isPaused else { return }

        if canMove(piece: piece, dx: 0, dy: 1) {
            currentPiece?.y += 1
        } else {
            lockPiece()
            checkLines()
            spawnNewPiece()
        }
    }

    func hardDrop() {
        guard let piece = currentPiece, gameState == .playing, !isPaused else { return }

        // Calculate drop distance at once instead of looping
        var dropDistance = 0
        while canMove(piece: piece, dx: 0, dy: dropDistance + 1) {
            dropDistance += 1
            // Safety limit to prevent infinite loop
            if dropDistance > rows {
                break
            }
        }

        currentPiece?.y += dropDistance
        lockPiece()
        checkLines()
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

    func checkLines() {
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
                // Remove the line
                for x in 0..<columns {
                    grid[y][x] = 0
                }

                // Move lines above down
                for y2 in stride(from: y - 1, through: 0, by: -1) {
                    for x in 0..<columns {
                        grid[y2 + 1][x] = grid[y2][x]
                        grid[y2][x] = 0
                    }
                }
            }
        }

        if linesCleared > 0 {
            // Scoring: 100, 300, 500, 800 for 1, 2, 3, 4 lines
            let points = [0, 100, 300, 500, 800]
            score += points[linesCleared] * level
            lines += linesCleared

            // Level up every 10 lines
            let newLevel = lines / 10 + 1
            if newLevel > level {
                level = newLevel
                dropInterval = max(0.1, 1.0 - Double(level - 1) * 0.1)
                startTimer()
            }
        }
    }

    func getCellColor(value: Int) -> Color {
        if value == 0 {
            return Color.emptyCellColor
        }
        let type = TetrominoType(rawValue: value - 1) ?? .T
        return type.color
    }
}
