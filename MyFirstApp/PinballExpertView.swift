//
//  PinballExpertView.swift
//  MyFirstApp
//
//  Pinball Expert Game View
//

import SwiftUI

struct PinballExpertView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = PinballExpertViewModel()
    @State private var showGameOverAlert = false
    @FocusState private var isFocused: Bool

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.appMainBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score and level
                    HStack {
                        Text("得分: \(viewModel.score)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.appPrimaryText)

                        Spacer()

                        Text("等级: \(viewModel.level)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.appAccent)

                        Spacer()

                        Text("生命: \(viewModel.lives)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(viewModel.lives <= 1 ? .red : .appPrimaryText)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        Color.appCellBackground
                            .cornerRadius(12)

                        // Walls
                        Rectangle()
                            .fill(Color.gray.opacity(0.5))
                            .frame(width: 8, height: geometry.size.height - 120)
                            .position(x: 4, y: (geometry.size.height - 20) / 2)

                        Rectangle()
                            .fill(Color.gray.opacity(0.5))
                            .frame(width: 8, height: geometry.size.height - 120)
                            .position(x: geometry.size.width - 4, y: (geometry.size.height - 20) / 2)

                        // Bumpers
                        ForEach(viewModel.bumpers) { bumper in
                            Circle()
                                .fill(bumper.color)
                                .frame(width: bumper.radius * 2, height: bumper.radius * 2)
                                .position(x: bumper.x, y: bumper.y)
                        }

                        // Flippers
                        ForEach(viewModel.flippers) { flipper in
                            ExpertFlipperView(flipper: flipper)
                        }

                        // Ball
                        Circle()
                            .fill(Color.white)
                            .frame(width: 18, height: 18)
                            .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 0)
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
                                Text("左右按钮控制挡板")
                                    .font(.system(size: 14))
                                    .foregroundColor(.appSecondaryText)
                            }
                        }
                    }
                    .frame(height: geometry.size.height - 160)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .onTapGesture {
                        if !viewModel.gameStarted {
                            viewModel.startBall()
                        }
                    }

                    // Flipper buttons
                    HStack(spacing: 40) {
                        Button(action: { viewModel.flipLeft() }) {
                            HStack {
                                Image(systemName: "arrowtriangle.left.fill")
                                Text("左")
                            }
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 80, height: 50)
                            .background(Color(red: 1.0, green: 0.42, blue: 0.42))
                            .cornerRadius(10)
                        }

                        Button(action: { viewModel.flipRight() }) {
                            HStack {
                                Text("右")
                                Image(systemName: "arrowtriangle.right.fill")
                            }
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 80, height: 50)
                            .background(Color(red: 1.0, green: 0.42, blue: 0.42))
                            .cornerRadius(10)
                        }
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 16)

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
                Text("游戏结束!\n最终得分: \(viewModel.score)\n达到等级: \(viewModel.level)")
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

            Text("弹球专家")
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

// MARK: - Expert Flipper View

struct ExpertFlipperView: View {
    let flipper: ExpertFlipper

    var body: some View {
        let angle: Double = flipper.isUp ? (flipper.isLeft ? -35 : 35) : (flipper.isLeft ? 35 : -35)
        let xOffset: CGFloat = flipper.isLeft ? -35 : 35

        Rectangle()
            .fill(Color(red: 1.0, green: 0.42, blue: 0.42))
            .frame(width: 70, height: 14)
            .cornerRadius(7)
            .rotationEffect(.degrees(angle))
            .position(x: flipper.x + (flipper.isLeft ? xOffset : -xOffset), y: flipper.y)
    }
}

#Preview {
    PinballExpertView()
}
