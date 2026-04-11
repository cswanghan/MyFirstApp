//
//  JewelView.swift
//  MyFirstApp
//
//  Jewel Match-3 Game View
//

import SwiftUI

struct JewelView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = JewelViewModel()
    @State private var showGameOverAlert = false
    @State private var showLevelCompleteAlert = false

    private let rows = 8
    private let cols = 8
    private let tileSize: CGFloat = 42

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Level and target
                levelView
                    .padding(.horizontal, 16)

                // Score and moves
                scoreView
                    .padding(.horizontal, 16)

                // Game board
                gameBoard
                    .padding(.horizontal, 16)

                Spacer()

                // New game button
                newGameButton
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
        }
        .onChange(of: viewModel.isGameOver) { _, over in
            if over {
                showGameOverAlert = true
            }
        }
        .onChange(of: viewModel.isLevelComplete) { _, complete in
            if complete {
                showLevelCompleteAlert = true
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
            Text("游戏结束!\n最终得分: \(viewModel.score)")
        }
        .alert("恭喜过关!", isPresented: $showLevelCompleteAlert) {
            Button("下一关") {
                viewModel.nextLevel()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("恭喜通过第 \(viewModel.level) 关!\n得分: \(viewModel.score)")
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

            Text("宝石迷阵")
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

    // MARK: - Level View

    private var levelView: some View {
        HStack {
            Text("第 \(viewModel.level) 关")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.appPrimaryText)

            Spacer()

            Text("目标: \(viewModel.targetScore)")
                .font(.system(size: 14))
                .foregroundColor(.appSecondaryText)
        }
        .padding(.vertical, 4)
    }

    // MARK: - Score View

    private var scoreView: some View {
        HStack(spacing: 30) {
            VStack {
                Text("得分")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.score)")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(viewModel.score >= viewModel.targetScore ? .green : .appPrimaryText)
            }

            VStack {
                Text("步数")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.moves)")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(viewModel.moves <= 5 ? .red : .appPrimaryText)
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Game Board

    private var gameBoard: some View {
        VStack(spacing: 2) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<cols, id: \.self) { col in
                        let value = viewModel.board[row][col]
                        let isAnimating = viewModel.animatingTiles.contains("\(row)-\(col)")

                        JewelTileView(
                            color: viewModel.getColor(value),
                            icon: viewModel.getJewelIcon(value),
                            isSelected: viewModel.isSelected(row: row, col: col),
                            isAnimating: isAnimating
                        )
                        .frame(width: tileSize, height: tileSize)
                        .onTapGesture {
                            viewModel.selectTile(row: row, col: col)
                        }
                    }
                }
            }
        }
        .padding(8)
        .background(Color.appCellBackground)
        .cornerRadius(12)
    }

    // MARK: - New Game Button

    private var newGameButton: some View {
        Button(action: { viewModel.startNewGame() }) {
            Text("重新开始")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.appButtonBackground)
                .cornerRadius(10)
        }
    }
}

// MARK: - Jewel Tile View

struct JewelTileView: View {
    let color: Color
    let icon: String
    let isSelected: Bool
    let isAnimating: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(color == .clear ? 0 : 0.85))
                .shadow(color: color.opacity(0.5), radius: 3, x: 0, y: 2)

            if color != .clear {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }

            if isSelected {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white, lineWidth: 3)
            }

            if isAnimating {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.white.opacity(0.5))
                    .scaleEffect(1.2)
            }
        }
        .opacity(color == .clear ? 0 : 1)
    }
}

#Preview {
    JewelView()
}
