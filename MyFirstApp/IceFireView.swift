//
//  IceFireView.swift
//  MyFirstApp
//
//  Ice and Fire Two Player Game View
//

import SwiftUI

struct IceFireView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = IceFireViewModel()
    @State private var showGameOverAlert = false

    private let gridSize = 8
    private let tileSize: CGFloat = 42

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Score board
                scoreBoard
                    .padding(.horizontal, 16)

                // Game board
                gameBoard
                    .padding(.horizontal, 16)

                // Turn indicator
                turnIndicator
                    .padding(.horizontal, 16)

                // Control buttons
                controlButtons
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
        }
        .onChange(of: viewModel.isGameOver) { _, over in
            if over {
                showGameOverAlert = true
            }
        }
        .alert("游戏结束", isPresented: $showGameOverAlert) {
            Button("再来一局") {
                viewModel.startNewGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            if let winner = viewModel.winner {
                let winnerName = winner == .ice ? "冰选手" : "火选手"
                return Text("\(winnerName) 获胜!\n冰: \(viewModel.player1Score) 分\n火: \(viewModel.player2Score) 分")
            } else {
                return Text("平局!\n冰: \(viewModel.player1Score) 分\n火: \(viewModel.player2Score) 分")
            }
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appPrimaryText)
            }

            Spacer()

            Text("森林冰火人")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appPrimaryText)

            Spacer()

            Button(action: { viewModel.startNewGame() }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appPrimaryText)
            }
        }
    }

    // MARK: - Score Board

    private var scoreBoard: some View {
        HStack(spacing: 30) {
            // Ice player
            VStack {
                HStack(spacing: 4) {
                    Image(systemName: "snowflake")
                        .foregroundColor(.cyan)
                    Text("冰")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.cyan)
                }
                Text("\(viewModel.player1Score)")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            // VS
            Text("VS")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.appSecondaryText)

            // Fire player
            VStack {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    Text("火")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.orange)
                }
                Text("\(viewModel.player2Score)")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Game Board

    private var gameBoard: some View {
        VStack(spacing: 2) {
            ForEach(0..<gridSize, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<gridSize, id: \.self) { col in
                        let cellKey = "\(row)-\(col)"
                        let isObstacle = viewModel.obstacles.contains(cellKey)
                        let isCollectible = viewModel.collectibles.contains(cellKey)

                        let isPlayer1 = Int(viewModel.player1Pos.y) == row && Int(viewModel.player1Pos.x) == col
                        let isPlayer2 = Int(viewModel.player2Pos.y) == row && Int(viewModel.player2Pos.x) == col

                        IceFireTileView(
                            isObstacle: isObstacle,
                            isCollectible: isCollectible,
                            isPlayer1: isPlayer1,
                            isPlayer2: isPlayer2
                        )
                        .frame(width: tileSize, height: tileSize)
                    }
                }
            }
        }
        .padding(8)
        .background(Color.appCellBackground)
        .cornerRadius(12)
    }

    // MARK: - Turn Indicator

    private var turnIndicator: some View {
        HStack {
            Text("当前回合: ")
                .font(.system(size: 14))
                .foregroundColor(.appSecondaryText)

            if viewModel.currentPlayer == .ice {
                HStack(spacing: 4) {
                    Image(systemName: "snowflake")
                        .foregroundColor(.cyan)
                    Text("冰选手")
                        .foregroundColor(.cyan)
                        .font(.system(size: 14, weight: .bold))
                }
            } else {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    Text("火选手")
                        .foregroundColor(.orange)
                        .font(.system(size: 14, weight: .bold))
                }
            }

            Spacer()

            Text("回合: \(viewModel.turnCount)/30")
                .font(.system(size: 14))
                .foregroundColor(.appSecondaryText)
        }
    }

    // MARK: - Control Buttons

    private var controlButtons: some View {
        VStack(spacing: 12) {
            // Up button
            Button(action: { viewModel.movePlayer(direction: "up") }) {
                Image(systemName: "chevron.up")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 44)
                    .background(Color.appButtonBackground)
                    .cornerRadius(8)
            }

            // Left, Down, Right buttons
            HStack(spacing: 20) {
                Button(action: { viewModel.movePlayer(direction: "left") }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 44)
                        .background(Color.appButtonBackground)
                        .cornerRadius(8)
                }

                Button(action: { viewModel.movePlayer(direction: "down") }) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 44)
                        .background(Color.appButtonBackground)
                        .cornerRadius(8)
                }

                Button(action: { viewModel.movePlayer(direction: "right") }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 44)
                        .background(Color.appButtonBackground)
                        .cornerRadius(8)
                }
            }
        }
    }
}

// MARK: - IceFire Tile View

struct IceFireTileView: View {
    let isObstacle: Bool
    let isCollectible: Bool
    let isPlayer1: Bool
    let isPlayer2: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(backgroundColor)
                .shadow(color: .black.opacity(0.1), radius: 1, x: 0, y: 1)

            if isObstacle {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.gray.opacity(0.5))
                Image(systemName: "tree.fill")
                    .foregroundColor(.green)
                    .font(.system(size: 18))
            }

            if isCollectible {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                    .font(.system(size: 18))
            }

            if isPlayer1 {
                Image(systemName: "snowflake")
                    .foregroundColor(.cyan)
                    .font(.system(size: 22))
                    .shadow(color: .cyan, radius: 3)
            }

            if isPlayer2 {
                Image(systemName: "flame.fill")
                    .foregroundColor(.orange)
                    .font(.system(size: 22))
                    .shadow(color: .orange, radius: 3)
            }
        }
    }

    private var backgroundColor: Color {
        if isObstacle {
            return Color.gray.opacity(0.3)
        }
        return Color.appCellBackground.opacity(0.5)
    }
}

#Preview {
    IceFireView()
}
