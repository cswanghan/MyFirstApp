//
//  AirplaneBattleView.swift
//  MyFirstApp
//
//  Airplane Battle Game View - 飞机大战
//

import SwiftUI

struct AirplaneBattleView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = AirplaneBattleViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(red: 0.0, green: 0.1, blue: 0.3).ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score and lives
                    HStack {
                        Text("得分: \(viewModel.score)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.yellow)

                        Spacer()

                        Text("生命: \(viewModel.lives)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(viewModel.lives <= 1 ? .red : .green)

                        Spacer()

                        Text("弹药: \(viewModel.ammo)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(viewModel.ammo <= 5 ? .red : .white)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        // Clouds
                        ForEach(viewModel.clouds) { cloud in
                            Image(systemName: "cloud.fill")
                                .font(.system(size: cloud.size))
                                .foregroundColor(.white.opacity(cloud.opacity))
                                .position(x: cloud.x, y: cloud.y)
                        }

                        // Enemy planes
                        ForEach(viewModel.enemies) { enemy in
                            ZStack {
                                Image(systemName: enemy.type.icon)
                                    .font(.system(size: enemy.size))
                                    .foregroundColor(enemy.type.color)
                                    .rotationEffect(.degrees(180))

                                if enemy.isBoss {
                                    Text("BOSS")
                                        .font(.system(size: 8, weight: .bold))
                                        .foregroundColor(.red)
                                        .offset(y: -25)
                                }
                            }
                            .position(x: enemy.x, y: enemy.y)
                        }

                        // Player bullets
                        ForEach(viewModel.bullets) { bullet in
                            Rectangle()
                                .fill(bullet.isMissile ? .red : .yellow)
                                .frame(width: bullet.isMissile ? 6 : 4, height: bullet.isMissile ? 16 : 10)
                                .position(x: bullet.x, y: bullet.y)
                        }

                        // Player plane
                        Image(systemName: "airplane")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(-90))
                            .position(x: viewModel.playerX, y: geometry.size.height - 80)

                        // Start overlay
                        if !viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Image(systemName: "airplane.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.white)
                                Text("点击开始游戏")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .frame(height: geometry.size.height - 180)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                viewModel.movePlayer(to: value.location.x)
                            }
                    )
                    .onTapGesture {
                        if !viewModel.gameStarted {
                            viewModel.startGame()
                        } else if viewModel.ammo > 0 {
                            viewModel.shoot()
                        }
                    }

                    // Instructions
                    HStack(spacing: 20) {
                        Text("滑动移动")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)

                        Text("点击射击")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)

                        if viewModel.ammo <= 5 {
                            Text("捡弹药!")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.red)
                        }
                    }
                    .padding(.top, 8)

                    Spacer()
                }
            }
            .onAppear {
                viewModel.setGameSize(width: geometry.size.width - 32, height: geometry.size.height - 180)
                viewModel.startNewGame()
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
                Text("游戏结束!\n最终得分: \(viewModel.score)\n击落敌机: \(viewModel.enemiesDestroyed)")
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

            Text("飞机大战")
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
    AirplaneBattleView()
}
