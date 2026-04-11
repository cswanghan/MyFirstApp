//
//  BlockEliminationView.swift
//  MyFirstApp
//
//  Block Elimination Game View
//

import SwiftUI

struct BlockEliminationView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = BlockEliminationViewModel()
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

                // Score and stats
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
                            .foregroundColor(viewModel.moves <= 10 ? .red : .appPrimaryText)
                    }

                    VStack {
                        Text("连击")
                            .font(.system(size: 12))
                            .foregroundColor(.appSecondaryText)
                        Text("\(viewModel.combo)")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(viewModel.combo > 1 ? .orange : .appPrimaryText)
                    }
                }
                .padding(.vertical, 8)

                // Game board
                gameBoard
                    .padding(.horizontal, 16)

                // Combo indicator
                if viewModel.combo > 1 {
                    Text("\(viewModel.combo) 连击! +\(viewModel.combo * 10) 分")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.orange)
                        .transition(.scale)
                }

                // New game button
                Button(action: { viewModel.startNewGame() }) {
                    Text("重新开始")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.appAccent)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)

                Spacer()
            }
        }
        .onAppear {
            viewModel.startNewGame()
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
            Text("游戏结束!\n最终得分: \(viewModel.score)\n剩余步数: \(viewModel.moves)")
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

            Text("方块消除")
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

    // MARK: - Game Board

    private var gameBoard: some View {
        VStack(spacing: 4) {
            ForEach(0..<gridSize, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(0..<gridSize, id: \.self) { col in
                        let block = viewModel.blocks.first { $0.row == row && $0.col == col }
                        if let block = block {
                            EliminationBlockView(block: block)
                                .frame(width: tileSize, height: tileSize)
                                .onTapGesture {
                                    viewModel.selectBlock(row: row, col: col)
                                }
                        } else {
                            Rectangle()
                                .fill(Color.appCellBackground.opacity(0.3))
                                .frame(width: tileSize, height: tileSize)
                                .cornerRadius(6)
                        }
                    }
                }
            }
        }
        .padding(8)
        .background(Color.appCellBackground.opacity(0.5))
        .cornerRadius(12)
    }
}

// MARK: - Block View

struct EliminationBlockView: View {
    let block: BlockEliminationBlock

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(block.color)
                .shadow(color: block.color.opacity(0.5), radius: 2, x: 0, y: 1)

            if block.isSelected {
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.white, lineWidth: 3)
            }

            Text("\(block.number)")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
        }
    }
}

#Preview {
    BlockEliminationView()
}
