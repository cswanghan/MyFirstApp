//
//  Game2048ChallengeView.swift
//  MyFirstApp
//
//  2048 Challenge Mode View
//

import SwiftUI

struct Game2048ChallengeView: View {
    @StateObject private var viewModel = Game2048ChallengeViewModel()
    @Environment(\.dismiss) private var dismiss

    @State private var dragStart: CGPoint?
    @State private var dragEnd: CGPoint?

    var body: some View {
        ZStack {
            Color(red: 0.56, green: 0.48, blue: 0.40)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView

                // Timer and Score
                timerScoreView

                Spacer()

                // Game Grid
                gameGrid
                    .padding(.horizontal, GameConstants.horizontalPadding)

                Spacer()

                // Controls
                controlsView
            }
            .padding(.top, 16)
        }
        .gesture(dragGesture)
        .alert("游戏结束", isPresented: $viewModel.showGameOver) {
            Button("再来一局") {
                viewModel.restart()
            }
        } message: {
            if viewModel.gameStatus == .won {
                Text("恭喜达成2048！\n最终得分: \(viewModel.score)")
            } else {
                Text("时间到！\n最终得分: \(viewModel.score)")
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
                    .frame(width: 44, height: 44)
            }

            Spacer()

            Text("2048挑战版")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button(action: {
                viewModel.isPaused.toggle()
            }) {
                Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
            }
        }
        .padding(.horizontal, GameConstants.horizontalPadding)
    }

    // MARK: - Timer and Score

    private var timerScoreView: some View {
        HStack(spacing: 20) {
            // Timer
            VStack(spacing: 4) {
                Text("时间")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))

                Text("\(viewModel.timeRemaining)")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(viewModel.timeRemaining <= 10 ? .red : .white)
            }
            .frame(width: 80)

            Spacer()

            // Score
            VStack(spacing: 4) {
                Text("分数")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))

                Text("\(viewModel.score)")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(width: 100)

            // Best Score
            VStack(spacing: 4) {
                Text("最高")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))

                Text("\(viewModel.bestScore)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white.opacity(0.8))
            }
            .frame(width: 80)
        }
        .padding(.horizontal, GameConstants.horizontalPadding)
    }

    // MARK: - Game Grid

    private var gameGrid: some View {
        let cellSize: CGFloat = 70
        let spacing: CGFloat = 8

        return ZStack {
            // Background
            RoundedRectangle(cornerRadius: GameConstants.containerCornerRadius)
                .fill(Color(red: 0.61, green: 0.55, blue: 0.48))
                .frame(width: cellSize * 4 + spacing * 5, height: cellSize * 4 + spacing * 5)

            // Grid
            VStack(spacing: spacing) {
                ForEach(viewModel.grid.indices, id: \.self) { row in
                    HStack(spacing: spacing) {
                        ForEach(viewModel.grid[row].indices, id: \.self) { col in
                            tileView(tile: viewModel.grid[row][col], size: cellSize)
                        }
                    }
                }
            }
        }
    }

    private func tileView(tile: Game2048Tile, size: CGFloat) -> some View {
        return ZStack {
            RoundedRectangle(cornerRadius: GameConstants.cornerRadius)
                .fill(tile.color)
                .frame(width: size, height: size)

            if tile.value > 0 {
                Text("\(tile.value)")
                    .font(.system(size: tile.fontSize, weight: .bold))
                    .foregroundColor(tile.textColor)
            }
        }
    }

    // MARK: - Controls

    private var controlsView: some View {
        HStack(spacing: 12) {
            Button(action: {
                viewModel.move(direction: .left)
            }) {
                Image(systemName: "arrow.left")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 50)
                    .background(Color(red: 0.65, green: 0.55, blue: 0.45))
                    .cornerRadius(8)
            }

            VStack(spacing: 8) {
                Button(action: {
                    viewModel.move(direction: .up)
                }) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color(red: 0.65, green: 0.55, blue: 0.45))
                        .cornerRadius(8)
                }

                Button(action: {
                    viewModel.move(direction: .down)
                }) {
                    Image(systemName: "arrow.down")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 50)
                        .background(Color(red: 0.65, green: 0.55, blue: 0.45))
                        .cornerRadius(8)
                }
            }

            Button(action: {
                viewModel.move(direction: .right)
            }) {
                Image(systemName: "arrow.right")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 50)
                    .background(Color(red: 0.65, green: 0.55, blue: 0.45))
                    .cornerRadius(8)
            }

            Button(action: {
                viewModel.restart()
            }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 50, height: 50)
                    .background(Color(red: 0.8, green: 0.4, blue: 0.3))
                    .cornerRadius(8)
            }
        }
        .padding(.horizontal, GameConstants.horizontalPadding)
        .padding(.bottom, 16)
    }

    // MARK: - Gesture

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: GameConstants.minSwipeDistance, coordinateSpace: .local)
            .onEnded { value in
                let horizontal = value.translation.width
                let vertical = value.translation.height

                if abs(horizontal) > abs(vertical) {
                    if horizontal > 0 {
                        viewModel.move(direction: .right)
                    } else {
                        viewModel.move(direction: .left)
                    }
                } else {
                    if vertical > 0 {
                        viewModel.move(direction: .down)
                    } else {
                        viewModel.move(direction: .up)
                    }
                }
            }
    }
}

#Preview {
    Game2048ChallengeView()
}
