//
//  DiamondView.swift
//  MyFirstApp
//
//  Diamond Match-3 Game View
//

import SwiftUI

struct DiamondView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = DiamondViewModel()
    @State private var showGameOverAlert = false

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

            Text("钻石迷情")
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

    // MARK: - Score View

    private var scoreView: some View {
        HStack(spacing: 40) {
            VStack {
                Text("得分")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.score)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            VStack {
                Text("步数")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.moves)")
                    .font(.system(size: 24, weight: .bold))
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

                        DiamondTileView(
                            color: viewModel.getColor(value),
                            icon: viewModel.getGemIcon(value),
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

// MARK: - Diamond Tile View

struct DiamondTileView: View {
    let color: Color
    let icon: String
    let isSelected: Bool
    let isAnimating: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(color == .clear ? 0 : 0.9))
                .shadow(color: .black.opacity(0.3), radius: 3, x: 0, y: 2)

            if color != .clear {
                Image(systemName: icon)
                    .font(.system(size: 22))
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
    DiamondView()
}
