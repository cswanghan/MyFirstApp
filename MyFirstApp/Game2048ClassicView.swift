//
//  Game2048ClassicView.swift
//  MyFirstApp
//
//  2048 Classic Mode View
//

import SwiftUI

struct Game2048ClassicView: View {
    @StateObject private var viewModel = Game2048ClassicViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color(red: 0.56, green: 0.48, blue: 0.40)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView

                Spacer()

                // Game Grid
                gameGrid
                    .padding(.horizontal, GameConstants.horizontalPadding)

                Spacer()

                // Bottom controls
                bottomControls
                    .padding(.horizontal, GameConstants.horizontalPadding)
                    .padding(.bottom, 16)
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
                Text("游戏结束\n最终得分: \(viewModel.score)")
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

            Text("2048经典版")
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            ScoreBoardView(score: viewModel.score, bestScore: viewModel.bestScore)
        }
        .padding(.horizontal, GameConstants.horizontalPadding)
    }

    // MARK: - Game Grid

    private var gameGrid: some View {
        let cellSize: CGFloat = 70
        let spacing: CGFloat = 8

        return ZStack {
            RoundedRectangle(cornerRadius: GameConstants.containerCornerRadius)
                .fill(Color(red: 0.61, green: 0.55, blue: 0.48))
                .frame(width: cellSize * 4 + spacing * 5, height: cellSize * 4 + spacing * 5)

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

    private func tileView(tile: ClassicTile, size: CGFloat) -> some View {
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

    // MARK: - Bottom Controls

    private var bottomControls: some View {
        HStack(spacing: 12) {
            // Undo button
            Button(action: {
                viewModel.undo()
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.uturn.backward")
                    Text("撤销")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white.opacity(0.8))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(red: 0.65, green: 0.55, blue: 0.45))
                .cornerRadius(GameConstants.buttonCornerRadius)
            }
            .disabled(!viewModel.canUndo)
            .opacity(viewModel.canUndo ? 1 : 0.5)

            // New Game button
            Button(action: {
                viewModel.restart()
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.counterclockwise")
                    Text("新游戏")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(red: 0.85, green: 0.65, blue: 0.35))
                .cornerRadius(GameConstants.buttonCornerRadius)
            }

            // Direction buttons
            VStack(spacing: 8) {
                Button(action: {
                    viewModel.move(direction: .up)
                }) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 36)
                        .background(Color(red: 0.65, green: 0.55, blue: 0.45))
                        .cornerRadius(6)
                }

                HStack(spacing: 8) {
                    Button(action: {
                        viewModel.move(direction: .left)
                    }) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 36)
                            .background(Color(red: 0.65, green: 0.55, blue: 0.45))
                            .cornerRadius(6)
                    }

                    Button(action: {
                        viewModel.move(direction: .down)
                    }) {
                        Image(systemName: "arrow.down")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 36)
                            .background(Color(red: 0.65, green: 0.55, blue: 0.45))
                            .cornerRadius(6)
                    }

                    Button(action: {
                        viewModel.move(direction: .right)
                    }) {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 36)
                            .background(Color(red: 0.65, green: 0.55, blue: 0.45))
                            .cornerRadius(6)
                    }
                }
            }
        }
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
    Game2048ClassicView()
}
