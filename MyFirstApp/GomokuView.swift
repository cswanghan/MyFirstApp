//
//  GomokuView.swift
//  MyFirstApp
//
//  Gomoku Game View
//

import SwiftUI

struct GomokuView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = GomokuViewModel()
    @State private var showGameOverAlert = false

    private let cellSize: CGFloat = 22
    private let boardPadding: CGFloat = 16

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Current player indicator
                currentPlayerIndicator
                    .padding(.horizontal, 16)

                // Game board
                gameBoard

                // Info row
                infoRow
                    .padding(.horizontal, 16)

                Spacer()
            }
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
            if let winner = viewModel.winner {
                Text("\(winner.rawValue) 获胜!")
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

            Text("五子棋")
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

    // MARK: - Current Player Indicator

    private var currentPlayerIndicator: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(viewModel.currentPlayer.color)
                .frame(width: 20, height: 20)
                .overlay(
                    Circle()
                        .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                )

            Text("当前: \(viewModel.currentPlayer.rawValue)")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.appPrimaryText)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.appCellBackground)
        .cornerRadius(10)
    }

    // MARK: - Game Board

    private var gameBoard: some View {
        GeometryReader { geometry in
            let boardWidth = min(geometry.size.width - boardPadding * 2, UIScreen.main.bounds.width - 32)
            let boardHeight = boardWidth
            let actualCellSize = boardWidth / CGFloat(viewModel.boardSize - 1)

            ZStack {
                // Board background
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(red: 0.85, green: 0.65, blue: 0.45))
                    .frame(width: boardWidth, height: boardHeight)
                    .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)

                // Grid lines
                gridLines(boardWidth: boardWidth, actualCellSize: actualCellSize)

                // Stones
                stonesLayer(boardWidth: boardWidth, actualCellSize: actualCellSize)
            }
            .frame(width: boardWidth, height: boardHeight)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onEnded { value in
                        handleTap(location: value.location, boardWidth: boardWidth, actualCellSize: actualCellSize)
                    }
            )
        }
        .padding(.horizontal, boardPadding)
    }

    private func gridLines(boardWidth: CGFloat, actualCellSize: CGFloat) -> some View {
        let boardWidthInner = boardWidth - actualCellSize

        return ZStack {
            // Vertical lines
            ForEach(0..<viewModel.boardSize, id: \.self) { i in
                Rectangle()
                    .fill(Color.black.opacity(0.6))
                    .frame(width: 1, height: boardWidthInner)
                    .position(x: actualCellSize / 2 + CGFloat(i) * actualCellSize, y: boardWidth / 2)
            }

            // Horizontal lines
            ForEach(0..<viewModel.boardSize, id: \.self) { i in
                Rectangle()
                    .fill(Color.black.opacity(0.6))
                    .frame(width: boardWidthInner, height: 1)
                    .position(x: boardWidth / 2, y: actualCellSize / 2 + CGFloat(i) * actualCellSize)
            }

            // Star points (tengen and hoshi)
            ForEach(0..<gosuPoints.count, id: \.self) { index in
                let point = gosuPoints[index]
                Circle()
                    .fill(Color.black.opacity(0.6))
                    .frame(width: 6, height: 6)
                    .position(
                        x: actualCellSize / 2 + CGFloat(point.1) * actualCellSize,
                        y: actualCellSize / 2 + CGFloat(point.0) * actualCellSize
                    )
            }
        }
    }

    private var gosuPoints: [(Int, Int)] {
        let center = viewModel.boardSize / 2
        let offset = 3
        var points: [(Int, Int)] = []

        for i in 0..<3 {
            for j in 0..<3 {
                let x = center - offset + i * offset
                let y = center - offset + j * offset
                if x >= 0 && x < viewModel.boardSize && y >= 0 && y < viewModel.boardSize {
                    points.append((x, y))
                }
            }
        }

        return points
    }

    private func stonesLayer(boardWidth: CGFloat, actualCellSize: CGFloat) -> some View {
        let stoneSize = actualCellSize * 0.85

        return ZStack {
            ForEach(0..<viewModel.boardSize, id: \.self) { row in
                ForEach(0..<viewModel.boardSize, id: \.self) { col in
                    if let player = viewModel.board[row][col] {
                        Circle()
                            .fill(player.color)
                            .frame(width: stoneSize, height: stoneSize)
                            .shadow(color: .black.opacity(0.3), radius: 1, x: 1, y: 1)
                            .overlay(
                                Circle()
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                            .position(
                                x: actualCellSize / 2 + CGFloat(col) * actualCellSize,
                                y: actualCellSize / 2 + CGFloat(row) * actualCellSize
                            )
                            .animation(.easeInOut(duration: 0.2), value: viewModel.board[row][col])
                    }
                }
            }

            // Winning line highlight
            if !viewModel.winningLine.isEmpty {
                ForEach(0..<viewModel.winningLine.count, id: \.self) { index in
                    let point = viewModel.winningLine[index]
                    Circle()
                        .fill(Color.red.opacity(0.5))
                        .frame(width: stoneSize, height: stoneSize)
                        .position(
                            x: actualCellSize / 2 + CGFloat(point.1) * actualCellSize,
                            y: actualCellSize / 2 + CGFloat(point.0) * actualCellSize
                        )
                }
            }
        }
    }

    private func handleTap(location: CGPoint, boardWidth: CGFloat, actualCellSize: CGFloat) {
        let col = Int(round((location.x - actualCellSize / 2) / actualCellSize))
        let row = Int(round((location.y - actualCellSize / 2) / actualCellSize))

        if row >= 0 && row < viewModel.boardSize && col >= 0 && col < viewModel.boardSize {
            viewModel.makeMove(row: row, col: col)
        }
    }

    // MARK: - Info Row

    private var infoRow: some View {
        HStack {
            Text("提示: 五子连珠获胜")
                .font(.system(size: 14))
                .foregroundColor(.appSecondaryText)

            Spacer()

            // Reset button
            Button(action: { viewModel.resetGame() }) {
                Text("重新开始")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.appAccent)
                    .cornerRadius(8)
            }
        }
    }
}

#Preview {
    GomokuView()
}
