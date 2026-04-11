//
//  MemoryView.swift
//  MyFirstApp
//
//  Memory Card Game View
//

import SwiftUI

struct MemoryView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = MemoryViewModel()
    @State private var showGameOverAlert = false

    private let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]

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

                // Game grid
                gameGrid
                    .padding(.horizontal, 16)

                // New game button
                newGameButton
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)

                Spacer()
            }
        }
        .onChange(of: viewModel.isGameWon) { _, won in
            if won {
                showGameOverAlert = true
            }
        }
        .alert("恭喜!", isPresented: $showGameOverAlert) {
            Button("再来一局") {
                viewModel.startNewGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("你成功完成了记忆游戏!\n得分: \(viewModel.score)\n步数: \(viewModel.moves)")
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

            Text("记忆翻牌")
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
                    .foregroundColor(.appPrimaryText)
            }

            VStack {
                Text("配对")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.matchedIndices.count / 2)/8")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Game Grid

    private var gameGrid: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(Array(viewModel.cards.enumerated()), id: \.element.id) { index, card in
                MemoryCardView(
                    icon: card.icon,
                    isFlipped: viewModel.isFlipped(index),
                    isMatched: viewModel.isMatched(index)
                )
                .onTapGesture {
                    viewModel.flipCard(at: index)
                }
            }
        }
        .padding(12)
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

// MARK: - Memory Card View

struct MemoryCardView: View {
    let icon: String
    let isFlipped: Bool
    let isMatched: Bool

    var body: some View {
        ZStack {
            if isFlipped || isMatched {
                // Front side
                RoundedRectangle(cornerRadius: 8)
                    .fill(isMatched ? Color.green : Color(red: 0.69, green: 0.32, blue: 0.87))
                    .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 2)

                Text(icon)
                    .font(.system(size: 28))
            } else {
                // Back side
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.appAccent)
                    .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 2)

                Image(systemName: "questionmark")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .opacity(isMatched ? 0.6 : 1.0)
    }
}

#Preview {
    MemoryView()
}
