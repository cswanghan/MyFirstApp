//
//  RunnerView.swift
//  MyFirstApp
//
//  Runner Game View
//

import SwiftUI

struct RunnerView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = RunnerViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Score display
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
            Text("最终得分: \(viewModel.score)\n跑动距离: \(viewModel.distance)m")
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

            HStack(spacing: 4) {
                ForEach(0..<viewModel.lives, id: \.self) { _ in
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("距离")
                    .font(.system(size: 14))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.distance)m")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appPrimaryText)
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
            let groundHeight: CGFloat = 80

            ZStack {
                // Sky
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.3), Color.white]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // Ground
                Rectangle()
                    .fill(Color(red: 0.3, green: 0.5, blue: 0.2))
                    .frame(height: groundHeight)
                    .offset(y: height / 2 - groundHeight / 2)

                // Road lines
                roadLines(height: height, groundHeight: groundHeight)

                // Coins
                ForEach(viewModel.coins) { coin in
                    coinView(coin: coin, groundHeight: groundHeight, height: height)
                }

                // Obstacles
                ForEach(viewModel.obstacles) { obstacle in
                    obstacleView(obstacle: obstacle, groundHeight: groundHeight, height: height)
                }

                // Player
                playerView(groundHeight: groundHeight, height: height)

                // Start overlay
                if !viewModel.isPlaying {
                    startOverlay
                }
            }
            .frame(width: width, height: height)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if !viewModel.isPlaying {
                            viewModel.startGame()
                        }
                        viewModel.updatePlayerPosition(value.location.x, roadWidth: width)
                    }
            )
            .simultaneousGesture(
                TapGesture()
                    .onEnded {
                        if !viewModel.isPlaying {
                            viewModel.startGame()
                        } else {
                            viewModel.jump()
                        }
                    }
            )
        }
        .padding(.horizontal, 16)
    }

    private func roadLines(height: CGFloat, groundHeight: CGFloat) -> some View {
        ZStack {
            ForEach(0..<5, id: \.self) { i in
                Rectangle()
                    .fill(Color.white)
                    .frame(width: 60, height: 4)
                    .offset(y: CGFloat(i) * 80 - 160 + CGFloat(viewModel.roadOffset))
            }
        }
        .frame(height: height - groundHeight)
        .offset(y: -groundHeight / 2)
    }

    private func playerView(groundHeight: CGFloat, height: CGFloat) -> some View {
        let playerWidth: CGFloat = 40
        let playerHeight: CGFloat = 50

        return Image(systemName: "figure.run")
            .font(.system(size: 40))
            .foregroundColor(.orange)
            .frame(width: playerWidth, height: playerHeight)
            .position(
                x: viewModel.gameWidth / 2 + viewModel.playerOffsetX,
                y: height - groundHeight - playerHeight / 2 + viewModel.playerY - 10
            )
    }

    private func obstacleView(obstacle: RunnerObstacle, groundHeight: CGFloat, height: CGFloat) -> some View {
        let obstacleWidth: CGFloat = obstacle.type == .box ? 40 : 30
        let obstacleHeight: CGFloat = obstacle.type == .spike ? 20 : 40

        return Image(systemName: obstacle.type.icon)
            .font(.system(size: obstacleHeight))
            .foregroundColor(obstacle.type.color)
            .frame(width: obstacleWidth, height: obstacleHeight)
            .position(
                x: obstacle.x,
                y: height - groundHeight - obstacleHeight / 2 + obstacle.y - height + height
            )
            .offset(y: -groundHeight + obstacle.y)
    }

    private func coinView(coin: Coin, groundHeight: CGFloat, height: CGFloat) -> some View {
        return Image(systemName: "dollarsign.circle.fill")
            .font(.system(size: 25))
            .foregroundColor(.yellow)
            .frame(width: 30, height: 30)
            .position(x: coin.x, y: coin.y + height - groundHeight - 50)
    }

    private var startOverlay: some View {
        VStack(spacing: 16) {
            Image(systemName: "play.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)
            Text("点击开始游戏")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.appPrimaryText)
            Text("左右滑动移动，点击跳跃")
                .font(.system(size: 14))
                .foregroundColor(.appSecondaryText)
        }
        .padding(40)
        .background(Color.appCellBackground.opacity(0.9))
        .cornerRadius(16)
    }
}

#Preview {
    RunnerView()
}
