//
//  PinballView.swift
//  MyFirstApp
//
//  Pinball Game View
//

import SwiftUI

struct PinballView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = PinballViewModel()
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

                    // Score
                    HStack {
                        Text("得分: \(viewModel.score)")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.appPrimaryText)

                        Spacer()

                        if !viewModel.gameStarted {
                            Text("点击开始")
                                .font(.system(size: 14))
                                .foregroundColor(.appSecondaryText)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        Color.appCellBackground
                            .cornerRadius(12)

                        // Walls
                        Rectangle()
                            .fill(Color.gray)
                            .frame(width: 10, height: geometry.size.height - 120)
                            .position(x: 10, y: (geometry.size.height - 20) / 2)

                        Rectangle()
                            .fill(Color.gray)
                            .frame(width: 10, height: geometry.size.height - 120)
                            .position(x: geometry.size.width - 10, y: (geometry.size.height - 20) / 2)

                        // Bumpers
                        ForEach(viewModel.bumpers) { bumper in
                            Circle()
                                .fill(bumper.color)
                                .frame(width: bumper.radius * 2, height: bumper.radius * 2)
                                .position(x: bumper.x, y: bumper.y)
                        }

                        // Flippers
                        ForEach(viewModel.flippers) { flipper in
                            FlipperView(flipper: flipper)
                        }

                        // Ball
                        Circle()
                            .fill(Color.white)
                            .frame(width: 20, height: 20)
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
                            .background(Color(red: 0.19, green: 0.69, blue: 0.78))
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
                            .background(Color(red: 0.19, green: 0.69, blue: 0.78))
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
                    .foregroundColor(.appPrimaryText)
            }

            Spacer()

            Text("弹球")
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

// MARK: - Flipper View

struct FlipperView: View {
    let flipper: Flipper

    var body: some View {
        let angle: Double = flipper.isUp ? (flipper.isLeft ? -30 : 30) : (flipper.isLeft ? 30 : -30)
        let xOffset: CGFloat = flipper.isLeft ? -30 : 30

        Rectangle()
            .fill(Color(red: 0.19, green: 0.69, blue: 0.78))
            .frame(width: 60, height: 12)
            .cornerRadius(6)
            .rotationEffect(.degrees(angle))
            .position(x: flipper.x + (flipper.isLeft ? xOffset : -xOffset), y: flipper.y)
    }
}

#Preview {
    PinballView()
}
