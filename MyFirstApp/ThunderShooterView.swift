//
//  ThunderShooterView.swift
//  MyFirstApp
//
//  Thunder Shooter Game View - 雷电射击
//

import SwiftUI

struct ThunderShooterView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ThunderShooterViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(red: 0.1, green: 0.1, blue: 0.2).ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score and power
                    HStack {
                        Text("得分: \(viewModel.score)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.yellow)

                        Spacer()

                        Text("能量: \(viewModel.powerLevel)%")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.orange)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        // Background stars
                        ForEach(viewModel.stars) { star in
                            Circle()
                                .fill(Color.white.opacity(Double(star.opacity)))
                                .frame(width: star.size, height: star.size)
                                .position(x: star.x, y: star.y)
                        }

                        // Enemies
                        ForEach(viewModel.enemies) { enemy in
                            ZStack {
                                Image(systemName: enemy.type.icon)
                                    .font(.system(size: enemy.size))
                                    .foregroundColor(enemy.type.color)
                                    .rotationEffect(.degrees(enemy.rotation))

                                if enemy.isBoss {
                                    Text("BOSS")
                                        .font(.system(size: 8, weight: .bold))
                                        .foregroundColor(.red)
                                        .offset(y: -25)
                                }
                            }
                            .position(x: enemy.x, y: enemy.y)
                        }

                        // Bullets
                        ForEach(viewModel.bullets) { bullet in
                            Rectangle()
                                .fill(bullet.isSuper ? Color.cyan : Color.yellow)
                                .frame(width: bullet.isSuper ? 8 : 4, height: bullet.isSuper ? 20 : 12)
                                .position(x: bullet.x, y: bullet.y)
                        }

                        // Power bullets
                        ForEach(viewModel.powerBullets) { bullet in
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.cyan)
                                .position(x: bullet.x, y: bullet.y)
                        }

                        // Player
                        Image(systemName: "airplane")
                            .font(.system(size: 40))
                            .foregroundColor(viewModel.powerLevel >= 100 ? .cyan : .white)
                            .rotationEffect(.degrees(-90))
                            .position(x: viewModel.playerX, y: geometry.size.height - 80)

                        // Start overlay
                        if !viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Image(systemName: "bolt.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.yellow)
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
                        } else {
                            if viewModel.powerLevel >= 100 {
                                viewModel.useSuperPower()
                            } else {
                                viewModel.shoot()
                            }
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

                        if viewModel.powerLevel >= 100 {
                            Text("必杀!")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.cyan)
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
                Text("游戏结束!\n最终得分: \(viewModel.score)\n击毁敌机: \(viewModel.enemiesDestroyed)")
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

            Text("雷电射击")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.yellow)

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
    ThunderShooterView()
}
