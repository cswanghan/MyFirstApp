//
//  MiningView.swift
//  MyFirstApp
//
//  Mining Game View
//

import SwiftUI

struct MiningView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = MiningViewModel()
    @State private var showGameOverAlert = false

    private let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 8)

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Mine background
                LinearGradient(
                    colors: [Color.brown.opacity(0.8), Color.brown.opacity(0.4)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Stats
                    HStack {
                        StatView(icon: "dollarsign.circle.fill", value: "\(viewModel.money)", color: .yellow)
                        StatView(icon: "bolt.fill", value: "\(viewModel.energy)", color: viewModel.energy < 30 ? .red : .orange)
                        StatView( icon: "arrow.down", value: "层 \(viewModel.depth)", color: .white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    // Grid
                    ScrollView {
                        LazyVGrid(columns: gridColumns, spacing: 4) {
                            ForEach(0..<viewModel.gridRows, id: \.self) { row in
                                ForEach(0..<viewModel.gridCols, id: \.self) { col in
                                    MiningCellView(row: row, col: col, viewModel: viewModel)
                                }
                            }
                        }
                        .padding(16)
                    }
                    .frame(height: geometry.size.height - 280)

                    // Tools
                    toolBar
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
                }

                // Message overlay
                if viewModel.showMessage {
                    VStack {
                        Text(viewModel.message)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(12)
                            .padding(.top, 100)
                        Spacer()
                    }
                }

                // Start overlay
                if !viewModel.gameStarted {
                    VStack(spacing: 20) {
                        Image(systemName: "hammer.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.yellow)
                        Text("挖矿游戏")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        Text("点击矿石挖掘收集资源")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.8))
                        Button(action: { viewModel.startGame() }) {
                            Text("开始游戏")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 40)
                                .padding(.vertical, 12)
                                .background(Color.green)
                                .cornerRadius(25)
                        }
                    }
                }
            }
            .onChange(of: viewModel.isGameOver) { _, over in
                if over {
                    showGameOverAlert = true
                }
            }
            .alert("游戏结束", isPresented: $showGameOverAlert) {
                Button("重新开始") {
                    viewModel.startGame()
                }
                Button("返回", role: .cancel) {
                    dismiss()
                }
            } message: {
                Text("游戏结束!\n收集矿石总价值: \(viewModel.money) 元\n到达层数: \(viewModel.depth)")
            }
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }

            Spacer()

            Text("挖矿游戏")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button(action: { viewModel.startGame() }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }

    // MARK: - Tool Bar

    private var toolBar: some View {
        VStack(spacing: 12) {
            // Tool selection
            HStack(spacing: 16) {
                ForEach(MiningViewModel.ToolType.allCases, id: \.self) { tool in
                    Button(action: { viewModel.selectTool(tool) }) {
                        VStack(spacing: 4) {
                            Image(systemName: tool.icon)
                                .font(.system(size: 24))
                            Text(tool.rawValue)
                                .font(.system(size: 12))
                        }
                        .foregroundColor(viewModel.selectedTool == tool ? .white : .white.opacity(0.7))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(viewModel.selectedTool == tool ? Color.orange : Color.brown.opacity(0.6))
                        .cornerRadius(10)
                    }
                }
            }

            // Buy energy button
            Button(action: { viewModel.buyEnergy() }) {
                HStack {
                    Image(systemName: "bolt.circle.fill")
                    Text("购买体力 (20元)")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.red.opacity(0.8))
                .cornerRadius(10)
            }
        }
    }
}

// MARK: - Cell View

struct MiningCellView: View {
    let row: Int
    let col: Int
    @ObservedObject var viewModel: MiningViewModel

    var body: some View {
        let ore = row < viewModel.grid.count && col < viewModel.grid[row].count ? viewModel.grid[row][col] : nil

        Button(action: { viewModel.dig(at: row, col: col) }) {
            ZStack {
                // Empty cell
                Rectangle()
                    .fill(Color.brown.opacity(0.6))
                    .aspectRatio(1, contentMode: .fit)
                    .cornerRadius(4)

                // Ore
                if let ore = ore {
                    if ore.revealed {
                        Image(systemName: ore.type.icon)
                            .font(.system(size: 24))
                            .foregroundColor(ore.type.color)
                    } else {
                        Image(systemName: "questionmark")
                            .font(.system(size: 20))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Stat View

struct StatView: View {
    let icon: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    MiningView()
}
