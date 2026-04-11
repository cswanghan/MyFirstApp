//
//  CheckersView.swift
//  MyFirstApp
//
//  Checkers Game View
//

import SwiftUI

struct CheckersView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = CheckersViewModel()
    @State private var showGameOverAlert = false

    private let boardSize: CGFloat = 320
    private let cellSize: CGFloat = 40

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

            Text("跳棋")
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

            Text("红方: \(viewModel.redPieces) | 黑方: \(viewModel.blackPieces)")
                .font(.system(size: 14))
                .foregroundColor(.appSecondaryText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.appCellBackground)
        .cornerRadius(10)
    }

    // MARK: - Game Board

    private var gameBoard: some View {
        ZStack {
            // Board background
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.85, green: 0.75, blue: 0.55))
                .frame(width: boardSize, height: boardSize)
                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)

            // Board grid
            boardGrid

            // Pieces
            piecesLayer

            // Selected piece indicator
            if let selectedPos = viewModel.selectedPosition {
                Rectangle()
                    .stroke(Color.green, lineWidth: 3)
                    .frame(width: cellSize, height: cellSize)
                    .position(
                        x: CGFloat(selectedPos.col) * cellSize + cellSize / 2,
                        y: CGFloat(selectedPos.row) * cellSize + cellSize / 2
                    )
            }

            // Valid moves indicators
            ForEach(viewModel.validMoves, id: \.self) { pos in
                Circle()
                    .fill(Color.green.opacity(0.5))
                    .frame(width: 16, height: 16)
                    .position(
                        x: CGFloat(pos.col) * cellSize + cellSize / 2,
                        y: CGFloat(pos.row) * cellSize + cellSize / 2
                    )
            }
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onEnded { value in
                    handleTap(location: value.location)
                }
        )
    }

    private var boardGrid: some View {
        let board = viewModel.boardSize

        return ZStack {
            // Dark cells
            ForEach(0..<board, id: \.self) { row in
                ForEach(0..<board, id: \.self) { col in
                    if (row + col) % 2 == 1 {
                        Rectangle()
                            .fill(Color(red: 0.55, green: 0.35, blue: 0.15))
                            .frame(width: cellSize, height: cellSize)
                            .position(
                                x: CGFloat(col) * cellSize + cellSize / 2,
                                y: CGFloat(row) * cellSize + cellSize / 2
                            )
                    }
                }
            }
        }
        .frame(width: boardSize, height: boardSize)
    }

    private var piecesLayer: some View {
        ZStack {
            ForEach(0..<viewModel.boardSize, id: \.self) { row in
                ForEach(0..<viewModel.boardSize, id: \.self) { col in
                    if let piece = viewModel.board[row][col] {
                        pieceView(piece: piece)
                            .position(
                                x: CGFloat(col) * cellSize + cellSize / 2,
                                y: CGFloat(row) * cellSize + cellSize / 2
                            )
                    }
                }
            }
        }
    }

    private func pieceView(piece: CheckersPiece) -> some View {
        ZStack {
            Circle()
                .fill(piece.player.color)
                .frame(width: cellSize - 8, height: cellSize - 8)
                .shadow(color: .black.opacity(0.3), radius: 2, x: 1, y: 1)

            Circle()
                .stroke(Color.white.opacity(0.5), lineWidth: 2)
                .frame(width: cellSize - 12, height: cellSize - 12)

            if piece.isKing {
                Image(systemName: "crown.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.yellow)
            }
        }
    }

    private func handleTap(location: CGPoint) {
        let col = Int(location.x / cellSize)
        let row = Int(location.y / cellSize)

        if row >= 0 && row < viewModel.boardSize && col >= 0 && col < viewModel.boardSize {
            viewModel.handleTap(row: row, col: col)
        }
    }

    // MARK: - Info Row

    private var infoRow: some View {
        HStack {
            Text("提示: 点击棋子移动，斜走吃子，抵达底线升级")
                .font(.system(size: 14))
                .foregroundColor(.appSecondaryText)

            Spacer()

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
    CheckersView()
}
