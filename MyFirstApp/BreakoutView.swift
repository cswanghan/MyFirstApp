//
//  BreakoutView.swift
//  MyFirstApp
//
//  Breakout Game View
//

import SwiftUI

struct BreakoutView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = BreakoutViewModel()
    @State private var showGameOverAlert = false
    @State private var showWinAlert = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.appMainBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score and lives
                    HStack {
                        Text("得分: \(viewModel.score)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.appPrimaryText)

                        Spacer()

                        Text("生命: \(viewModel.lives)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(viewModel.lives <= 1 ? .red : .appPrimaryText)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        Color.appCellBackground
                            .cornerRadius(12)

                        // Bricks
                        ForEach(viewModel.bricks) { brick in
                            if brick.isActive {
                                Rectangle()
                                    .fill(brick.color)
                                    .frame(width: brick.width, height: brick.height)
                                    .position(x: brick.x + brick.width / 2, y: brick.y + brick.height / 2)
                            }
                        }

                        // Paddle
                        Rectangle()
                            .fill(Color.appAccent)
                            .frame(width: 100, height: 16)
                            .position(x: viewModel.paddleX, y: viewModel.paddleY)

                        // Ball
                        Circle()
                            .fill(Color.white)
                            .frame(width: 16, height: 16)
                            .position(viewModel.ballPosition)

                        // Start overlay
                        if !viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.appAccent)
                                Text("点击开始游戏")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.appPrimaryText)
                            }
                        }
                    }
                    .frame(height: 480)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                viewModel.movePaddle(to: value.location.x)
                            }
                    )
                    .onTapGesture {
                        if !viewModel.gameStarted {
                            viewModel.startBall()
                        }
                    }

                    // Instructions
                    Text("左右滑动控制挡板")
                        .font(.system(size: 14))
                        .foregroundColor(.appSecondaryText)
                        .padding(.top, 8)

                    Spacer()
                }
            }
            .onAppear {
                viewModel.setGameSize(width: geometry.size.width - 32, height: 480)
                viewModel.startNewGame()
            }
        }
        .onChange(of: viewModel.isGameOver) { _, over in
            if over {
                showGameOverAlert = true
            }
        }
        .onChange(of: viewModel.isGameWon) { _, won in
            if won {
                showWinAlert = true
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
            Text("游戏结束!\n最终得分: \(viewModel.score)")
        }
        .alert("恭喜!", isPresented: $showWinAlert) {
            Button("再来一局") {
                viewModel.startNewGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("你成功打通了所有砖块!\n得分: \(viewModel.score)")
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

            Text("打砖块")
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
    BreakoutView()
}
