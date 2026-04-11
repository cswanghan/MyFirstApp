//
//  CityBuildingView.swift
//  MyFirstApp
//
//  City Building Game View
//

import SwiftUI

struct CityBuildingView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = CityBuildingViewModel()

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.green.opacity(0.3), Color.green.opacity(0.1)],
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
                    statsView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Game grid
                    gameGridView
                        .padding(.horizontal, 16)
                        .padding(.top, 16)

                    // Building selection
                    buildingSelectionView
                        .padding(.horizontal, 16)
                        .padding(.top, 16)

                    Spacer()
                }

                // Message overlay
                if viewModel.showMessage {
                    VStack {
                        Spacer()
                        Text(viewModel.message)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(10)
                            .padding(.bottom, 200)
                    }
                }

                // Start overlay
                if !viewModel.gameStarted {
                    startOverlay
                }

                // Pause overlay
                if viewModel.gamePaused && viewModel.gameStarted {
                    pauseOverlay
                }
            }
        }
    }

    private var headerView: some View {
        HStack {
            Button(action: {
                if viewModel.gameStarted {
                    viewModel.pauseGame()
                } else {
                    dismiss()
                }
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }

            Spacer()

            Text("城市养成")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            if viewModel.gameStarted {
                Button(action: {
                    viewModel.gamePaused ? viewModel.resumeGame() : viewModel.pauseGame()
                }) {
                    Image(systemName: viewModel.gamePaused ? "play.fill" : "pause.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }
            } else {
                Color.clear.frame(width: 20, height: 20)
            }
        }
        .padding(.bottom, 8)
    }

    private var statsView: some View {
        HStack(spacing: 16) {
            statItem(title: "资金", value: "\(viewModel.money)", icon: "dollarsign.circle.fill", color: .yellow)
            statItem(title: "人口", value: "\(viewModel.population)", icon: "person.2.fill", color: .blue)
            statItem(title: "幸福", value: "\(viewModel.happiness)%", icon: "heart.fill", color: .pink)
            statItem(title: "天数", value: "\(viewModel.day)", icon: "calendar", color: .orange)
        }
        .padding()
        .background(Color.black.opacity(0.3))
        .cornerRadius(12)
    }

    private func statItem(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
    }

    private var gameGridView: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: viewModel.gridSize)

        return LazyVGrid(columns: columns, spacing: 4) {
            ForEach(0..<viewModel.gridSize * viewModel.gridSize, id: \.self) { index in
                let x = index % viewModel.gridSize
                let y = index / viewModel.gridSize

                gridCell(x: x, y: y)
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .background(Color.gray.opacity(0.3))
        .cornerRadius(12)
    }

    private func gridCell(x: Int, y: Int) -> some View {
        let building = y < viewModel.placedBuildings.count && x < viewModel.placedBuildings[y].count
            ? viewModel.placedBuildings[y][x]
            : nil

        return ZStack {
            // Ground
            RoundedRectangle(cornerRadius: 4)
                .fill(building == nil ? Color.green.opacity(0.3) : building!.type.color.opacity(0.5))

            if let building = building {
                VStack(spacing: 2) {
                    Image(systemName: building.type.icon)
                        .font(.system(size: 20))
                        .foregroundColor(.white)

                    if building.level > 1 {
                        Text("Lv.\(building.level)")
                            .font(.system(size: 8))
                            .foregroundColor(.yellow)
                    }
                }
            }

            // Selection highlight
            if viewModel.selectedBuildingType != nil && building == nil {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.yellow, lineWidth: 2)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .onTapGesture {
            if building != nil {
                // Show upgrade/demolish options
            } else {
                viewModel.placeBuilding(at: x, y: y)
            }
        }
        .onLongPressGesture(minimumDuration: 0.5) {
            if building != nil {
                viewModel.demolishBuilding(at: x, y: y)
            }
        }
    }

    private var buildingSelectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("选择建筑")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(BuildingType.allCases, id: \.self) { type in
                        buildingButton(type: type)
                    }
                }
            }
        }
    }

    private func buildingButton(type: BuildingType) -> some View {
        let isSelected = viewModel.selectedBuildingType == type

        return Button(action: {
            viewModel.selectBuildingType(isSelected ? nil : type)
        }) {
            VStack(spacing: 4) {
                Image(systemName: type.icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .white : type.color)

                Text(type.rawValue)
                    .font(.system(size: 11))
                    .foregroundColor(.white)

                Text("\(type.cost)元")
                    .font(.system(size: 10))
                    .foregroundColor(.yellow)
            }
            .frame(width: 70, height: 70)
            .background(isSelected ? type.color : Color.black.opacity(0.3))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.white : Color.clear, lineWidth: 2)
            )
        }
    }

    private var startOverlay: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "building.2.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)

                Text("城市养成")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)

                Text("建造建筑，发展城市\n成为市长吧！")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)

                Button(action: { viewModel.startGame() }) {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("开始游戏")
                    }
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 14)
                    .background(Color.green)
                    .cornerRadius(25)
                }
            }
        }
    }

    private var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("游戏暂停")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)

                Button(action: { viewModel.resumeGame() }) {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("继续游戏")
                    }
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 14)
                    .background(Color.green)
                    .cornerRadius(25)
                }

                Button(action: {
                    viewModel.gameStarted = false
                    viewModel.gamePaused = false
                    viewModel.initializeGrid()
                    viewModel.money = 1000
                    viewModel.population = 100
                    viewModel.happiness = 50
                    viewModel.day = 1
                    viewModel.buildings = []
                }) {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        Text("重新开始")
                    }
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 14)
                    .background(Color.orange)
                    .cornerRadius(25)
                }
            }
        }
    }
}

#Preview {
    CityBuildingView()
}
