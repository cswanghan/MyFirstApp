//
//  SudokuView.swift
//  MyFirstApp
//
//  Sudoku Game View
//

import SwiftUI

struct SudokuView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SudokuViewModel()
    @State private var showGameOverAlert = false
    @State private var showNewGameAlert = false

    private let cellSize: CGFloat = 38

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Game board
                gameBoard
                    .padding(.horizontal, 16)

                // Number pad
                numberPad
                    .padding(.horizontal, 16)

                // Info row
                infoRow
                    .padding(.horizontal, 16)

                Spacer()
            }
        }
        .onChange(of: viewModel.isGameWon) { _, won in
            if won {
                showGameOverAlert = true
            }
        }
        .alert("恭喜!", isPresented: $showGameOverAlert) {
            Button("新游戏") {
                viewModel.startNewGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("你成功完成了数独!")
        }
        .alert("新游戏", isPresented: $showNewGameAlert) {
            Button("开始") {
                viewModel.startNewGame()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("确定要开始新的游戏吗?")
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

            Text("数独")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appPrimaryText)

            Spacer()

            Button(action: { showNewGameAlert = true }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appPrimaryText)
            }
        }
    }

    // MARK: - Game Board

    private var gameBoard: some View {
        VStack(spacing: 2) {
            ForEach(0..<9, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<9, id: \.self) { col in
                        SudokuCellView(
                            number: viewModel.board[row][col],
                            isGiven: viewModel.isGivenCell(row: row, col: col),
                            isSelected: viewModel.isSelected(row: row, col: col),
                            isHighlighted: viewModel.isSameRowOrCol(row: row, col: col) ||
                                         viewModel.isSameBox(row: row, col: col) ||
                                         viewModel.isSameNumber(row: row, col: col),
                            isSameNumber: viewModel.isSameNumber(row: row, col: col)
                        )
                        .frame(width: cellSize, height: cellSize)
                        .onTapGesture {
                            viewModel.selectCell(row: row, col: col)
                        }
                    }
                }
            }
        }
        .padding(4)
        .background(Color.appCellBackground)
        .cornerRadius(8)
    }

    // MARK: - Number Pad

    private var numberPad: some View {
        HStack(spacing: 12) {
            ForEach(1...9, id: \.self) { number in
                Button(action: { viewModel.inputNumber(number) }) {
                    Text("\(number)")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 34, height: 44)
                        .background(Color.appAccent)
                        .cornerRadius(8)
                }
            }
        }
    }

    // MARK: - Info Row

    private var infoRow: some View {
        HStack(spacing: 20) {
            // Clear button
            Button(action: { viewModel.clearCell() }) {
                HStack {
                    Image(systemName: "delete.left")
                    Text("清除")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appPrimaryText)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.appSecondaryButtonBackground)
                .cornerRadius(8)
            }

            Spacer()

            // Mistakes
            HStack(spacing: 4) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.red)
                Text("错误: \(viewModel.mistakes)")
                    .font(.system(size: 14))
                    .foregroundColor(.appSecondaryText)
            }

            // Hints
            HStack(spacing: 4) {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                Text("提示: \(viewModel.hints)")
                    .font(.system(size: 14))
                    .foregroundColor(.appSecondaryText)
            }

            // Hint button
            Button(action: { viewModel.useHint() }) {
                Text("提示")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(viewModel.hints > 0 ? Color.appAccent : Color.gray)
                    .cornerRadius(8)
            }
            .disabled(viewModel.hints <= 0)
        }
    }
}

// MARK: - Sudoku Cell View

struct SudokuCellView: View {
    let number: Int
    let isGiven: Bool
    let isSelected: Bool
    let isHighlighted: Bool
    let isSameNumber: Bool

    var body: some View {
        ZStack {
            if isSelected {
                Color.appAccent
            } else if isSameNumber {
                Color.appAccent.opacity(0.3)
            } else if isHighlighted {
                Color.appSecondaryButtonBackground
            } else {
                Color.clear
            }

            if number != 0 {
                Text("\(number)")
                    .font(.system(size: 18, weight: isGiven ? .bold : .medium))
                    .foregroundColor(isGiven ? .appPrimaryText : (isSelected ? .white : .appAccent))
            }
        }
        .background(Color.appCellBackground)
    }
}

#Preview {
    SudokuView()
}
