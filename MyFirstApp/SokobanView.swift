//
//  SokobanView.swift
//  MyFirstApp
//
//  Sokoban Game View
//

import SwiftUI

struct SokobanView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SokobanViewModel()
    @State private var showLevelCompleteAlert = false

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Score info
                scoreView
                    .padding(.horizontal, 16)

                // Game grid
                gameGrid
                    .padding(.horizontal, 16)

                // Controls
                controlsView
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)

                Spacer()
            }
        }
        .onChange(of: viewModel.isLevelComplete) { _, complete in
            if complete {
                showLevelCompleteAlert = true
            }
        }
        .alert("恭喜过关!", isPresented: $showLevelCompleteAlert) {
            Button("下一关") {
                viewModel.nextLevel()
            }
            Button("重新开始", role: .cancel) {
                viewModel.startNewGame()
            }
        } message: {
            Text("你成功完成了第 \(viewModel.currentLevel + 1) 关!\n步数: \(viewModel.moves)")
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

            Text("推箱子")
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

    // MARK: - Score View

    private var scoreView: some View {
        HStack(spacing: 40) {
            VStack {
                Text("关卡")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.currentLevel + 1)/\(viewModel.levels.count)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            VStack {
                Text("步数")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.moves)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Game Grid

    private var gameGrid: some View {
        VStack(spacing: 0) {
            ForEach(0..<viewModel.grid.count, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<viewModel.grid[row].count, id: \.self) { col in
                        CellView(cell: viewModel.grid[row][col])
                    }
                }
            }
        }
        .padding(8)
        .background(Color.appCellBackground)
        .cornerRadius(12)
    }

    // MARK: - Controls

    private var controlsView: some View {
        VStack(spacing: 12) {
            // Direction buttons
            HStack(spacing: 40) {
                Button(action: { viewModel.movePlayer(direction: .left) }) {
                    Image(systemName: "arrowtriangle.left.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.appAccent)
                }

                VStack(spacing: 8) {
                    Button(action: { viewModel.movePlayer(direction: .up) }) {
                        Image(systemName: "arrowtriangle.up.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.appAccent)
                    }

                    Button(action: { viewModel.movePlayer(direction: .down) }) {
                        Image(systemName: "arrowtriangle.down.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.appAccent)
                    }
                }

                Button(action: { viewModel.movePlayer(direction: .right) }) {
                    Image(systemName: "arrowtriangle.right.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.appAccent)
                }
            }

            // Level controls
            HStack(spacing: 40) {
                Button(action: { viewModel.previousLevel() }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("上一关")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.appSecondaryText)
                }

                Button(action: { viewModel.nextLevel() }) {
                    HStack {
                        Text("下一关")
                        Image(systemName: "chevron.right")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.appSecondaryText)
                }
            }
            .padding(.top, 8)
        }
    }
}

// MARK: - Cell View

struct CellView: View {
    let cell: SokobanCell

    var body: some View {
        ZStack {
            // Background
            RoundedRectangle(cornerRadius: 2)
                .fill(cellColor)
                .frame(width: 36, height: 36)

            // Wall
            if cell.isWall {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(red: 0.4, green: 0.4, blue: 0.4))
                    .frame(width: 36, height: 36)
            }

            // Goal
            if cell.isGoal && !cell.isBox {
                Circle()
                    .stroke(Color.red, lineWidth: 2)
                    .frame(width: 20, height: 20)
            }

            // Box
            if cell.isBox {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(red: 0.8, green: 0.5, blue: 0.2))
                    .frame(width: 32, height: 32)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(Color(red: 0.6, green: 0.3, blue: 0.1), lineWidth: 2)
                    )

                if cell.isGoal {
                    // Box on goal
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.green.opacity(0.3))
                        .frame(width: 32, height: 32)
                }
            }

            // Player
            if cell.isPlayer {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 28, height: 28)
            }
        }
    }

    private var cellColor: Color {
        if cell.isWall {
            return Color(red: 0.4, green: 0.4, blue: 0.4)
        } else if cell.isGoal {
            return Color(red: 0.9, green: 0.9, blue: 0.9)
        } else {
            return Color(red: 0.95, green: 0.95, blue: 0.95)
        }
    }
}

#Preview {
    SokobanView()
}
