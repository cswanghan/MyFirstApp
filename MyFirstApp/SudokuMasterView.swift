//
//  SudokuMasterView.swift
//  MyFirstApp
//
//  Sudoku Master Game View
//

import SwiftUI

struct SudokuMasterView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SudokuMasterViewModel()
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

                        Spacer()

                        Text(viewModel.formattedTime)
                            .font(.system(size: 14, weight: .medium, design: .monospaced))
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
                    .background(Color.appCardBackground)
                    .cornerRadius(12)
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

                    // Number pad
                    numberPadView
                        .padding(.horizontal, 16)
                        .padding(.top, 20)

                    Spacer()

                    // Bottom controls
                    bottomControls
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                }
            }
        }
        .onChange(of: viewModel.isCompleted) { _, newValue in
            if newValue {
                showWinAlert = true
            }
        }
        .alert("恭喜完成!", isPresented: $showWinAlert) {
            Button("新游戏") {
                viewModel.newGame()
            }
        } message: {
            Text("恭喜你完成了数独大师!\n用时: \(viewModel.formattedTime)\n提示次数: \(viewModel.hintsUsed)")
        }
    }

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appPrimaryText)
            }

            Spacer()

            Text("数独大师版")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appPrimaryText)

            Spacer()

            Button(action: { viewModel.newGame() }) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appPrimaryText)
            }
        }
    }

    private func cellView(row: Int, col: Int) -> some View {
        let value = viewModel.grid[row][col]
        let isFixed = viewModel.isFixed(row: row, col: col)
        let isSelected = viewModel.isSelected(row: row, col: col)
        let isHighlight = viewModel.isSameRowOrCol(row: row, col: col) ||
                          viewModel.isSameBox(row: row, col: col)
        let isSameNumber = viewModel.isSameNumber(row: row, col: col)

        let backgroundColor: Color
        if isSelected {
            backgroundColor = Color(red: 0.36, green: 0.48, blue: 0.92).opacity(0.3)
        } else if isSameNumber {
            backgroundColor = Color(red: 0.36, green: 0.48, blue: 0.92).opacity(0.15)
        } else if isHighlight {
            backgroundColor = Color.gray.opacity(0.1)
        } else {
            backgroundColor = .clear
        }

        let textColor: Color
        if isFixed {
            textColor = .black
        } else if value == 0 {
            textColor = .appPrimaryText
        } else {
            textColor = Color(red: 0.36, green: 0.48, blue: 0.92)
        }

        return ZStack {
            Rectangle()
                .fill(backgroundColor)
                .frame(width: gridSize, height: gridSize)

            if value != 0 {
                Text("\(value)")
                    .font(.system(size: 20, weight: isFixed ? .bold : .medium))
                    .foregroundColor(textColor)
            }
        }
        .overlay(
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 1, height: (col + 1) % 3 == 0 && col < 8 ? gridSize : 0),
            alignment: .trailing
        )
        .overlay(
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: (col + 1) % 3 == 0 && col < 8 ? 2 : 0, height: gridSize),
            alignment: .trailing
        )
        .overlay(
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: gridSize, height: (row + 1) % 3 == 0 && row < 8 ? 1 : 0),
            alignment: .bottom
        )
        .onTapGesture {
            viewModel.selectCell(row: row, col: col)
        }
    }

    private var numberPadView: some View {
        HStack(spacing: 8) {
            ForEach(numbers, id: \.self) { num in
                Button(action: {
                    if let selected = selectedNumber, selected == num {
                        selectedNumber = nil
                        viewModel.selectNumber(0)
                    } else {
                        selectedNumber = num
                        viewModel.selectNumber(num)
                        viewModel.fillSelectedCell()
                    }
                }) {
                    Text("\(num)")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(selectedNumber == num ? .white : .appPrimaryText)
                        .frame(width: 36, height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selectedNumber == num ? Color(red: 0.36, green: 0.48, blue: 0.92) : Color.appCardBackground)
                        )
                }
            }
        }
    }

    private var bottomControls: some View {
        HStack(spacing: 16) {
            Button(action: {
                viewModel.useHint()
            }) {
                HStack {
                    Image(systemName: "lightbulb.fill")
                    Text("提示")
                }
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(red: 0.36, green: 0.48, blue: 0.92))
                .cornerRadius(10)
            }

            Button(action: {
                viewModel.newGame()
            }) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("新游戏")
                }
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(red: 0.56, green: 0.48, blue: 0.40))
                .cornerRadius(10)
            }
        }
    }
}

#Preview {
    SudokuMasterView()
}
