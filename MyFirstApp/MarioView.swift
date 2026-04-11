//
//  MarioView.swift
//  MyFirstApp
//
//  Mario-style Platform Game View
//

import SwiftUI

struct MarioView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = MarioViewModel()
    @State private var showGameOverAlert = false
    @State private var showWinAlert = false

    private let gameWidth: CGFloat = 360
    private let gameHeight: CGFloat = 400

    var body: some View {
        ZStack {
            Color(red: 0.2, green: 0.4, blue: 0.8)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Score and lives
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text("\(viewModel.score)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    HStack(spacing: 4) {
                        ForEach(0..<viewModel.lives, id: \.self) { _ in
                            Image(systemName: "heart.fill")
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(.horizontal, 16)

                // Game area
                gameArea
                    .padding(.horizontal, 16)
                    .frame(height: gameHeight)

                Spacer()

                // Control buttons
                controlButtons
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
        }
        .onChange(of: viewModel.isGameOver) { _, over in
            if over {
                showGameOverAlert = true
            }
        }
        .onChange(of: viewModel.isWin) { _, win in
            if win {
                showWinAlert = true
            }
        }
        .alert("游戏结束", isPresented: $showGameOverAlert) {
            Button("再来一局") {
                viewModel.startNewGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("游戏结束!\n最终得分: \(viewModel.score)")
        }
        .alert("恭喜通关!", isPresented: $showWinAlert) {
            Button("再来一局") {
                viewModel.startNewGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("恭喜通关!\n最终得分: \(viewModel.score)")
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

            Text("超级玛丽")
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

    // MARK: - Game Area

    private var gameArea: some View {
        ZStack {
            // Sky
            Color(red: 0.4, green: 0.6, blue: 1.0)

            // Clouds
            ForEach(0..<3, id: \.self) { i in
                CloudView()
                    .position(x: CGFloat(i * 150 + 50), y: 50)
            }

            // Platforms
            ForEach(viewModel.platforms.indices, id: \.self) { index in
                let platform = viewModel.platforms[index]
                if index == 0 {
                    // Ground
                    Rectangle()
                        .fill(Color(red: 0.4, green: 0.2, blue: 0.0))
                        .frame(width: platform.width, height: platform.height)
                        .position(x: platform.midX, y: platform.midY)
                } else {
                    // Platform
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(red: 0.6, green: 0.3, blue: 0.1))
                        .frame(width: platform.width, height: platform.height)
                        .position(x: platform.midX, y: platform.midY)
                }
            }

            // Coins
            ForEach(viewModel.coins.indices, id: \.self) { index in
                let coin = viewModel.coins[index]
                ZStack {
                    Circle()
                        .fill(Color.yellow)
                        .frame(width: coin.width, height: coin.height)
                    Circle()
                        .stroke(Color.orange, lineWidth: 2)
                        .frame(width: coin.width, height: coin.height)
                }
                .position(x: coin.midX, y: coin.midY)
            }

            // Enemies
            ForEach(viewModel.enemies.indices, id: \.self) { index in
                let enemy = viewModel.enemies[index]
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.brown)
                        .frame(width: enemy.width, height: enemy.height)
                    // Eyes
                    Circle()
                        .fill(Color.white)
                        .frame(width: 8, height: 8)
                        .position(x: enemy.minX + 6, y: enemy.minY + 8)
                    Circle()
                        .fill(Color.white)
                        .frame(width: 8, height: 8)
                        .position(x: enemy.minX + 18, y: enemy.minY + 8)
                    Circle()
                        .fill(Color.black)
                        .frame(width: 4, height: 4)
                        .position(x: enemy.minX + 7, y: enemy.minY + 8)
                    Circle()
                        .fill(Color.black)
                        .frame(width: 4, height: 4)
                        .position(x: enemy.minX + 19, y: enemy.minY + 8)
                }
                .position(x: enemy.midX, y: enemy.midY)
            }

            // Flag
            let flag = viewModel.flagPosition
            ZStack {
                Rectangle()
                    .fill(Color.brown)
                    .frame(width: 6, height: flag.height)
                    .position(x: flag.minX + 3, y: flag.midY)
                Triangle()
                    .fill(Color.green)
                    .frame(width: 30, height: 25)
                    .position(x: flag.minX + 20, y: flag.minY + 15)
            }

            // Player
            playerView
        }
        .cornerRadius(12)
    }

    // MARK: - Player View

    private var playerView: some View {
        let playerX = viewModel.playerX
        let playerY = viewModel.playerY
        let size: CGFloat = 30

        return ZStack {
            // Body
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.red)
                .frame(width: size, height: size)
                .position(x: playerX + size/2, y: playerY + size/2)

            // Hat
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.red)
                .frame(width: size, height: 8)
                .position(x: playerX + size/2, y: playerY + 4)

            // Face
            Circle()
                .fill(Color(red: 1.0, green: 0.8, blue: 0.6))
                .frame(width: 18, height: 16)
                .position(x: playerX + size/2, y: playerY + 16)

            // Eyes
            Circle()
                .fill(Color.black)
                .frame(width: 4, height: 4)
                .position(x: playerX + 10, y: playerY + 14)
            Circle()
                .fill(Color.black)
                .frame(width: 4, height: 4)
                .position(x: playerX + 20, y: playerY + 14)
        }
    }

    // MARK: - Control Buttons

    private var controlButtons: some View {
        HStack(spacing: 20) {
            // Left
            Button(action: { viewModel.moveLeft() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 50)
                    .background(Color.gray.opacity(0.7))
                    .cornerRadius(10)
            }
            .buttonStyle(PlainButtonStyle())

            // Jump
            Button(action: { viewModel.jump() }) {
                Text("跳")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 80, height: 50)
                    .background(Color.green)
                    .cornerRadius(10)
            }
            .buttonStyle(PlainButtonStyle())

            // Right
            Button(action: { viewModel.moveRight() }) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 50)
                    .background(Color.gray.opacity(0.7))
                    .cornerRadius(10)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}

// MARK: - Cloud View

struct CloudView: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.8))
                .frame(width: 40, height: 40)
            Circle()
                .fill(Color.white.opacity(0.8))
                .frame(width: 30, height: 30)
                .offset(x: -15, y: 5)
            Circle()
                .fill(Color.white.opacity(0.8))
                .frame(width: 30, height: 30)
                .offset(x: 15, y: 5)
        }
    }
}

// MARK: - Triangle Shape

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    MarioView()
}
