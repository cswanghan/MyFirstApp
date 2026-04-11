//
//  ThreeKingdomsCardView.swift
//  MyFirstApp
//
//  Three Kingdoms Card Game View
//

import SwiftUI

struct ThreeKingdomsCardView: View {
    @StateObject private var viewModel = ThreeKingdomsCardViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.appMainBackground
                .ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView

                // Game area
                gameArea

                // Message
                messageView

                Spacer()

                // Controls
                controlsView
            }
            .padding()
        }
        .alert("游戏结束", isPresented: $viewModel.showGameOver) {
            Button("再来一局") {
                viewModel.restart()
            }
        } message: {
            Text(viewModel.winner)
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primaryText)
                    .frame(width: 44, height: 44)
            }

            Spacer()

            Text("三国杀")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primaryText)

            Spacer()

            HStack(spacing: 16) {
                VStack {
                    Text("对手")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    HStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                        Text("\(viewModel.opponentHealth)")
                            .font(.headline)
                    }
                }
                VStack {
                    Text("分数")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(viewModel.opponentScore)")
                        .font(.headline)
                }
            }
            .frame(width: 100)
        }
    }

    // MARK: - Game Area

    private var gameArea: some View {
        VStack(spacing: 20) {
            // Opponent hand
            opponentArea

            // Played cards
            playedCardsArea

            // Player hand
            playerArea
        }
    }

    private var opponentArea: some View {
        VStack(spacing: 8) {
            HStack {
                Text("对手手牌")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("生命: \(viewModel.opponentHealth)")
                    .font(.caption)
                    .foregroundColor(.red)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(0..<viewModel.opponentHand.count, id: \.self) { _ in
                        CardBackView()
                    }
                }
            }
            .frame(height: 70)
        }
    }

    private var playedCardsArea: some View {
        HStack(spacing: 20) {
            VStack {
                Text("你")
                    .font(.caption)
                    .foregroundColor(.secondary)
                if let card = viewModel.playerPlayedCards.last {
                    CardView(card: card)
                        .frame(width: 50, height: 70)
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.5), lineWidth: 2)
                        .frame(width: 50, height: 70)
                }
            }

            Spacer()

            VStack {
                Text("VS")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)

                HStack(spacing: 8) {
                    Text("你: \(viewModel.playerScore)")
                        .font(.caption)
                    Text("对手: \(viewModel.opponentScore)")
                        .font(.caption)
                }
            }

            Spacer()

            VStack {
                Text("对手")
                    .font(.caption)
                    .foregroundColor(.secondary)
                if let card = viewModel.opponentPlayedCards.last {
                    CardView(card: card)
                        .frame(width: 50, height: 70)
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.5), lineWidth: 2)
                        .frame(width: 50, height: 70)
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }

    private var playerArea: some View {
        VStack(spacing: 8) {
            HStack {
                Text("你的手牌")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("生命: \(viewModel.playerHealth)")
                    .font(.caption)
                    .foregroundColor(.red)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(0..<viewModel.playerHand.count, id: \.self) { index in
                        let card = viewModel.playerHand[index]
                        CardView(card: card)
                            .frame(width: 60, height: 84)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(viewModel.selectedCardIndex == index ? Color.yellow : Color.clear, lineWidth: 3)
                            )
                            .onTapGesture {
                                if viewModel.currentPhase == .playPhase {
                                    viewModel.selectCard(at: index)
                                    viewModel.playCard(at: index)
                                }
                            }
                    }
                }
            }
            .frame(height: 100)
        }
    }

    // MARK: - Message

    private var messageView: some View {
        Text(viewModel.message)
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(.primaryText)
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .background(ThemeManager.shared.secondaryButtonBackground)
            .cornerRadius(8)
    }

    // MARK: - Controls

    private var controlsView: some View {
        HStack(spacing: 12) {
            Button(action: {
                viewModel.drawCard()
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "square.and.arrow.down")
                    Text("摸牌")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(viewModel.currentPhase == .drawPhase ? ThemeManager.shared.buttonBackground : Color.gray)
                .cornerRadius(GameConstants.buttonCornerRadius)
            }
            .disabled(viewModel.currentPhase != .drawPhase)

            Button(action: {
                viewModel.restart()
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.counterclockwise")
                    Text("新游戏")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(ThemeManager.shared.secondaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(ThemeManager.shared.secondaryButtonBackground)
                .cornerRadius(GameConstants.buttonCornerRadius)
            }
        }
    }
}

// MARK: - Card View

struct CardView: View {
    let card: Card

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)

            VStack {
                Text(card.displayName)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(card.color)

                Spacer()
            }
            .padding(8)
        }
    }
}

// MARK: - Card Back View

struct CardBackView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(
                    LinearGradient(
                        colors: [Color.red.opacity(0.8), Color.red.opacity(0.4)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.5), lineWidth: 2)
        }
        .frame(width: 50, height: 70)
    }
}

#Preview {
    ThreeKingdomsCardView()
}
