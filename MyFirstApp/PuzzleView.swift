//
//  PuzzleView.swift
//  MyFirstApp
//
//  Puzzle Game View
//

import SwiftUI

struct PuzzleView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = PuzzleViewModel()
    @State private var showGameOverAlert = false

    private let gridSize = 3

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

                // Info
                infoView
                    .padding(.horizontal, 16)

                // Controls
                controlsView
                    .padding(.horizontal, 16)

                Spacer()
            }
        }
        .onChange(of: viewModel.isSolved) { _, solved in
            if solved {
                showGameOverAlert = true
            }
        }
        .alert("恭喜!", isPresented: $showGameOverAlert) {
            Button("再来一局") {
                viewModel.startNewGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("你成功完成了拼图!\n步数: \(viewModel.moveCount)\n时间: \(viewModel.formattedTime)")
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

            Text("拼图")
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

    // MARK: - Game Grid

    private var gameGrid: some View {
        VStack(spacing: 4) {
            ForEach(0..<gridSize, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(0..<gridSize, id: \.self) { col in
                        let position = row * gridSize + col
                        PuzzleTileView(
                            tile: viewModel.getTile(at: position),
                            size: 100
                        )
                        .onTapGesture {
                            viewModel.moveTile(at: position)
                        }
                    }
                }
            }
        }
        .padding(8)
        .background(Color.appCellBackground)
        .cornerRadius(12)
    }

    // MARK: - Info View

    private var infoView: some View {
        HStack(spacing: 40) {
            VStack {
                Text("步数")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.moveCount)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            VStack {
                Text("时间")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text(viewModel.formattedTime)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }
        }
        .padding(.vertical, 16)
    }

    // MARK: - Controls

    private var controlsView: some View {
        VStack(spacing: 12) {
            Text("点击方块移动到空白位置")
                .font(.system(size: 14))
                .foregroundColor(.appSecondaryText)

            Button(action: { viewModel.startNewGame() }) {
                Text("重新开始")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.appButtonBackground)
                    .cornerRadius(10)
            }
        }
    }
}

// MARK: - Puzzle Tile View

struct PuzzleTileView: View {
    let tile: PuzzleTile?
    let size: CGFloat

    var body: some View {
        ZStack {
            if let tile = tile, tile.value != 0 {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(red: 1.0, green: 0.18, blue: 0.33))
                    .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 2)

                Text("\(tile.value)")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.appCellBackground)
            }
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    PuzzleView()
}
