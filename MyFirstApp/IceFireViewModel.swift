//
//  IceFireViewModel.swift
//  MyFirstApp
//
//  Ice and Fire Two Player Game ViewModel
//

import SwiftUI
import Combine

enum Player: Int {
    case ice = 1
    case fire = 2
}

class IceFireViewModel: ObservableObject {
    @Published var player1Pos: CGPoint = CGPoint(x: 1, y: 1)
    @Published var player2Pos: CGPoint = CGPoint(x: 6, y: 6)
    @Published var currentPlayer: Player = .ice
    @Published var player1Score: Int = 0
    @Published var player2Score: Int = 0
    @Published var isGameOver: Bool = false
    @Published var winner: Player?
    @Published var obstacles: Set<String> = []
    @Published var collectibles: Set<String> = []
    @Published var turnCount: Int = 0

    private let gridSize = 8

    init() {
        startNewGame()
    }

    func startNewGame() {
        player1Pos = CGPoint(x: 1, y: 1)
        player2Pos = CGPoint(x: gridSize - 2, y: gridSize - 2)
        currentPlayer = .ice
        player1Score = 0
        player2Score = 0
        isGameOver = false
        winner = nil
        turnCount = 0
        obstacles.removeAll()
        collectibles.removeAll()

        setupBoard()
    }

    private func setupBoard() {
        // 添加一些障碍物
        let obstaclePositions = [
            (2, 2), (2, 3), (4, 4), (4, 5), (5, 2), (3, 6)
        ]
        for (row, col) in obstaclePositions {
            obstacles.insert("\(row)-\(col)")
        }

        // 添加收集物
        let collectiblePositions = [
            (1, 4), (3, 1), (6, 2), (2, 5), (5, 6)
        ]
        for (row, col) in collectiblePositions {
            collectibles.insert("\(row)-\(col)")
        }
    }

    func movePlayer(direction: String) {
        guard !isGameOver else { return }

        let currentPos = currentPlayer == .ice ? player1Pos : player2Pos
        var newX = currentPos.x
        var newY = currentPos.y

        switch direction {
        case "up":
            newY = max(0, currentPos.y - 1)
        case "down":
            newY = min(CGFloat(gridSize - 1), currentPos.y + 1)
        case "left":
            newX = max(0, currentPos.x - 1)
        case "right":
            newX = min(CGFloat(gridSize - 1), currentPos.x + 1)
        default:
            return
        }

        // 检查是否撞到障碍物
        let newPosKey = "\(Int(newY))-\(Int(newX))"
        if obstacles.contains(newPosKey) {
            return
        }

        // 检查是否撞到另一个玩家
        let otherPos = currentPlayer == .ice ? player2Pos : player1Pos
        if Int(newX) == Int(otherPos.x) && Int(newY) == Int(otherPos.y) {
            return
        }

        // 更新位置
        if currentPlayer == .ice {
            player1Pos = CGPoint(x: newX, y: newY)
        } else {
            player2Pos = CGPoint(x: newX, y: newY)
        }

        // 检查收集物
        checkCollectibles(player: currentPlayer)

        // 切换玩家
        turnCount += 1
        currentPlayer = currentPlayer == .ice ? .fire : .ice

        // 检查游戏结束条件
        checkGameOver()
    }

    private func checkCollectibles(player: Player) {
        let pos = player == .ice ? player1Pos : player2Pos
        let posKey = "\(Int(pos.y))-\(Int(pos.x))"

        if collectibles.contains(posKey) {
            collectibles.remove(posKey)
            if player == .ice {
                player1Score += 1
            } else {
                player2Score += 1
            }

            // 随机生成新的收集物
            if collectibles.count < 3 {
                generateNewCollectible()
            }
        }
    }

    private func generateNewCollectible() {
        var newPos: String
        repeat {
            let row = Int.random(in: 0..<gridSize)
            let col = Int.random(in: 0..<gridSize)
            newPos = "\(row)-\(col)"

            let player1Key = "\(Int(player1Pos.y))-\(Int(player1Pos.x))"
            let player2Key = "\(Int(player2Pos.y))-\(Int(player2Pos.x))"

            if !obstacles.contains(newPos) && newPos != player1Key && newPos != player2Key {
                collectibles.insert(newPos)
                break
            }
        } while true
    }

    private func checkGameOver() {
        // 30回合后结束
        if turnCount >= 30 {
            isGameOver = true
            if player1Score > player2Score {
                winner = .ice
            } else if player2Score > player1Score {
                winner = .fire
            }
        }

        // 一个玩家收集了所有收集物
        if collectibles.isEmpty && turnCount > 0 {
            isGameOver = true
            if player1Score > player2Score {
                winner = .ice
            } else if player2Score > player1Score {
                winner = .fire
            }
        }
    }

    func getPlayerColor(_ player: Player) -> Color {
        return player == .ice ? .cyan : .orange
    }

    func getPlayerIcon(_ player: Player) -> String {
        return player == .ice ? "snowflake" : "flame.fill"
    }
}
