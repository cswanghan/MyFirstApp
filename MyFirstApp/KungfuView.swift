//
//  KungfuView.swift
//  MyFirstApp
//
//  Kungfu Game View
//

import SwiftUI

struct KungfuView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = KungfuViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Dojo background
                LinearGradient(
                    colors: [Color(red: 0.2, green: 0.1, blue: 0.05), Color(red: 0.3, green: 0.2, blue: 0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score and combo
                    HStack {
                        Text("得分: \(viewModel.score)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)

                        Spacer()

                        Text("连击: \(viewModel.combo)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(viewModel.combo > 5 ? .yellow : .white)

                        Spacer()

                        Text("生命: \(viewModel.health)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(viewModel.health <= 30 ? .red : .white)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        // Dojo floor
                        Rectangle()
                            .fill(Color(red: 0.4, green: 0.25, blue: 0.1))
                            .cornerRadius(12)

                        // Player
                        Image(systemName: "figure.martial.arts")
                            .font(.system(size: 50))
                            .foregroundColor(.yellow)
                            .rotationEffect(.degrees(viewModel.facingRight ? 0 : 180))
                            .position(x: viewModel.playerX, y: viewModel.playerY)
                            .opacity(viewModel.isAttacking ? 0.7 : 1.0)

                        // Attack effect
                        if viewModel.isAttacking {
                            Circle()
                                .stroke(Color.yellow.opacity(0.8), lineWidth: 3)
                                .frame(width: 80, height: 80)
                                .position(x: viewModel.playerX + (viewModel.facingRight ? 40 : -40), y: viewModel.playerY)
                        }

                        // Enemies
                        ForEach(viewModel.enemies) { enemy in
                            Image(systemName: enemy.type.icon)
                                .font(.system(size: enemy.size))
                                .foregroundColor(enemy.type.color)
                                .rotationEffect(.degrees(enemy.facingRight ? 0 : 180))
                                .position(x: enemy.x, y: enemy.y)
                                .opacity(enemy.isHit ? 0.5 : 1.0)
                        }

                        // Start overlay
                        if !viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.yellow)
                                Text("点击开始游戏")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white)
                                Text("滑动移动，点击攻击")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                    }
                    .frame(height: geometry.size.height - 160)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                viewModel.movePlayer(to: value.location, in: geometry.size)
                            }
                    )
                    .onTapGesture {
                        if !viewModel.gameStarted {
                            viewModel.startGame(in: geometry.size)
                        } else {
                            viewModel.attack()
                        }
                    }

                    // Instructions
                    HStack(spacing: 20) {
                        Text("滑动移动")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.8))

                        Text("点击攻击")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.top, 8)

                    Spacer()
                }
            }
            .onAppear {
                viewModel.setGameSize(geometry.size)
            }
            .onChange(of: viewModel.isGameOver) { _, over in
                if over {
                    showGameOverAlert = true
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
                Text("游戏结束!\n最终得分: \(viewModel.score)\n最高连击: \(viewModel.maxCombo)")
            }
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }

            Spacer()

            Text("功夫游戏")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button(action: { viewModel.startNewGame() }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }
}

#Preview {
    KungfuView()
}
