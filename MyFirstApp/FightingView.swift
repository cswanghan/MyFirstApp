//
//  FightingView.swift
//  MyFirstApp
//
//  Fighting Game View - 拳皇格斗
//

import SwiftUI

struct FightingView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = FightingViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.appMainBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score and round
                    HStack {
                        Text("玩家: \(viewModel.playerHealth)%")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(viewModel.playerHealth <= 30 ? .red : .appPrimaryText)

                        Spacer()

                        Text("回合: \(viewModel.round)/3")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.appPrimaryText)

                        Spacer()

                        Text("对手: \(viewModel.enemyHealth)%")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(viewModel.enemyHealth <= 30 ? .red : .appPrimaryText)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        Color.appCellBackground
                            .cornerRadius(12)

                        // Enemy
                        VStack {
                            Spacer()
                            Text(viewModel.enemyState.emoji)
                                .font(.system(size: 60))
                                .offset(y: viewModel.enemyHit ? -20 : 0)
                                .opacity(viewModel.enemyHit ? 0.5 : 1)
                        }

                        // Player
                        VStack {
                            Spacer()
                            Text(viewModel.playerState.emoji)
                                .font(.system(size: 60))
                                .offset(y: viewModel.playerHit ? -20 : 0)
                                .opacity(viewModel.playerHit ? 0.5 : 1)
                        }

                        // Action buttons overlay when game not started
                        if !viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Image(systemName: "flame.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(Color(red: 1.0, green: 0.27, blue: 0.0))
                                Text("点击开始游戏")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.appPrimaryText)
                            }
                        }
                    }
                    .frame(height: geometry.size.height - 200)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    // Action buttons
                    if viewModel.gameStarted && !viewModel.isGameOver {
                        HStack(spacing: 20) {
                            Button(action: { viewModel.attack() }) {
                                VStack {
                                    Image(systemName: "hand.raised.fill")
                                        .font(.system(size: 24))
                                    Text("攻击")
                                        .font(.system(size: 14))
                                }
                                .foregroundColor(.white)
                                .frame(width: 70, height: 70)
                                .background(Color.red)
                                .cornerRadius(35)
                            }

                            Button(action: { viewModel.defend() }) {
                                VStack {
                                    Image(systemName: "shield.fill")
                                        .font(.system(size: 24))
                                    Text("防御")
                                        .font(.system(size: 14))
                                }
                                .foregroundColor(.white)
                                .frame(width: 70, height: 70)
                                .background(Color.blue)
                                .cornerRadius(35)
                            }

                            Button(action: { viewModel.specialAttack() }) {
                                VStack {
                                    Image(systemName: "bolt.fill")
                                        .font(.system(size: 24))
                                    Text("必杀")
                                        .font(.system(size: 14))
                                }
                                .foregroundColor(.white)
                                .frame(width: 70, height: 70)
                                .background(Color.orange)
                                .cornerRadius(35)
                            }

                            Button(action: { viewModel.heal() }) {
                                VStack {
                                    Image(systemName: "heart.fill")
                                        .font(.system(size: 24))
                                    Text("回血")
                                        .font(.system(size: 14))
                                }
                                .foregroundColor(.white)
                                .frame(width: 70, height: 70)
                                .background(Color.green)
                                .cornerRadius(35)
                            }
                        }
                        .padding(.top, 8)
                    }

                    // Instructions
                    if !viewModel.gameStarted {
                        Text("点击屏幕开始游戏")
                            .font(.system(size: 14))
                            .foregroundColor(.appSecondaryText)
                            .padding(.top, 16)
                    }

                    Spacer()
                }
            }
            .onAppear {
                viewModel.setGameSize(width: geometry.size.width - 32, height: geometry.size.height - 200)
            }
            .onChange(of: viewModel.isGameOver) { _, over in
                if over {
                    showGameOverAlert = true
                }
            }
            .onChange(of: viewModel.roundWon) { _, won in
                if won {
                    viewModel.nextRound()
                }
            }
            .alert("游戏结束", isPresented: $showGameOverAlert) {
                Button("重新开始") {
                    viewModel.startNewGame()
                }
                Button("返回", role: .cancel) {
                    dismiss()
                }
            } message: {
                let result = viewModel.roundsWon > viewModel.round - viewModel.roundsWon ? "你赢了!" : "你输了!"
                Text("\(result)\n最终回合: \(viewModel.round)/3\n获胜回合: \(viewModel.roundsWon)")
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

            Text("拳皇格斗")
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
}

#Preview {
    FightingView()
}
