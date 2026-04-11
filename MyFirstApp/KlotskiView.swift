//
//  KlotskiView.swift
//  MyFirstApp
//
//  Klotski (Huarong Dao) Game View
//

import SwiftUI

struct KlotskiView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = KlotskiViewModel()
    @State private var showLevelCompleteAlert = false
    @State private var selectedBlock: Int?

    private let cellSize: CGFloat = 70

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Score info
                scoreView
                    .padding(.horizontal, 16)

                // Game board
                gameBoard
                    .padding(.horizontal, 16)

                // Instructions
                instructionsView
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)

                Spacer()
            }
        }
        .onChange(of: viewModel.isLevelComplete) { _, complete in
            if complete {
                showLevelCompleteAlert = true
            }
        }
        .alert("恭喜过关!", isPresented: $showLevelCompleteAlert) {
            Button("下一关") {
                viewModel.nextLevel()
            }
            Button("重新开始", role: .cancel) {
                viewModel.startNewGame()
            }
        } message: {
            Text("你成功完成了第 \(viewModel.currentLevel + 1) 关!\n步数: \(viewModel.moves)")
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

            Text("华容道")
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

    // MARK: - Score View

    private var scoreView: some View {
        HStack(spacing: 40) {
            VStack {
                Text("关卡")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.currentLevel + 1)/\(viewModel.levels.count)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            VStack {
                Text("步数")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.moves)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Game Board

    private var gameBoard: some View {
        VStack(spacing: 2) {
            ForEach(0..<5, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<4, id: \.self) { col in
                        KlotskiCellView(row: row, col: col, viewModel: viewModel, selectedBlock: $selectedBlock)
                    }
                }
            }
        }
        .padding(8)
        .background(Color(red: 0.8, green: 0.6, blue: 0.4))
        .cornerRadius(8)
    }

    // MARK: - Instructions

    private var instructionsView: some View {
        VStack(spacing: 8) {
            Text("目标: 将曹操移到最下方出口")
                .font(.system(size: 14))
                .foregroundColor(.appSecondaryText)

            Text("操作: 点击或拖动方块移动")
                .font(.system(size: 12))
                .foregroundColor(.appSecondaryText)

            // Direction buttons
            HStack(spacing: 40) {
                Button(action: { moveSelectedBlock(direction: .left) }) {
                    Image(systemName: "arrowtriangle.left.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.appAccent)
                }

                VStack(spacing: 8) {
                    Button(action: { moveSelectedBlock(direction: .up) }) {
                        Image(systemName: "arrowtriangle.up.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.appAccent)
                    }

                    Button(action: { moveSelectedBlock(direction: .down) }) {
                        Image(systemName: "arrowtriangle.down.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.appAccent)
                    }
                }

                Button(action: { moveSelectedBlock(direction: .right) }) {
                    Image(systemName: "arrowtriangle.right.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.appAccent)
                }
            }
            .padding(.top, 8)

            // Level controls
            HStack(spacing: 40) {
                Button(action: { viewModel.previousLevel() }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("上一关")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.appSecondaryText)
                }

                Button(action: { viewModel.nextLevel() }) {
                    HStack {
                        Text("下一关")
                        Image(systemName: "chevron.right")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.appSecondaryText)
                }
            }
            .padding(.top, 8)
        }
    }

    private func moveSelectedBlock(direction: KlotskiDirection) {
        if let blockId = selectedBlock {
            viewModel.moveBlock(blockId, direction: direction)
        }
    }
}

// MARK: - Cell View

struct KlotskiCellView: View {
    let row: Int
    let col: Int
    @ObservedObject var viewModel: KlotskiViewModel
    @Binding var selectedBlock: Int?

    var body: some View {
        ZStack {
            // Empty cell background
            Rectangle()
                .fill(Color(red: 0.9, green: 0.85, blue: 0.75))
                .frame(width: 70, height: 70)

            // Block
            if let blockId = viewModel.getBlockAt(row: row, col: col) {
                if let blockPosition = viewModel.blockPositions[blockId] {
                    if blockPosition.row == row && blockPosition.col == col {
                        BlockView(blockId: blockId, viewModel: viewModel)
                            .onTapGesture {
                                selectedBlock = blockId
                            }
                    }
                }
            }
        }
    }
}

// MARK: - Block View

struct BlockView: View {
    let blockId: Int
    @ObservedObject var viewModel: KlotskiViewModel
    @State private var isDragging = false

    var body: some View {
        let size = viewModel.getBlockSize(blockId)
        let blockType = viewModel.getBlockType(blockId)

        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(blockColor(for: blockType))
                .frame(width: CGFloat(size.width) * 70 - 4, height: CGFloat(size.height) * 70 - 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(blockBorderColor(for: blockType), lineWidth: 2)
                )
                .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 2)

            Text(blockLabel(for: blockType))
                .font(.system(size: blockType == 1 ? 24 : 16, weight: .bold))
                .foregroundColor(.white)
        }
    }

    private func blockColor(for type: Int) -> Color {
        switch type {
        case 1: return Color.red // Cao Cao
        case 2: return Color.orange // Guan Yu
        case 3: return Color.blue // Generals
        case 4: return Color.gray // Soldiers
        default: return Color.gray
        }
    }

    private func blockBorderColor(for type: Int) -> Color {
        switch type {
        case 1: return Color.darkRed
        case 2: return Color.orange.opacity(0.8)
        case 3: return Color.blue.opacity(0.8)
        case 4: return Color.gray.opacity(0.8)
        default: return Color.gray
        }
    }

    private func blockLabel(for type: Int) -> String {
        switch type {
        case 1: return "曹操"
        case 2: return "关羽"
        case 3: return "将"
        case 4: return "兵"
        default: return ""
        }
    }
}

extension Color {
    static let darkRed = Color(red: 0.6, green: 0.1, blue: 0.1)
}

#Preview {
    KlotskiView()
}
