//
//  ConnectView.swift
//  MyFirstApp
//
//  Connect (Onet/Lianliankan) Game View
//

import SwiftUI

struct ConnectView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ConnectViewModel()
    @State private var showGameOverAlert = false

    private let cellPadding: CGFloat = 2

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Score and info
                infoView
                    .padding(.horizontal, 16)

                // Game board
                gameBoard

                // Action buttons
                actionButtons
                    .padding(.horizontal, 16)

                Spacer()
            }
        }
        .onChange(of: viewModel.gameOver) { _, gameOver in
            if gameOver {
                showGameOverAlert = true
            }
        }
        .alert("恭喜!", isPresented: $showGameOverAlert) {
            Button("再来一局") {
                viewModel.resetGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("你成功完成了连连看!\n得分: \(viewModel.score)")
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

            Text("连连看")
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

    // MARK: - Info View

    private var infoView: some View {
        HStack(spacing: 20) {
            // Score
            VStack(spacing: 4) {
                Text("得分")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.score)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.appAccent)
            }

            Spacer()

            // Pairs left
            VStack(spacing: 4) {
                Text("剩余")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.pairsLeft)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.appCellBackground)
        .cornerRadius(12)
    }

    // MARK: - Game Board

    private var gameBoard: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: cellPadding), count: viewModel.cols)

        return LazyVGrid(columns: columns, spacing: cellPadding) {
            ForEach(0..<viewModel.rows, id: \.self) { row in
                ForEach(0..<viewModel.cols, id: \.self) { col in
                    ConnectCellView(
                        tile: viewModel.board[row][col],
                        isSelected: viewModel.isSelected(row: row, col: col),
                        isMatched: viewModel.isMatched(row: row, col: col),
                        isInPath: viewModel.isInPath(row: row, col: col)
                    )
                    .aspectRatio(1, contentMode: .fit)
                    .onTapGesture {
                        viewModel.selectTile(row: row, col: col)
                    }
                }
            }
        }
        .padding(8)
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: 16) {
            // Shuffle button
            Button(action: { viewModel.shuffleRemainingTiles() }) {
                HStack {
                    Image(systemName: "shuffle")
                    Text("洗牌")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.orange)
                .cornerRadius(8)
            }

            // Hint button
            Button(action: { /* Could implement hint */ }) {
                HStack {
                    Image(systemName: "lightbulb")
                    Text("提示")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.gray)
                .cornerRadius(8)
            }

            Spacer()
        }
    }
}

// MARK: - Connect Cell View

struct ConnectCellView: View {
    let tile: ConnectTile?
    let isSelected: Bool
    let isMatched: Bool
    let isInPath: Bool

    var body: some View {
        ZStack {
            if let tile = tile, !isMatched {
                RoundedRectangle(cornerRadius: 6)
                    .fill(tile.color.opacity(0.2))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(isSelected ? Color.appAccent : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
                    )

                Text(tile.icon)
                    .font(.system(size: 24))
            } else if isMatched {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.clear)
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.clear)
            }

            // Path highlight
            if isInPath {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.green.opacity(0.5))
            }
        }
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

#Preview {
    ConnectView()
}
