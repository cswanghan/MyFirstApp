//
//  TetrisBattleView.swift
//  MyFirstApp
//
//  Tetris Battle Game View
//

import SwiftUI

struct TetrisBattleView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = TetrisBattleViewModel()
    @State private var showGameOverAlert = false
    @FocusState private var isFocused: Bool

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 16) {
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Game boards
                HStack(spacing: 20) {
                    // Player 1
                    VStack(spacing: 8) {
                        Text("玩家1")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.primaryText)

                        playerGrid(player: viewModel.player1)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color(red: 0.3, green: 0.3, blue: 0.8), lineWidth: 2)
                            )

                        scorePanel(title: "分数", score: viewModel.player1.score)
                    }

                    // VS
                    Text("VS")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.red)

                    // Player 2
                    VStack(spacing: 8) {
                        Text("玩家2")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.primaryText)

                        playerGrid(player: viewModel.player2)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color(red: 0.8, green: 0.3, blue: 0.3), lineWidth: 2)
                            )

                        scorePanel(title: "分数", score: viewModel.player2.score)
                    }
                }
                .padding(.horizontal, 16)

                // Controls info
                controlsInfo
                    .padding(.horizontal, 16)

                Spacer()
            }
        }
        .onAppear {
            viewModel.startGame()
        }
        .onChange(of: viewModel.gameState) { _, newState in
            if newState == .player1Win || newState == .player2Win {
                showGameOverAlert = true
            }
        }
        .alert("游戏结束", isPresented: $showGameOverAlert) {
            Button("重新开始") {
                viewModel.startGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("\(viewModel.winner) 获胜!")
        }
    }

    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primaryText)
            }

            Spacer()

            Text("俄罗斯方块对战")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primaryText)

            Spacer()

            Button(action: {
                if viewModel.isPaused {
                    viewModel.resumeGame()
                } else {
                    viewModel.pauseGame()
                }
            }) {
                Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primaryText)
            }
        }
    }

    // MARK: - Player Grid
    private func playerGrid(player: TetrisPlayer) -> some View {
        VStack(spacing: 1) {
            ForEach(0..<player.rows, id: \.self) { row in
                HStack(spacing: 1) {
                    ForEach(0..<player.columns, id: \.self) { col in
                        TetrisBattleCellView(
                            color: getCellColor(player: player, row: row, col: col)
                        )
                    }
                }
            }
        }
        .padding(2)
        .background(Color(red: 0.2, green: 0.2, blue: 0.2))
        .cornerRadius(8)
    }

    private func getCellColor(player: TetrisPlayer, row: Int, col: Int) -> Color {
        if let piece = player.currentPiece {
            let pieceShape = piece.shape
            for i in 0..<pieceShape.count {
                for j in 0..<pieceShape[i].count {
                    if pieceShape[i][j] == 1 {
                        let pieceX = piece.x + j
                        let pieceY = piece.y + i
                        if pieceY == row && pieceX == col {
                            return piece.type.color
                        }
                    }
                }
            }
        }

        if row < player.grid.count && col < player.grid[row].count {
            let value = player.grid[row][col]
            if value == 8 {
                return Color.gray // Garbage line
            }
            return player.getCellColor(value: value)
        }
        return ThemeManager.shared.emptyCellColor
    }

    // MARK: - Score Panel
    private func scorePanel(title: String, score: Int) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            Text("\(score)")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.primaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(ThemeManager.shared.secondaryButtonBackground)
        .cornerRadius(8)
    }

    // MARK: - Controls Info
    private var controlsInfo: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("玩家1: WASD控制")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                    Text("A:左 D:右 W:旋转 S:下落 空格:快速下落")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("玩家2: 方向键控制")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                    Text("←:左 →:右 ↑:旋转 ↓:下落 Enter:快速下落")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(ThemeManager.shared.secondaryButtonBackground)
        .cornerRadius(12)
    }
}

// MARK: - Cell View
struct TetrisBattleCellView: View {
    let color: Color

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: 14, height: 14)
            .cornerRadius(2)
    }
}

#Preview {
    TetrisBattleView()
}
