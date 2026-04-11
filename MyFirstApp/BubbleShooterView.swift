//
//  BubbleShooterView.swift
//  MyFirstApp
//
//  Bubble Shooter Game View - 泡泡龙
//

import SwiftUI
import Combine

struct BubbleShooterView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = BubbleShooterViewModel()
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

                    // Score and level
                    HStack {
                        Text("得分: \(viewModel.score)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.yellow)

                        Spacer()

                        Text("关卡: \(viewModel.level)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)

                        Spacer()

                        if let next = viewModel.nextBubble {
                            HStack(spacing: 4) {
                                Text("下一个:")
                                    .font(.system(size: 12))
                                    .foregroundColor(.gray)
                                Circle()
                                    .fill(viewModel.bubbleColors[next.colorIndex])
                                    .frame(width: 20, height: 20)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        // Bubble grid
                        ForEach(0..<viewModel.bubbles.count, id: \.self) { row in
                            ForEach(0..<viewModel.bubbles[row].count, id: \.self) { col in
                                let bubble = viewModel.bubbles[row][col]
                                if bubble.colorIndex >= 0 {
                                    Circle()
                                        .fill(viewModel.bubbleColors[bubble.colorIndex])
                                        .frame(width: viewModel.bubbleRadius * 2, height: viewModel.bubbleRadius * 2)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                        )
                                        .position(x: bubble.x, y: bubble.y)
                                }
                            }
                        }

                        // Shooting bubble
                        if let shooting = viewModel.shootingBubble {
                            Circle()
                                .fill(viewModel.bubbleColors[shooting.colorIndex])
                                .frame(width: viewModel.bubbleRadius * 2, height: viewModel.bubbleRadius * 2)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                )
                                .position(x: shooting.x, y: shooting.y)
                        }

                        // Current bubble (ready to shoot)
                        if let current = viewModel.currentBubble, viewModel.shootingBubble == nil {
                            Circle()
                                .fill(viewModel.bubbleColors[current.colorIndex])
                                .frame(width: viewModel.bubbleRadius * 2, height: viewModel.bubbleRadius * 2)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                )
                                .position(x: current.x, y: current.y)
                        }

                        // Falling bubbles
                        ForEach(viewModel.fallingBubbles) { bubble in
                            Circle()
                                .fill(viewModel.bubbleColors[bubble.colorIndex])
                                .frame(width: viewModel.bubbleRadius * 2, height: viewModel.bubbleRadius * 2)
                                .position(x: bubble.x, y: bubble.y)
                        }

                        // Start game overlay
                        if !viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Image(systemName: "circle.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.pink)
                                Text("点击屏幕开始游戏")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .frame(height: geometry.size.height - 180)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if !viewModel.gameStarted {
                            viewModel.startGame()
                        }
                    }

                    // Shoot button and angle control
                    if viewModel.gameStarted && !viewModel.gameOver {
                        VStack(spacing: 8) {
                            // Angle slider
                            HStack {
                                Text("方向:")
                                    .foregroundColor(.white)
                                Slider(value: $viewModel.shooterAngle, in: -180...0)
                                    .accentColor(.pink)
                            }
                            .padding(.horizontal, 20)

                            // Shoot button
                            Button(action: { viewModel.shoot() }) {
                                Text("发射")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 120, height: 44)
                                    .background(Color.pink)
                                    .cornerRadius(22)
                            }
                            .disabled(viewModel.shootingBubble != nil)
                        }
                        .padding(.bottom, 8)
                    }

                    Spacer()
                }
            }
            .onAppear {
                viewModel.setGameSize(width: geometry.size.width - 32, height: geometry.size.height - 180)
            }
            .onReceive(Timer.publish(every: 0.03, on: .main, in: .common).autoconnect()) { _ in
                if viewModel.gameStarted && !viewModel.gameOver {
                    if viewModel.shootingBubble != nil {
                        viewModel.updateShootingBubble()
                    }
                    viewModel.updateFallingBubbles()
                }
            }
            .onChange(of: viewModel.gameOver) { _, over in
                if over {
                    showGameOverAlert = true
                }
            }
            .alert("游戏结束", isPresented: $showGameOverAlert) {
                Button("重新开始") {
                    viewModel.setupNewGame()
                }
                Button("返回", role: .cancel) {
                    dismiss()
                }
            } message: {
                Text("游戏结束!\n最终得分: \(viewModel.score)\n到达关卡: \(viewModel.level)")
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

            Text("泡泡龙")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button(action: { viewModel.setupNewGame() }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }
}

#Preview {
    BubbleShooterView()
}
