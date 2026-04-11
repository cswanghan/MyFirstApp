//
//  ZumaView.swift
//  MyFirstApp
//
//  Zuma Game View
//

import SwiftUI

struct ZumaView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ZumaViewModel()
    @State private var showGameOverAlert = false
    @State private var dragLocation: CGPoint = .zero

    private let ballRadius: CGFloat = 12

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(red: 0.1, green: 0.1, blue: 0.15)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score and lives
                    HStack {
                        Text("得分: \(viewModel.score)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)

                        Spacer()

                        Text("连击: \(viewModel.chainCount)x")
                            .font(.system(size: 14))
                            .foregroundColor(viewModel.chainCount > 0 ? .yellow : .gray)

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
                        Color(red: 0.15, green: 0.15, blue: 0.2)
                            .cornerRadius(12)

                        // Spiral path (decorative)
                        Path { path in
                            if viewModel.spiralPath.count > 1 {
                                path.move(to: viewModel.spiralPath[0])
                                for point in viewModel.spiralPath.dropFirst() {
                                    path.addLine(to: point)
                                }
                            }
                        }
                        .stroke(Color(red: 0.3, green: 0.3, blue: 0.4), lineWidth: 30)

                        // Skull at the end
                        if viewModel.spiralPath.count > 10 {
                            Text("💀")
                                .font(.system(size: 30))
                                .position(x: viewModel.spiralPath[viewModel.spiralPath.count - 5].x,
                                         y: viewModel.spiralPath[viewModel.spiralPath.count - 5].y)
                        }

                        // Balls on path
                        ForEach(viewModel.balls) { ball in
                            if !ball.isShot {
                                Circle()
                                    .fill(ball.color.uiColor)
                                    .frame(width: ballRadius * 2, height: ballRadius * 2)
                                    .position(ball.position)
                                    .shadow(color: ball.color.uiColor.opacity(0.5), radius: 2)
                            }
                        }

                        // Shot balls
                        ForEach(viewModel.balls) { ball in
                            if ball.isShot {
                                Circle()
                                    .fill(ball.color.uiColor)
                                    .frame(width: ballRadius * 2, height: ballRadius * 2)
                                    .position(ball.position)
                            }
                        }

                        // Shooter
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()

                                ZStack {
                                    // Current ball
                                    Circle()
                                        .fill(viewModel.currentBallColor.uiColor)
                                        .frame(width: ballRadius * 2, height: ballRadius * 2)

                                    // Next ball indicator
                                    Circle()
                                        .fill(viewModel.nextBallColor.uiColor)
                                        .frame(width: ballRadius, height: ballRadius)
                                        .offset(x: 20, y: 10)
                                }
                                .rotationEffect(.degrees(viewModel.shooterAngle))
                            }
                        }
                        .padding(40)

                        // Start overlay
                        if !viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(Color(red: 1.0, green: 0.8, blue: 0.0))
                                Text("点击开始游戏")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white)
                                Text("点击发射球，3个或更多同色消除")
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
                                viewModel.updateShooterAngle(to: value.location)
                                dragLocation = value.location
                            }
                    )
                    .simultaneousGesture(
                        TapGesture()
                            .onEnded { _ in
                                if !viewModel.gameStarted {
                                    viewModel.startGame()
                                } else {
                                    viewModel.shootBall(at: dragLocation)
                                }
                            }
                    )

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
                Text("游戏结束!\n最终得分: \(viewModel.score)")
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

            Text("祖玛")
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
    ZumaView()
}
