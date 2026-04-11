//
//  Match3View.swift
//  MyFirstApp
//
//  Match-3 Game View
//

import SwiftUI

struct Match3View: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = Match3ViewModel()
    @State private var showGameOverAlert = false

    private let gridSize = 8
    private let tileSize: CGFloat = 40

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

                // Combo indicator
                if viewModel.combo > 1 {
                    Text("\(viewModel.combo) 连击!")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.orange)
                        .transition(.scale)
                }

                // New game button
                newGameButton
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)

                Spacer()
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

            Text("消消乐")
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
            ForEach(0..<gridSize, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<gridSize, id: \.self) { col in
                        let value = viewModel.board[row][col]
                        Match3TileView(
                            color: viewModel.getColor(value),
                            isSelected: viewModel.isSelected(row: row, col: col)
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

// MARK: - Match3 Tile View

struct Match3TileView: View {
    let color: Color
    let isSelected: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(color)
                .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 2)

            if isSelected {
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.white, lineWidth: 3)
            }
        }
    }
}

#Preview {
    Match3View()
}
