//
//  NumberSlidingPuzzleView.swift
//  MyFirstApp
//
//  Number Sliding Puzzle Game View
//

import SwiftUI

struct NumberSlidingPuzzleView: View {
    @StateObject private var viewModel = NumberSlidingPuzzleViewModel()
    @Environment(\.dismiss) private var dismiss

    private let gridSize: CGFloat = 4
    private var cellSize: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        return (screenWidth - 80) / gridSize
    }

    var body: some View {
        ZStack {
            Color(red: 0.55, green: 0.50, blue: 0.45)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // Header
                headerView
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                // Stats
                statsView

                Spacer()

                // Game Grid
                gameGridView
                    .padding(.horizontal, 20)

                Spacer()

                // Controls
                controlsView
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
            }
        }
        .alert("恭喜完成!", isPresented: $viewModel.isSolved) {
            Button("再来一局") {
                viewModel.startNewGame()
            }
        } message: {
            Text("恭喜你完成了数字华容道！\n总步数: \(viewModel.moves)\n最佳记录: \(viewModel.bestScore)")
        }
    }

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }

            Spacer()

            Text("数字华容道")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button(action: { viewModel.startNewGame() }) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }

    private var statsView: some View {
        HStack(spacing: 40) {
            VStack(spacing: 4) {
                Text("\(viewModel.moves)")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                Text("步数")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
            }

            VStack(spacing: 4) {
                Text(viewModel.bestScore > 0 ? "\(viewModel.bestScore)" : "-")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                Text("最佳")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }

    private var gameGridView: some View {
        VStack(spacing: 4) {
            ForEach(0..<Int(gridSize), id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(0..<Int(gridSize), id: \.self) { col in
                        tileView(row: row, col: col)
                    }
                }
            }
        }
        .padding(12)
        .background(Color(red: 0.75, green: 0.70, blue: 0.65))
        .cornerRadius(12)
    }

    private func tileView(row: Int, col: Int) -> some View {
        let value = viewModel.grid[row][col]
        let isEmpty = value == 0

        return ZStack {
            if !isEmpty {
                RoundedRectangle(cornerRadius: 8)
                    .fill(viewModel.getTileColor(value))
                    .frame(width: cellSize - 8, height: cellSize - 8)

                Text("\(value)")
                    .font(.system(size: cellSize * 0.4, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .frame(width: cellSize - 8, height: cellSize - 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isEmpty ? Color.clear : Color(red: 0.65, green: 0.60, blue: 0.55))
        )
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.15)) {
                viewModel.tapCell(row: row, col: col)
            }
        }
    }

    private var controlsView: some View {
        HStack(spacing: 20) {
            Button(action: { viewModel.startNewGame() }) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("重新开始")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(red: 0.96, green: 0.65, blue: 0.45))
                .cornerRadius(12)
            }
        }
    }
}

#Preview {
    NumberSlidingPuzzleView()
}
