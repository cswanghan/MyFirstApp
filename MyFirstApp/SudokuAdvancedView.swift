//
//  SudokuAdvancedView.swift
//  MyFirstApp
//
//  Sudoku Advanced Game View
//

import SwiftUI

struct SudokuAdvancedView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SudokuAdvancedViewModel()
    @State private var showWinAlert = false
    @State private var selectedNumber: Int?

    private let gridSize: CGFloat = 35
    private let numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.appMainBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Info
                    HStack {
                        Text("难度: \(viewModel.difficultyText)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.appSecondaryText)

                        Spacer()

                        Text("错误: \(viewModel.errors)/3")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(viewModel.errors >= 3 ? .red : .appSecondaryText)

                        Spacer()

                        Text("提示: \(viewModel.hintsUsed)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.appSecondaryText)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Sudoku grid
                    VStack(spacing: 2) {
                        ForEach(0..<9, id: \.self) { row in
                            HStack(spacing: 2) {
                                ForEach(0..<9, id: \.self) { col in
                                    cellView(row: row, col: col)
                                }
                            }
                        }
                    }
                    .padding(8)
                    .background(Color.appCellBackground)
                    .cornerRadius(8)
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

                    // Number pad
                    numberPad
                        .padding(.top, 20)

                    // Action buttons
                    actionButtons
                        .padding(.top, 16)

                    Spacer()
                }
            }
            .onAppear {
                viewModel.newGame()
            }
            .onChange(of: viewModel.isCompleted) { _, completed in
                if completed {
                    showWinAlert = true
                }
            }
            .alert("恭喜!", isPresented: $showWinAlert) {
                Button("新游戏") {
                    viewModel.newGame()
                }
                Button("返回", role: .cancel) {
                    dismiss()
                }
            } message: {
                Text("恭喜完成数独高级版!\n用时: \(viewModel.formattedTime)")
            }
        }
    }

    private func cellView(row: Int, col: Int) -> some View {
        let cell = viewModel.grid[row][col]
        let isSelected = viewModel.selectedRow == row && viewModel.selectedCol == col
        let isFixed = viewModel.fixedCells[row * 9 + col]

        return ZStack {
            Rectangle()
                .fill(cellBackground(row: row, col: col, isSelected: isSelected, cell: cell))

            Rectangle()
                .stroke(Color.appMainBackground, lineWidth: isSelected ? 2 : 1)

            if cell != 0 {
                Text("\(cell)")
                    .font(.system(size: 18, weight: isFixed ? .bold : .regular))
                    .foregroundColor(isFixed ? .black : (cell == viewModel.selectedNumber ? .blue : .appPrimaryText))
            }
        }
        .frame(width: gridSize, height: gridSize)
        .onTapGesture {
            viewModel.selectCell(row: row, col: col)
        }
    }

    private func cellBackground(row: Int, col: Int, isSelected: Bool, cell: Int) -> Color {
        let isFixed = viewModel.fixedCells[row * 9 + col]

        if isSelected {
            return .blue.opacity(0.3)
        }

        if isFixed {
            return Color(red: 0.85, green: 0.85, blue: 0.85)
        }

        if cell != 0 && cell == viewModel.selectedNumber {
            return .blue.opacity(0.1)
        }

        // Highlight 3x3 box
        let boxRow = row / 3
        let boxCol = col / 3
        if (boxRow + boxCol) % 2 == 0 {
            return Color(red: 0.95, green: 0.95, blue: 0.9)
        }

        return .white
    }

    private var numberPad: some View {
        HStack(spacing: 8) {
            ForEach(numbers, id: \.self) { number in
                Button(action: {
                    viewModel.fillNumber(number)
                }) {
                    Text("\(number)")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 36, height: 44)
                        .background(Color.blue)
                        .cornerRadius(8)
                }
            }

            Button(action: {
                viewModel.eraseNumber()
            }) {
                Image(systemName: "delete.left")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 44)
                    .background(Color.red)
                    .cornerRadius(8)
            }
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 20) {
            Button(action: {
                viewModel.useHint()
            }) {
                HStack {
                    Image(systemName: "lightbulb.fill")
                    Text("提示")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.orange)
                .cornerRadius(8)
            }

            Button(action: {
                viewModel.newGame()
            }) {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("新游戏")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.green)
                .cornerRadius(8)
            }

            Button(action: {
                viewModel.checkErrors()
            }) {
                HStack {
                    Image(systemName: "checkmark.circle")
                    Text("检查")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.purple)
                .cornerRadius(8)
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

            Text("数独高级版")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appPrimaryText)

            Spacer()

            Text(viewModel.formattedTime)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.appSecondaryText)
        }
    }
}

#Preview {
    SudokuAdvancedView()
}
