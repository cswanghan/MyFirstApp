//
//  MazeView.swift
//  MyFirstApp
//
//  Maze Game View
//

import SwiftUI

struct MazeView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = MazeViewModel()
    @State private var showWinAlert = false

    private let gridSize: CGFloat = 20

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.appMainBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Level and moves
                    HStack {
                        Text("关卡: \(viewModel.currentLevel)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.appPrimaryText)

                        Spacer()

                        Text("步数: \(viewModel.moves)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.appPrimaryText)

                        Spacer()

                        Text("时间: \(viewModel.formattedTime)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.appPrimaryText)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Maze grid
                    ZStack {
                        Color.appCellBackground
                            .cornerRadius(12)

                        // Maze walls and path
                        ForEach(0..<viewModel.mazeHeight, id: \.self) { row in
                            ForEach(0..<viewModel.mazeWidth, id: \.self) { col in
                                let cell = viewModel.maze[row][col]
                                Rectangle()
                                    .fill(cellColor(for: cell, row: row, col: col))
                                    .frame(width: gridSize, height: gridSize)
                                    .position(x: CGFloat(col) * gridSize + gridSize / 2,
                                             y: CGFloat(row) * gridSize + gridSize / 2)
                            }
                        }

                        // Player
                        Image(systemName: "figure.walk")
                            .font(.system(size: gridSize - 4))
                            .foregroundColor(.blue)
                            .position(x: CGFloat(viewModel.playerCol) * gridSize + gridSize / 2,
                                     y: CGFloat(viewModel.playerRow) * gridSize + gridSize / 2)

                        // Goal
                        Image(systemName: "flag.fill")
                            .font(.system(size: gridSize - 4))
                            .foregroundColor(.green)
                            .position(x: CGFloat(viewModel.goalCol) * gridSize + gridSize / 2,
                                     y: CGFloat(viewModel.goalRow) * gridSize + gridSize / 2)

                        // Start overlay
                        if !viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.green)
                                Text("点击开始游戏")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.appPrimaryText)
                                Text("使用方向键控制角色到达绿色旗帜")
                                    .font(.system(size: 14))
                                    .foregroundColor(.appSecondaryText)
                                    .multilineTextAlignment(.center)
                            }
                        }
                    }
                    .frame(width: CGFloat(viewModel.mazeWidth) * gridSize,
                           height: CGFloat(viewModel.mazeHeight) * gridSize)
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

                    // Controls
                    controlButtons
                        .padding(.top, 20)

                    Spacer()
                }
            }
            .onAppear {
                viewModel.generateMaze()
            }
            .onChange(of: viewModel.hasWon) { _, won in
                if won {
                    showWinAlert = true
                }
            }
            .alert("恭喜过关!", isPresented: $showWinAlert) {
                Button("下一关") {
                    viewModel.nextLevel()
                }
                Button("重玩", role: .cancel) {
                    viewModel.generateMaze()
                }
            } message: {
                Text("恭喜通过第 \(viewModel.currentLevel) 关!\n用时: \(viewModel.formattedTime)\n步数: \(viewModel.moves)")
            }
        }
    }

    private func cellColor(for cell: Int, row: Int, col: Int) -> Color {
        if row == viewModel.playerRow && col == viewModel.playerCol {
            return .blue.opacity(0.3)
        } else if row == viewModel.goalRow && col == viewModel.goalCol {
            return .green.opacity(0.3)
        }

        switch cell {
        case 1: // Wall
            return Color(red: 0.3, green: 0.2, blue: 0.1)
        case 0: // Path
            return Color(red: 0.9, green: 0.85, blue: 0.75)
        default:
            return Color(red: 0.9, green: 0.85, blue: 0.75)
        }
    }

    // MARK: - Control Buttons

    private var controlButtons: some View {
        VStack(spacing: 10) {
            // Up
            Button(action: { viewModel.move(direction: .up) }) {
                Image(systemName: "chevron.up")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 50)
                    .background(Color.blue)
                    .cornerRadius(10)
            }

            HStack(spacing: 20) {
                // Left
                Button(action: { viewModel.move(direction: .left) }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color.blue)
                        .cornerRadius(10)
                }

                // Down
                Button(action: { viewModel.move(direction: .down) }) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color.blue)
                        .cornerRadius(10)
                }

                // Right
                Button(action: { viewModel.move(direction: .right) }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color.blue)
                        .cornerRadius(10)
                }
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

            Text("迷宫游戏")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appPrimaryText)

            Spacer()

            Button(action: { viewModel.generateMaze() }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appPrimaryText)
            }
        }
    }
}

#Preview {
    MazeView()
}
