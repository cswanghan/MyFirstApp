//
//  ChineseChessView.swift
//  MyFirstApp
//
//  Chinese Chess (Xiangqi) Game View
//

import SwiftUI

struct ChineseChessView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ChineseChessViewModel()
    @State private var showGameOverAlert = false

    private let cellSize: CGFloat = 36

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

            Text("中国象棋")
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

            // Check indicator
            if viewModel.isInCheck(for: viewModel.currentPlayer) {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                    Text("将军!")
                        .foregroundColor(.red)
                        .font(.system(size: 14, weight: .bold))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.appCellBackground)
        .cornerRadius(10)
    }

    // MARK: - Game Board

    private var gameBoard: some View {
        let boardWidth = CGFloat(9) * cellSize
        let boardHeight = CGFloat(10) * cellSize

        return ZStack {
            // Board background
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.85, green: 0.65, blue: 0.45))
                .frame(width: boardWidth + 20, height: boardHeight + 20)
                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)

            VStack(spacing: 0) {
                ForEach(0..<10, id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(0..<9, id: \.self) { col in
                            cellView(row: row, col: col)
                        }
                    }
                }
            }
            .padding(10)
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onEnded { value in
                    handleTap(location: value.location)
                }
        )
    }

    private func cellView(row: Int, col: Int) -> some View {
        let piece = viewModel.board[row][col]
        let isSelected = viewModel.selectedPiece?.row == row && viewModel.selectedPiece?.col == col
        let isValidMove = viewModel.validMoves.contains { $0.row == row && $0.col == col }

        return ZStack {
            // Cell background
            Rectangle()
                .fill(getCellColor(row: row, col: col, isSelected: isSelected, isValidMove: isValidMove))
                .frame(width: cellSize, height: cellSize)

            // Grid lines
            Rectangle()
                .stroke(Color.black.opacity(0.5), lineWidth: 0.5)
                .frame(width: cellSize, height: cellSize)

            // Valid move indicator
            if isValidMove {
                Circle()
                    .fill(Color.blue.opacity(0.5))
                    .frame(width: 16, height: 16)
            }

            // Piece
            if let piece = piece {
                pieceView(piece: piece, isSelected: isSelected)
            }
        }
        .onTapGesture {
            viewModel.selectPiece(row: row, col: col)
        }
    }

    private func getCellColor(row: Int, col: Int, isSelected: Bool, isValidMove: Bool) -> Color {
        if isSelected {
            return Color.yellow.opacity(0.5)
        }
        if isValidMove {
            return Color.blue.opacity(0.2)
        }

        // Palace highlights
        if row == 0 || row == 1 {
            if (col >= 3 && col <= 5) {
                return Color(red: 0.9, green: 0.8, blue: 0.7).opacity(0.5)
            }
        }
        if row == 8 || row == 9 {
            if (col >= 3 && col <= 5) {
                return Color(red: 0.9, green: 0.8, blue: 0.7).opacity(0.5)
            }
        }

        return Color.clear
    }

    private func pieceView(piece: ChessPiece, isSelected: Bool) -> some View {
        let isRed = piece.isRed
        let textColor: Color = isRed ? .red : .black
        let backgroundColor: Color = isSelected ? Color.yellow.opacity(0.8) : Color(red: 0.95, green: 0.9, blue: 0.75)

        return ZStack {
            Circle()
                .fill(backgroundColor)
                .frame(width: cellSize - 4, height: cellSize - 4)
                .shadow(color: .black.opacity(0.3), radius: 1, x: 1, y: 1)

            Text(piece.rawValue)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(textColor)
        }
    }

    private func handleTap(location: CGPoint) {
        // Convert tap location to board coordinates
        let boardOriginX = 10 + cellSize / 2
        let boardOriginY = 10 + cellSize / 2

        let col = Int((location.x - boardOriginX) / cellSize)
        let row = Int((location.y - boardOriginY) / cellSize)

        if row >= 0 && row < 10 && col >= 0 && col < 9 {
            viewModel.selectPiece(row: row, col: col)
        }
    }

    // MARK: - Info Row

    private var infoRow: some View {
        HStack {
            Text("提示: 吃掉对方将(帅)获胜")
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
    ChineseChessView()
}
