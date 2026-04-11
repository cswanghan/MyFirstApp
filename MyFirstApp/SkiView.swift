//
//  SkiView.swift
//  MyFirstApp
//
//  Skiing Game View
//

import SwiftUI

struct SkiView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SkiViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Snow background
                LinearGradient(
                    gradient: Gradient(colors: [Color.white, Color(red: 0.9, green: 0.95, blue: 1.0)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score and lives
                    HStack {
                        VStack(alignment: .leading) {
                            Text("得分: \(viewModel.score)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.appPrimaryText)
                            Text("距离: \(viewModel.distance)m")
                                .font(.system(size: 12))
                                .foregroundColor(.appSecondaryText)
                        }

                        Spacer()

                        HStack(spacing: 4) {
                            ForEach(0..<viewModel.lives, id: \.self) { _ in
                                Image(systemName: "heart.fill")
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        // Snow ground
                        Color(red: 0.95, green: 0.97, blue: 1.0)
                            .cornerRadius(12)

                        // Ski tracks (decorative lines)
                        Path { path in
                            for i in stride(from: 30, to: geometry.size.width - 32, by: 60) {
                                path.move(to: CGPoint(x: i, y: 0))
                                path.addLine(to: CGPoint(x: i, y: geometry.size.height - 160))
                            }
                        }
                        .stroke(Color(red: 0.85, green: 0.9, blue: 0.95), lineWidth: 2)

                        // Obstacles
                        ForEach(viewModel.obstacles) { obstacle in
                            Text(obstacle.type.icon)
                                .font(.system(size: 30))
                                .position(x: obstacle.x, y: obstacle.y)
                        }

                        // Player (skier)
                        Image(systemName: "figure.skiing.downhill")
                            .font(.system(size: 35))
                            .foregroundColor(Color(red: 0.2, green: 0.4, blue: 0.8))
                            .position(x: viewModel.playerX, y: geometry.size.height - 60)

                        // Start overlay
                        if !viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(Color(red: 0.2, green: 0.6, blue: 1.0))
                                Text("点击开始游戏")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.appPrimaryText)
                                Text("左右滑动躲避障碍物")
                                    .font(.system(size: 14))
                                    .foregroundColor(.appSecondaryText)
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
                        }
                    }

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
                Text("游戏结束!\n最终得分: \(viewModel.score)\n滑行距离: \(viewModel.distance)m")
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

            Text("滑雪大冒险")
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
    SkiView()
}
