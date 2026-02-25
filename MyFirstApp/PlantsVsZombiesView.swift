//
//  PlantsVsZombiesView.swift
//  MyFirstApp
//
//  Plants vs Zombies Game View - 植物大战僵尸
//

import SwiftUI

struct PlantsVsZombiesView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = PlantsVsZombiesViewModel()
    @State private var showGameOverAlert = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 5)

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(red: 0.1, green: 0.3, blue: 0.1).ignoresSafeArea()

                VStack(spacing: 0) {
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    gameInfoView

                    gameAreaView(geometry: geometry)

                    if viewModel.gameStarted {
                        plantSelectionBar
                            .padding(.top, 8)
                    }

                    Spacer()
                }
            }
            .onAppear {
                viewModel.setGameSize(width: geometry.size.width - 32, height: geometry.size.height - 280)
                viewModel.startNewGame()
            }
            .onChange(of: viewModel.isGameOver) { _, over in
                if over {
                    showGameOverAlert = true
                }
            }
            .alert("游戏结束", isPresented: $showGameOverAlert) {
                Button("重新开始") {
                    viewModel.startNewGame()
                }
                Button("返回", role: .cancel) {
                    dismiss()
                }
            } message: {
                let result = viewModel.wave > viewModel.maxWaves ? "你赢了!" : "僵尸吃掉了脑子!"
                Text("\(result)\n存活波次: \(viewModel.wave)")
            }
        }
    }

    private var gameInfoView: some View {
        HStack {
            Text("☀️ \(viewModel.sun)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.yellow)

            Spacer()

            Text("波次: \(viewModel.wave)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            Text("僵尸: \(viewModel.zombiesRemaining)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.red)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private func gameAreaView(geometry: GeometryProxy) -> some View {
        ZStack {
            lawnGrid(geometry: geometry)
            plantsLayer(geometry: geometry)
            zombiesLayer(geometry: geometry)
            projectilesLayer(geometry: geometry)
            startOverlay
        }
        .frame(height: geometry.size.height - 280)
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .onTapGesture { location in
            if !viewModel.gameStarted {
                viewModel.startGame()
            } else {
                viewModel.handleTap(at: location, screenWidth: geometry.size.width - 32, screenHeight: geometry.size.height - 280)
            }
        }
    }

    private func lawnGrid(geometry: GeometryProxy) -> some View {
        LazyVGrid(columns: columns, spacing: 2) {
            ForEach(0..<45, id: \.self) { index in
                Rectangle()
                    .fill(index / 5 % 2 == 0 ? Color(red: 0.2, green: 0.5, blue: 0.2) : Color(red: 0.25, green: 0.55, blue: 0.25))
                    .aspectRatio(1, contentMode: .fit)
            }
        }
    }

    private func plantsLayer(geometry: GeometryProxy) -> some View {
        ForEach(viewModel.plants) { plant in
            plantView(plant: plant, geometry: geometry)
        }
    }

    private func plantView(plant: PlantsVsZombiesViewModel.Plant, geometry: GeometryProxy) -> some View {
        let col = plant.gridIndex % 5
        let row = plant.gridIndex / 5
        let cellWidth = (geometry.size.width - 32) / 5
        let cellHeight = (geometry.size.height - 280) / 9

        return VStack(spacing: 2) {
            Image(systemName: plant.type.icon)
                .font(.system(size: plant.type.size))
                .foregroundColor(plant.type.color)

            if plant.health < plant.type.health {
                Rectangle()
                    .fill(Color.red)
                    .frame(width: 25, height: 3)
                    .overlay(
                        Rectangle()
                            .fill(Color.green)
                            .frame(width: 25 * CGFloat(plant.health) / CGFloat(plant.type.health), height: 3)
                    )
            }
        }
        .position(
            x: CGFloat(col) * cellWidth + cellWidth / 2 + 16,
            y: CGFloat(row) * cellHeight + cellHeight / 2
        )
    }

    private func zombiesLayer(geometry: GeometryProxy) -> some View {
        ForEach(viewModel.zombies) { zombie in
            zombieView(zombie: zombie, geometry: geometry)
        }
    }

    private func zombieView(zombie: PlantsVsZombiesViewModel.PvZEnemy, geometry: GeometryProxy) -> some View {
        let col = zombie.gridIndex % 5
        let row = zombie.gridIndex / 5
        let cellWidth = (geometry.size.width - 32) / 5
        let cellHeight = (geometry.size.height - 280) / 9

        return VStack(spacing: 2) {
            Text(zombie.type.emoji)
                .font(.system(size: 30))
                .opacity(zombie.eating ? 0.7 : 1.0)

            Rectangle()
                .fill(Color.red)
                .frame(width: 25, height: 3)
                .overlay(
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: 25 * CGFloat(zombie.health) / CGFloat(zombie.type.health), height: 3)
                )
        }
        .position(
            x: CGFloat(col) * cellWidth + cellWidth / 2 + 16 + zombie.offsetX,
            y: CGFloat(row) * cellHeight + cellHeight / 2
        )
    }

    private func projectilesLayer(geometry: GeometryProxy) -> some View {
        ForEach(viewModel.projectiles) { projectile in
            let col = projectile.gridIndex % 5
            let row = projectile.gridIndex / 5
            let cellWidth = (geometry.size.width - 32) / 5
            let cellHeight = (geometry.size.height - 280) / 9

            Image(systemName: projectile.type == .pea ? "🟢" : "☀️")
                .font(.system(size: projectile.type == .pea ? 16 : 14))
                .position(
                    x: CGFloat(col) * cellWidth + cellWidth / 2 + 16 + projectile.offsetX,
                    y: CGFloat(row) * cellHeight + cellHeight / 2
                )
        }
    }

    private var startOverlay: some View {
        Group {
            if !viewModel.gameStarted {
                VStack(spacing: 16) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                    Text("点击开始游戏")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                }
            }
        }
    }

    private var plantSelectionBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(PlantsVsZombiesViewModel.PlantType.allCases, id: \.self) { type in
                    plantButton(for: type)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func plantButton(for type: PlantsVsZombiesViewModel.PlantType) -> some View {
        Button(action: { viewModel.selectPlantType(type) }) {
            VStack(spacing: 4) {
                Image(systemName: type.icon)
                    .font(.system(size: 24))
                Text("\(type.cost)")
                    .font(.system(size: 12))
            }
            .foregroundColor(viewModel.selectedPlantType == type ? .white : .gray)
            .frame(width: 60, height: 60)
            .background(plantButtonBackground(type: type))
            .cornerRadius(10)
        }
        .disabled(viewModel.sun < type.cost)
    }

    private func plantButtonBackground(type: PlantsVsZombiesViewModel.PlantType) -> Color {
        if viewModel.selectedPlantType == type {
            return type.color.opacity(0.8)
        }
        return Color.gray.opacity(0.3)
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

            Text("植物大战僵尸")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.green)

            Spacer()

            Button(action: { viewModel.startNewGame() }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }
}

#Preview {
    PlantsVsZombiesView()
}
