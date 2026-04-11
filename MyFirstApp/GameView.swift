//
//  GameView.swift
//  MyFirstApp
//
//  Main game view with gesture controls
//

import SwiftUI

struct GameView: View {
    @StateObject private var viewModel = GameViewModel()
    @State private var showSettings = false
    @Environment(\.dismiss) private var dismiss

    @State private var dragStart: CGPoint?
    @State private var dragEnd: CGPoint?

    init() {
    }

    var body: some View {
        ZStack {
            Color.appMainBackground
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
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .onAppear {
            viewModel.startNewGame()
        }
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
        .gesture(dragGesture)
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Button(action: {
                dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primaryText)
                    .frame(width: 44, height: 44)
            }

            Spacer()

            Text("2048")
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.primaryText)

            Spacer()

            ScoreBoardView(score: viewModel.score, bestScore: viewModel.bestScore)
        }
        .padding(.horizontal, GameConstants.horizontalPadding)
    }

    // MARK: - Game Grid

    private var gameGrid: some View {
        GameGridView(viewModel: viewModel)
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
                .foregroundColor(ThemeManager.shared.secondaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(ThemeManager.shared.secondaryButtonBackground)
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
                .background(ThemeManager.shared.buttonBackground)
                .cornerRadius(GameConstants.buttonCornerRadius)
            }

            // Settings button
            Button(action: {
                showSettings = true
            }) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 20))
                    .foregroundColor(ThemeManager.shared.secondaryText)
                    .frame(width: 44, height: 44)
                    .background(ThemeManager.shared.secondaryButtonBackground)
                    .cornerRadius(GameConstants.buttonCornerRadius)
            }
        }
    }

    // MARK: - Gesture

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: GameConstants.minSwipeDistance, coordinateSpace: .local)
            .onEnded { value in
                handleSwipe(translation: value.translation)
            }
    }

    private func handleSwipe(translation: CGSize) {
        let horizontal = translation.width
        let vertical = translation.height

        if abs(horizontal) > abs(vertical) {
            // Horizontal
            if horizontal > 0 {
                viewModel.move(direction: .right)
            } else {
                viewModel.move(direction: .left)
            }
        } else {
            // Vertical
            if vertical > 0 {
                viewModel.move(direction: .down)
            } else {
                viewModel.move(direction: .up)
            }
        }
    }
}

#Preview {
    GameView()
}
