//
//  SubmarineView.swift
//  MyFirstApp
//
//  Submarine Game View
//

import SwiftUI

struct SubmarineView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SubmarineViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Ocean background
                LinearGradient(
                    colors: [Color.blue.opacity(0.8), Color.blue.opacity(0.4), Color.blue.opacity(0.6)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score and level
                    HStack {
                        Text("得分: \(viewModel.score)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)

                        Spacer()

                        Text("关卡: \(viewModel.level)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)

                        Spacer()

                        Text("氧气: \(Int(viewModel.oxygen))")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(viewModel.oxygen < 30 ? .red : .white)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        // Water effect
                        Color.blue.opacity(0.3)
                            .cornerRadius(12)

                        // Submarine
                        Image(systemName: "fish.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.yellow)
                            .rotationEffect(.degrees(90))
                            .position(x: viewModel.submarineX, y: viewModel.submarineY)

                        // Treasures
                        ForEach(viewModel.treasures) { treasure in
                            Image(systemName: treasure.type.icon)
                                .font(.system(size: treasure.size))
                                .foregroundColor(treasure.type.color)
                                .position(x: treasure.x, y: treasure.y)
                        }

                        // Enemies
                        ForEach(viewModel.enemies) { enemy in
                            Image(systemName: enemy.type.icon)
                                .font(.system(size: enemy.size))
                                .foregroundColor(enemy.type.color)
                                .rotationEffect(.degrees(enemy.type == .shark ? 90 : 0))
                                .position(x: enemy.x, y: enemy.y)
                        }

                        // Torpedoes
                        ForEach(viewModel.torpedoes) { torpedo in
                            Rectangle()
                                .fill(Color.red)
                                .frame(width: 20, height: 6)
                                .position(x: torpedo.x, y: torpedo.y)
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
                                Text("控制潜艇收集宝藏，躲避敌人")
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
                                viewModel.moveSubmarine(to: value.location, in: geometry.size)
                            }
                    )
                    .onTapGesture {
                        if !viewModel.gameStarted {
                            viewModel.startGame(in: geometry.size)
                        } else {
                            viewModel.fireTorpedo()
                        }
                    }

                    // Instructions
                    HStack(spacing: 20) {
                        Text("滑动移动")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.8))

                        Text("点击发射鱼雷")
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
                Text("游戏结束!\n最终得分: \(viewModel.score)\n到达关卡: \(viewModel.level)")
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

            Text("潜艇游戏")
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
    SubmarineView()
}
