//
//  TankBattleView.swift
//  MyFirstApp
//
//  Tank Battle Game View - 坦克大战
//

import SwiftUI

struct TankBattleView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = TankBattleViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(red: 0.2, green: 0.3, blue: 0.15).ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score and health
                    HStack {
                        Text("得分: \(viewModel.score)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.yellow)

                        Spacer()

                        Text("生命: \(viewModel.playerHealth)%")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(viewModel.playerHealth <= 30 ? .red : .green)

                        Spacer()

                        Text("波次: \(viewModel.wave)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        // Ground
                        Color(red: 0.25, green: 0.35, blue: 0.2)
                            .cornerRadius(12)

                        // Obstacles
                        ForEach(viewModel.obstacles) { obstacle in
                            Rectangle()
                                .fill(obstacle.type == .steel ? Color.gray : Color(red: 0.5, green: 0.35, blue: 0.2))
                                .frame(width: obstacle.width, height: obstacle.height)
                                .position(x: obstacle.x, y: obstacle.y)
                        }

                        // Enemy tanks
                        ForEach(viewModel.enemies) { enemy in
                            VStack(spacing: 2) {
                                Image(systemName: enemy.type.icon)
                                    .font(.system(size: enemy.size))
                                    .foregroundColor(enemy.type.color)
                                    .rotationEffect(.degrees(180))

                                // Health bar
                                Rectangle()
                                    .fill(Color.red)
                                    .frame(width: 25, height: 3)
                                    .overlay(
                                        Rectangle()
                                            .fill(Color.green)
                                            .frame(width: 25 * CGFloat(enemy.health) / CGFloat(enemy.type.health), height: 3)
                                    )
                            }
                            .position(x: enemy.x, y: enemy.y)
                        }

                        // Player bullets
                        ForEach(viewModel.bullets) { bullet in
                            Rectangle()
                                .fill(Color.yellow)
                                .frame(width: 6, height: 10)
                                .position(x: bullet.x, y: bullet.y)
                        }

                        // Player tank
                        VStack(spacing: 2) {
                            Image(systemName: "🚜")
                                .font(.system(size: 35))
                                .foregroundColor(.green)

                            Rectangle()
                                .fill(Color.green)
                                .frame(width: 35, height: 4)
                                .overlay(
                                    Rectangle()
                                        .fill(Color.red)
                                        .frame(width: 35 * CGFloat(viewModel.playerHealth) / 100, height: 4)
                                )
                        }
                        .rotationEffect(.degrees(viewModel.facingAngle))
                        .position(x: viewModel.playerX, y: viewModel.playerY)

                        // Start overlay
                        if !viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Image(systemName: "shield.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.green)
                                Text("点击开始游戏")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .frame(height: geometry.size.height - 200)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                viewModel.movePlayer(to: value.location)
                            }
                    )
                    .onTapGesture {
                        if !viewModel.gameStarted {
                            viewModel.startGame()
                        } else {
                            viewModel.shoot()
                        }
                    }

                    // Controls info
                    HStack(spacing: 20) {
                        Text("滑动移动")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)

                        Text("点击射击")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 8)

                    Spacer()
                }
            }
            .onAppear {
                viewModel.setGameSize(width: geometry.size.width - 32, height: geometry.size.height - 200)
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
                Text("游戏结束!\n最终得分: \(viewModel.score)\n波次: \(viewModel.wave)")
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

            Text("坦克大战")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.green)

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
    TankBattleView()
}
