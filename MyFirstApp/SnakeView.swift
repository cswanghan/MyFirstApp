//
//  SnakeView.swift
//  MyFirstApp
//
//  Snake Game View
//

import SwiftUI

struct SnakeView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SnakeViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Game grid
                gameGrid
                    .padding(.horizontal, 16)

                // Score
                scoreView
                    .padding(.horizontal, 16)

                // Control buttons
                controlButtons
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
        }
        .onChange(of: viewModel.gameState) { _, newState in
            if newState == .gameOver {
                showGameOverAlert = true
            }
        }
        .alert("游戏结束", isPresented: $showGameOverAlert) {
            Button("重新开始") {
                viewModel.resetGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("最终得分: \(viewModel.score)")
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primaryText)
            }

            Spacer()

            Text("贪吃蛇")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primaryText)

            Spacer()

            Button(action: {
                if viewModel.gameState == .playing {
                    if viewModel.isPaused {
                        viewModel.resumeGame()
                    } else {
                        viewModel.pauseGame()
                    }
                }
            }) {
                Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primaryText)
            }
        }
    }

    // MARK: - Game Grid

    private var gameGrid: some View {
        VStack(spacing: 1) {
            ForEach(0..<viewModel.gridSize, id: \.self) { row in
                HStack(spacing: 1) {
                    ForEach(0..<viewModel.gridSize, id: \.self) { col in
                        SnakeCellView(color: viewModel.getCellColor(x: col, y: row))
                    }
                }
            }
        }
        .padding(4)
        .background(Color(red: 0.2, green: 0.2, blue: 0.2))
        .cornerRadius(8)
    }

    // MARK: - Score View

    private var scoreView: some View {
        HStack {
            Text("得分: \(viewModel.score)")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primaryText)

            Spacer()

            Text("速度: \(String(format: "%.1f", 0.3 / viewModel.speed))")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Control Buttons

    private var controlButtons: some View {
        VStack(spacing: 12) {
            // Up button
            Button(action: { viewModel.changeDirection(.up) }) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 50)
                    .background(Color(red: 0.2, green: 0.6, blue: 0.2))
                    .cornerRadius(8)
            }

            // Middle row - Left, Down, Right
            HStack(spacing: 20) {
                Button(action: { viewModel.changeDirection(.left) }) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color(red: 0.2, green: 0.6, blue: 0.2))
                        .cornerRadius(8)
                }

                Button(action: { viewModel.changeDirection(.down) }) {
                    Image(systemName: "arrow.down")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color(red: 0.2, green: 0.6, blue: 0.2))
                        .cornerRadius(8)
                }

                Button(action: { viewModel.changeDirection(.right) }) {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color(red: 0.2, green: 0.6, blue: 0.2))
                        .cornerRadius(8)
                }
            }
        }
    }
}

// MARK: - Snake Cell View

struct SnakeCellView: View {
    let color: Color

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: 15, height: 15)
            .cornerRadius(2)
    }
}

#Preview {
    SnakeView()
}
