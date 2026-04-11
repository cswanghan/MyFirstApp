//
//  SnakeBattleView.swift
//  MyFirstApp
//
//  Snake Battle Game View
//

import SwiftUI

struct SnakeBattleView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SnakeBattleViewModel()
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

                // Controls
                controlsView
                    .padding(.top, 16)
                    .padding(.horizontal, 16)

                Spacer()
            }
        }
        .onAppear {
            viewModel.resetGame()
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
            Text("最终得分: \(viewModel.score)")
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

            Text("贪吃蛇大作战")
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
                    .foregroundColor(.green)
            }

            Spacer()

            if !viewModel.isPlaying {
                Button(action: { viewModel.startGame() }) {
                    Text("开始游戏")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.green)
                        .cornerRadius(8)
                }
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
            let height = min(width, geometry.size.height)
            let cellSize = height / CGFloat(viewModel.gridSize)

            ZStack {
                // Background
                Color(red: 0.1, green: 0.2, blue: 0.1)
                    .cornerRadius(8)

                // Grid
                gridView(cellSize: cellSize)

                // Food
                ForEach(viewModel.food) { f in
                    Circle()
                        .fill(f.value == 5 ? Color.red : (f.value == 3 ? Color.orange : Color.yellow))
                        .frame(width: cellSize * 0.8, height: cellSize * 0.8)
                        .position(
                            x: CGFloat(f.x) * cellSize + cellSize / 2,
                            y: CGFloat(f.y) * cellSize + cellSize / 2
                        )
                }

                // Enemy snakes
                ForEach(viewModel.enemySnakes) { enemy in
                    ForEach(enemy.segments) { segment in
                        Circle()
                            .fill(enemy.color)
                            .frame(width: cellSize * 0.9, height: cellSize * 0.9)
                            .position(
                                x: CGFloat(segment.x) * cellSize + cellSize / 2,
                                y: CGFloat(segment.y) * cellSize + cellSize / 2
                            )
                    }
                }

                // Player snake
                ForEach(viewModel.playerSnake) { segment in
                    Circle()
                        .fill(Color.green)
                        .frame(width: cellSize * 0.9, height: cellSize * 0.9)
                        .position(
                            x: CGFloat(segment.x) * cellSize + cellSize / 2,
                            y: CGFloat(segment.y) * cellSize + cellSize / 2
                        )
                }

                // Start overlay
                if !viewModel.isPlaying {
                    VStack(spacing: 16) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)
                        Text("点击开始游戏")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .padding(40)
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(16)
                }
            }
            .frame(width: width, height: height)
            .onAppear {
                viewModel.setGameSize(width: width, height: height)
            }
            .onTapGesture {
                if !viewModel.isPlaying {
                    viewModel.startGame()
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .padding(.horizontal, 16)
    }

    private func gridView(cellSize: CGFloat) -> some View {
        Canvas { context, size in
            for i in 0...viewModel.gridSize {
                let pos = CGFloat(i) * cellSize

                // Vertical lines
                var path = Path()
                path.move(to: CGPoint(x: pos, y: 0))
                path.addLine(to: CGPoint(x: pos, y: size.height))
                context.stroke(path, with: .color(Color.gray.opacity(0.2)), lineWidth: 0.5)

                // Horizontal lines
                path = Path()
                path.move(to: CGPoint(x: 0, y: pos))
                path.addLine(to: CGPoint(x: size.width, y: pos))
                context.stroke(path, with: .color(Color.gray.opacity(0.2)), lineWidth: 0.5)
            }
        }
    }

    // MARK: - Controls

    private var controlsView: some View {
        VStack(spacing: 8) {
            // Up
            Button(action: { viewModel.changeDirection(.up) }) {
                Image(systemName: "chevron.up")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 50)
                    .background(Color.appCellBackground)
                    .cornerRadius(8)
            }

            // Middle row
            HStack(spacing: 30) {
                // Left
                Button(action: { viewModel.changeDirection(.left) }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color.appCellBackground)
                        .cornerRadius(8)
                }

                // Down
                Button(action: { viewModel.changeDirection(.down) }) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color.appCellBackground)
                        .cornerRadius(8)
                }

                // Right
                Button(action: { viewModel.changeDirection(.right) }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color.appCellBackground)
                        .cornerRadius(8)
                }
            }
        }
    }
}

#Preview {
    SnakeBattleView()
}
