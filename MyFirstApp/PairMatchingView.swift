//
//  PairMatchingView.swift
//  MyFirstApp
//
//  Pair Matching Game View - Find and eliminate matching images
//

import SwiftUI

struct PairMatchingView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = PairMatchingViewModel()
    @State private var showGameOverAlert = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 6)

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Stats
                statsView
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
            Text("你成功完成了对对碰!\n得分: \(viewModel.score)\n步数: \(viewModel.moves)\n时间: \(viewModel.formatTime(viewModel.timeElapsed))")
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

            Text("对对碰")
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

    // MARK: - Stats View

    private var statsView: some View {
        HStack(spacing: 30) {
            VStack {
                Text("得分")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.score)")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            VStack {
                Text("步数")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.moves)")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            VStack {
                Text("时间")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text(viewModel.formatTime(viewModel.timeElapsed))
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            VStack {
                Text("配对")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.matchedPairs.count)/18")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Game Grid

    private var gameGrid: some View {
        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(Array(viewModel.cards.enumerated()), id: \.element.id) { index, card in
                PairCardView(
                    image: card.image,
                    isSelected: viewModel.isSelected(index),
                    isMatched: viewModel.isMatched(index)
                )
                .onTapGesture {
                    viewModel.selectCard(at: index)
                }
            }
        }
        .padding(10)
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

// MARK: - Pair Card View

struct PairCardView: View {
    let image: String
    let isSelected: Bool
    let isMatched: Bool

    var body: some View {
        ZStack {
            if isMatched {
                // Eliminated card - show empty
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.gray.opacity(0.3))
            } else if isSelected {
                // Selected - show image
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(red: 1.0, green: 0.25, blue: 0.5))
                    .shadow(color: .black.opacity(0.3), radius: 3, x: 0, y: 2)

                Text(image)
                    .font(.system(size: 24))
            } else {
                // Default - show card back
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.appAccent)
                    .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 2)

                Image(systemName: "square.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .opacity(isMatched ? 0.3 : 1.0)
    }
}

#Preview {
    PairMatchingView()
}
