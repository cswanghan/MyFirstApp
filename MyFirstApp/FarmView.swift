//
//  FarmView.swift
//  MyFirstApp
//
//  Farm Game View
//

import SwiftUI

struct FarmView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = FarmViewModel()

    private let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Farm background
                LinearGradient(
                    colors: [Color.green.opacity(0.6), Color.green.opacity(0.3)],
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
                        StatView(icon: "sun.max.fill", value: "第\(viewModel.day)天", color: .orange)
                        StatView(icon: "basket.fill", value: "\(viewModel.getTotalHarvests())", color: .white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    // Farm grid
                    ScrollView {
                        LazyVGrid(columns: gridColumns, spacing: 8) {
                            ForEach(0..<viewModel.gridRows, id: \.self) { row in
                                ForEach(0..<viewModel.gridCols, id: \.self) { col in
                                    FarmPlotView(row: row, col: col, viewModel: viewModel)
                                }
                            }
                        }
                        .padding(16)
                    }
                    .frame(height: geometry.size.height - 320)

                    // Crop selection
                    cropSelection
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
                }

                // Message overlay
                if viewModel.showMessage {
                    VStack {
                        Text(viewModel.message)
                            .font(.system(size: 16, weight: .semibold))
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
                        Image(systemName: "leaf.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)
                        Text("农场经营")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        Text("种植作物，收获出售赚取金币")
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

            Text("农场经营")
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

    // MARK: - Crop Selection

    private var cropSelection: some View {
        VStack(spacing: 12) {
            Text("选择作物")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(CropType.allCases, id: \.self) { crop in
                        Button(action: { viewModel.selectCrop(crop) }) {
                            VStack(spacing: 4) {
                                Image(systemName: crop.icon)
                                    .font(.system(size: 24))
                                    .foregroundColor(viewModel.selectedCrop == crop ? .white : crop.color)
                                Text(crop.rawValue)
                                    .font(.system(size: 11))
                                    .foregroundColor(.white)
                                Text("\(crop.seedCost)元")
                                    .font(.system(size: 10))
                                    .foregroundColor(.yellow)
                            }
                            .frame(width: 60, height: 70)
                            .background(viewModel.selectedCrop == crop ? Color.green : Color.brown.opacity(0.6))
                            .cornerRadius(10)
                        }
                    }
                }
            }

            // Instructions
            HStack(spacing: 20) {
                Text("点击空地种植")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.8))
                Text("点击成熟收获")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.8))
                Text("长按浇水(5元)")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }
}

// MARK: - Farm Plot View

struct FarmPlotView: View {
    let row: Int
    let col: Int
    @ObservedObject var viewModel: FarmViewModel

    var body: some View {
        let plot = viewModel.plots[row][col]

        Button(action: { viewModel.harvest(at: row, col: col) }) {
            ZStack {
                // Soil background
                Rectangle()
                    .fill(soilColor)
                    .aspectRatio(1, contentMode: .fit)
                    .cornerRadius(8)

                // Crop content
                cropContent(for: plot.state)
            }
        }
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.5)
                .onEnded { _ in
                    viewModel.water(at: row, col: col)
                }
        )
        .onTapGesture {
            if case .empty = plot.state {
                viewModel.plant(at: row, col: col)
            } else if case .ready = plot.state {
                viewModel.harvest(at: row, col: col)
            }
        }
    }

    private var soilColor: Color {
        switch viewModel.plots[row][col].state {
        case .empty:
            return Color.brown.opacity(0.6)
        case .planted:
            return Color.brown.opacity(0.8)
        case .ready:
            return Color.green.opacity(0.8)
        case .wilted:
            return Color.gray.opacity(0.6)
        }
    }

    @ViewBuilder
    private func cropContent(for state: PlotState) -> some View {
        switch state {
        case .empty:
            Image(systemName: "plus")
                .font(.system(size: 24))
                .foregroundColor(.white.opacity(0.3))

        case .planted(let crop, let progress):
            VStack(spacing: 4) {
                Image(systemName: crop.icon)
                    .font(.system(size: 20))
                    .foregroundColor(crop.color.opacity(Double(progress) / 100.0 + 0.3))

                ProgressView(value: Double(progress), total: 100)
                    .progressViewStyle(LinearProgressViewStyle(tint: .green))
                    .frame(width: 40)
            }

        case .ready(let crop):
            VStack(spacing: 2) {
                Image(systemName: crop.icon)
                    .font(.system(size: 28))
                    .foregroundColor(crop.color)
                Text("收获")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
            }

        case .wilted:
            Image(systemName: "xmark")
                .font(.system(size: 24))
                .foregroundColor(.red)
        }
    }
}

#Preview {
    FarmView()
}
