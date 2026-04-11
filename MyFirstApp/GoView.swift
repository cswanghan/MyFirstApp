//
//  GoView.swift
//  MyFirstApp
//
//  Go (Weiqi) Game View
//

import SwiftUI

struct GoView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = GoViewModel()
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

                // Score display
                scoreDisplay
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
            Text("黑方: \(viewModel.blackTerritory) 子 + \(viewModel.blackCaptures) 提子 = \(viewModel.blackScore)\n白方: \(viewModel.whiteTerritory) 子 + \(viewModel.whiteCaptures) 提子 = \(viewModel.whiteScore)")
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

            Text("围棋")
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
        HStack(spacing: 20) {
            // Black player
            VStack(spacing: 4) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.black)
                        .frame(width: 20, height: 20)
                    Text("黑方")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.appPrimaryText)
                }
                Text("提子: \(viewModel.blackCaptures)")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("实地: \(viewModel.blackTerritory)")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
            }

            Spacer()

            // Pass button
            Button(action: { viewModel.pass() }) {
                Text("停一手")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.gray)
                    .cornerRadius(8)
            }

            Spacer()

            // White player
            VStack(spacing: 4) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 20, height: 20)
                        .overlay(Circle().stroke(Color.black, lineWidth: 1))
                    Text("白方")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.appPrimaryText)
                }
                Text("提子: \(viewModel.whiteCaptures)")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("实地: \(viewModel.whiteTerritory)")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.appCellBackground)
        .cornerRadius(12)
    }

    // MARK: - Game Board

    private var gameBoard: some View {
        GeometryReader { geometry in
            let boardWidth = min(geometry.size.width - boardPadding * 2, UIScreen.main.bounds.width - 32)
            let actualCellSize = boardWidth / CGFloat(viewModel.boardSize - 1)

            ZStack {
                // Board background
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(red: 0.85, green: 0.65, blue: 0.45))
                    .frame(width: boardWidth, height: boardWidth)
                    .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)

                // Grid lines
                gridLines(boardWidth: boardWidth, actualCellSize: actualCellSize)

                // Stones
                stonesLayer(boardWidth: boardWidth, actualCellSize: actualCellSize)

                // Territory markers (after game ends)
                if viewModel.gameOver {
                    territoryLayer(boardWidth: boardWidth, actualCellSize: actualCellSize)
                }
            }
            .frame(width: boardWidth, height: boardWidth)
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

            // Star points
            ForEach(goStarPoints.indices, id: \.self) { index in
                let point = goStarPoints[index]
                Circle()
                    .fill(Color.black.opacity(0.6))
                    .frame(width: 6, height: 6)
                    .position(
                        x: actualCellSize / 2 + CGFloat(point.col) * actualCellSize,
                        y: actualCellSize / 2 + CGFloat(point.row) * actualCellSize
                    )
            }
        }
    }

    private var goStarPoints: [(row: Int, col: Int)] {
        let boardSize = viewModel.boardSize
        if boardSize == 19 {
            return [(row: 3, col: 3), (row: 3, col: 9), (row: 3, col: 15), (row: 9, col: 3), (row: 9, col: 9), (row: 9, col: 15), (row: 15, col: 3), (row: 15, col: 9), (row: 15, col: 15)]
        } else if boardSize == 13 {
            return [(row: 3, col: 3), (row: 3, col: 9), (row: 6, col: 6), (row: 9, col: 3), (row: 9, col: 9)]
        } else {
            return [(row: 2, col: 2), (row: 2, col: boardSize - 3), (row: boardSize - 3, col: 2), (row: boardSize - 3, col: boardSize - 3)]
        }
    }

    private func stonesLayer(boardWidth: CGFloat, actualCellSize: CGFloat) -> some View {
        let stoneSize = actualCellSize * 0.85

        return ZStack {
            ForEach(0..<viewModel.boardSize, id: \.self) { row in
                ForEach(0..<viewModel.boardSize, id: \.self) { col in
                    if let player = viewModel.board[row][col] {
                        Circle()
                            .fill(player == .black ? Color.black : Color.white)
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

            // Last move marker
            if let lastMove = viewModel.lastMove {
                Circle()
                    .fill(Color.red.opacity(0.7))
                    .frame(width: stoneSize * 0.3, height: stoneSize * 0.3)
                    .position(
                        x: actualCellSize / 2 + CGFloat(lastMove.col) * actualCellSize,
                        y: actualCellSize / 2 + CGFloat(lastMove.row) * actualCellSize
                    )
            }
        }
    }

    private func territoryLayer(boardWidth: CGFloat, actualCellSize: CGFloat) -> some View {
        let territorySize = actualCellSize * 0.9

        return ZStack {
            ForEach(0..<viewModel.boardSize, id: \.self) { row in
                ForEach(0..<viewModel.boardSize, id: \.self) { col in
                    if let territory = viewModel.territory[row][col] {
                        Rectangle()
                            .fill(territory == .black ? Color.black.opacity(0.2) : Color.white.opacity(0.4))
                            .frame(width: territorySize, height: territorySize)
                            .position(
                                x: actualCellSize / 2 + CGFloat(col) * actualCellSize,
                                y: actualCellSize / 2 + CGFloat(row) * actualCellSize
                            )
                    }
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
            Text("提示: 围棋 - 占地为王，两次停一手结束")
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
    GoView()
}
