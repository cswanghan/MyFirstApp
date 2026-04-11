//
//  StarTrekView.swift
//  MyFirstApp
//
//  Star Trek Space Game View
//

import SwiftUI

struct StarTrekView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = StarTrekViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Space background
                LinearGradient(
                    gradient: Gradient(colors: [Color.black, Color(red: 0.05, green: 0.05, blue: 0.15)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score and stats
                    HStack {
                        Text("得分: \(viewModel.score)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)

                        Spacer()

                        Text("生命: \(viewModel.lives)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(viewModel.lives <= 1 ? .red : .green)

                        Spacer()

                        Text("波次: \(viewModel.wave)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.yellow)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        // Stars background
                        ForEach(viewModel.stars) { star in
                            Circle()
                                .fill(Color.white.opacity(star.opacity))
                                .frame(width: star.size, height: star.size)
                                .position(x: star.x, y: star.y)
                        }

                        // Enemies
                        ForEach(viewModel.enemies) { enemy in
                            ZStack {
                                // Enemy ship
                                Image(systemName: enemy.type.icon)
                                    .font(.system(size: 30))
                                    .foregroundColor(enemy.type.color)
                                    .rotationEffect(.degrees(180))

                                // Health bar
                                if enemy.health > 1 {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.5))
                                        .frame(width: 30, height: 4)
                                        .offset(y: -20)

                                    Rectangle()
                                        .fill(Color.green)
                                        .frame(width: CGFloat(enemy.health) / CGFloat(enemy.maxHealth) * 30, height: 4)
                                        .offset(y: -20)
                                }
                            }
                            .position(x: enemy.x, y: enemy.y)
                        }

                        // Bullets
                        ForEach(viewModel.bullets) { bullet in
                            Rectangle()
                                .fill(bullet.isEnemy ? Color.red : Color.cyan)
                                .frame(width: bullet.isEnemy ? 4 : 3, height: bullet.isEnemy ? 10 : 12)
                                .position(x: bullet.x, y: bullet.y)
                        }

                        // Player ship
                        Image(systemName: "airplane")
                            .font(.system(size: 45))
                            .foregroundColor(.cyan)
                            .rotationEffect(.degrees(-90))
                            .position(x: viewModel.playerX, y: geometry.size.height - 70)
                            .shadow(color: .cyan.opacity(0.5), radius: 10)

                        // Start overlay
                        if !viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.cyan)
                                Text("点击开始游戏")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white)
                                Text("滑动移动  点击射击")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .frame(height: geometry.size.height - 160)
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
                    }
                    .padding(.top, 8)

                    Spacer()
                }
            }
            .onAppear {
                viewModel.setGameSize(width: geometry.size.width - 32, height: geometry.size.height - 160)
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
                Text("游戏结束!\n最终得分: \(viewModel.score)\n达到波次: \(viewModel.wave)")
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

            Text("星际迷航")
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
    StarTrekView()
}
