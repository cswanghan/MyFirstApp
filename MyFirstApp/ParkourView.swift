//
//  ParkourView.swift
//  MyFirstApp
//
//  Parkour Game View
//

import SwiftUI

struct ParkourView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ParkourViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Score and distance display
                scoreDisplay
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Game area
                gameArea
                    .padding(.top, 16)

                Spacer()
            }
        }
        .onChange(of: viewModel.gameOver) { _, gameOver in
            if gameOver {
                showGameOverAlert = true
            }
        }
        .alert("游戏结束!", isPresented: $showGameOverAlert) {
            Button("再来一局") {
                viewModel.resetGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("最终得分: \(viewModel.score)\n跑酷距离: \(Int(viewModel.distance))米")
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

            Text("跑酷游戏")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appPrimaryText)

            Spacer()

            Button(action: { viewModel.resetGame() }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appPrimaryText)
            }
        }
    }

    // MARK: - Score Display

    private var scoreDisplay: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("得分")
                    .font(.system(size: 14))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.score)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            Spacer()

            VStack(alignment: .center, spacing: 4) {
                Text("距离")
                    .font(.system(size: 14))
                    .foregroundColor(.appSecondaryText)
                Text("\(Int(viewModel.distance))m")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.blue)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("能量")
                    .font(.system(size: 14))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.energy)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.green)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.appCellBackground)
        .cornerRadius(12)
    }

    // MARK: - Game Area

    private var gameArea: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height

            ZStack {
                // Sky background
                Rectangle()
                    .fill(Color.cyan.opacity(0.3))
                    .frame(width: width, height: height)

                // Ground
                Rectangle()
                    .fill(Color(red: 0.4, green: 0.3, blue: 0.2))
                    .frame(width: width, height: 40)
                    .offset(y: height / 2 - 20)

                // Platforms
                ForEach(viewModel.platforms) { platform in
                    platformView(platform: platform, height: height)
                }

                // Coins
                ForEach(viewModel.coins) { coin in
                    coinView(coin: coin, height: height)
                }

                // Player
                playerView(height: height)

                // Obstacles
                ForEach(viewModel.obstacles) { obstacle in
                    obstacleView(obstacle: obstacle, height: height)
                }
            }
            .frame(width: width, height: height)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        viewModel.handleSwipe(value.location.x, direction: value.translation)
                    }
            )
        }
        .padding(.horizontal, 16)
    }

    private func platformView(platform: ParkourPlatform, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(Color(red: 0.3, green: 0.5, blue: 0.3))
            .frame(width: platform.width, height: 20)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.green, lineWidth: 2)
            )
            .offset(
                x: platform.x - UIScreen.main.bounds.width / 2 + 16,
                y: height / 2 - CGFloat(platform.y) - 30
            )
    }

    private func coinView(coin: ParkourCoin, height: CGFloat) -> some View {
        Circle()
            .fill(Color.yellow)
            .frame(width: 20, height: 20)
            .overlay(
                Circle()
                    .stroke(Color.orange, lineWidth: 2)
            )
            .offset(
                x: coin.x - UIScreen.main.bounds.width / 2 + 16,
                y: height / 2 - CGFloat(coin.y) - 30
            )
    }

    private func obstacleView(obstacle: ParkourObstacle, height: CGFloat) -> some View {
        Rectangle()
            .fill(Color.red)
            .frame(width: 30, height: 30)
            .overlay(
                Rectangle()
                    .fill(Color.white)
                    .frame(width: 10, height: 30)
            )
            .offset(
                x: obstacle.x - UIScreen.main.bounds.width / 2 + 16,
                y: height / 2 - CGFloat(obstacle.y) - 45
            )
    }

    private func playerView(height: CGFloat) -> some View {
        ZStack {
            // Body
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.blue)
                .frame(width: 30, height: 50)

            // Head
            Circle()
                .fill(Color.orange)
                .frame(width: 20, height: 20)
                .offset(y: -30)

            // Eyes
            Circle()
                .fill(Color.white)
                .frame(width: 8, height: 8)
                .offset(x: 4, y: -30)

            // Legs animation
            if viewModel.isJumping {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.blue)
                    .frame(width: 8, height: 15)
                    .offset(x: -8, y: 30)

                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.blue)
                    .frame(width: 8, height: 15)
                    .offset(x: 8, y: 30)
            } else {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.blue)
                    .frame(width: 8, height: 15)
                    .offset(x: -8, y: 25)

                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.blue)
                    .frame(width: 8, height: 15)
                    .offset(x: 8, y: 25)
            }
        }
        .offset(
            x: UIScreen.main.bounds.width / 2 - 100,
            y: height / 2 - CGFloat(viewModel.playerY) - 30
        )
    }
}

#Preview {
    ParkourView()
}
