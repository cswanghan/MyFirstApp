//
//  TetrisView.swift
//  MyFirstApp
//
//  Tetris Game View
//

import SwiftUI

struct TetrisView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = TetrisViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 16) {
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                HStack(spacing: 16) {
                    gameGrid
                    sidePanel
                }
                .padding(.horizontal, 16)

                controlButtons
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
        }
        .onAppear {
            viewModel.startGame()
        }
        .onChange(of: viewModel.gameState) { _, newState in
            if newState == .gameOver {
                showGameOverAlert = true
            }
        }
        .alert("游戏结束", isPresented: $showGameOverAlert) {
            Button("重新开始") {
                viewModel.resetGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("最终得分: \(viewModel.score)")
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

            Text("俄罗斯方块")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primaryText)

            Spacer()

            Button(action: {
                if viewModel.gameState == .playing {
                    if viewModel.isPaused {
                        viewModel.resumeGame()
                    } else {
                        viewModel.pauseGame()
                    }
                }
            }) {
                Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primaryText)
            }
        }
    }

    // MARK: - Game Grid
    private var gameGrid: some View {
        VStack(spacing: 2) {
            ForEach(0..<viewModel.rows, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<viewModel.columns, id: \.self) { col in
                        TetrisCellView(color: getCellColor(row: row, col: col))
                    }
                }
            }
        }
        .padding(4)
        .background(Color(red: 0.2, green: 0.2, blue: 0.2))
        .cornerRadius(8)
    }

    private func getCellColor(row: Int, col: Int) -> Color {
        if let piece = viewModel.currentPiece {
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
        if row < viewModel.grid.count && col < viewModel.grid[row].count {
            return viewModel.getCellColor(value: viewModel.grid[row][col])
        }
        return ThemeManager.shared.emptyCellColor
    }

    // MARK: - Side Panel
    private var sidePanel: some View {
        VStack(spacing: 16) {
            VStack(spacing: 4) {
                Text("分数")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                Text("\(viewModel.score)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(ThemeManager.shared.secondaryButtonBackground)
            .cornerRadius(8)

            VStack(spacing: 4) {
                Text("行数")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                Text("\(viewModel.lines)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(ThemeManager.shared.secondaryButtonBackground)
            .cornerRadius(8)

            VStack(spacing: 4) {
                Text("等级")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                Text("\(viewModel.level)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(ThemeManager.shared.secondaryButtonBackground)
            .cornerRadius(8)

            Spacer()
        }
        .frame(width: 100)
    }

    // MARK: - Control Buttons
    private var controlButtons: some View {
        VStack(spacing: 12) {
            HStack(spacing: 20) {
                Button(action: { viewModel.moveLeft() }) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color(red: 0.4, green: 0.4, blue: 0.4))
                        .cornerRadius(8)
                }

                Button(action: { viewModel.rotatePiece() }) {
                    Image(systemName: "rotate.right")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color(red: 0.4, green: 0.4, blue: 0.4))
                        .cornerRadius(8)
                }

                Button(action: { viewModel.moveRight() }) {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color(red: 0.4, green: 0.4, blue: 0.4))
                        .cornerRadius(8)
                }
            }

            HStack(spacing: 20) {
                Button(action: { viewModel.dropPiece() }) {
                    HStack {
                        Image(systemName: "arrow.down")
                        Text("下落")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 100, height: 44)
                    .background(Color(red: 0.8, green: 0.5, blue: 0.2))
                    .cornerRadius(8)
                }

                Button(action: { viewModel.hardDrop() }) {
                    HStack {
                        Image(systemName: "arrow.down.circle.fill")
                        Text("快速")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 100, height: 44)
                    .background(Color(red: 1.0, green: 0.42, blue: 0.42))
                    .cornerRadius(8)
                }
            }
        }
    }
}

// MARK: - Tetris Cell View
struct TetrisCellView: View {
    let color: Color

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: 22, height: 22)
            .cornerRadius(3)
    }
}
