//
//  CarrotDefenseView.swift
//  MyFirstApp
//
//  Carrot Defense Game View - 保卫萝卜
//

import SwiftUI

struct CarrotDefenseView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = CarrotDefenseViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(red: 0.2, green: 0.6, blue: 0.2).ignoresSafeArea()

                VStack(spacing: 0) {
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    gameInfoView

                    gameAreaView(geometry: geometry)

                    towerSelectionView

                    Spacer()
                }
            }
            .onAppear {
                viewModel.setGameSize(width: geometry.size.width - 32, height: geometry.size.height - 200)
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
                let result = viewModel.wave >= viewModel.maxWaves ? "你赢了!" : "萝卜被吃了!"
                Text("\(result)\n波次: \(viewModel.wave)/\(viewModel.maxWaves)")
            }
        }
    }

    private var gameInfoView: some View {
        HStack {
            Text("波次: \(viewModel.wave)/\(viewModel.maxWaves)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            Text("💰 \(viewModel.gold)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.yellow)

            Spacer()

            Text("萝卜: \(viewModel.carrotHealth)%")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(viewModel.carrotHealth <= 30 ? .red : .orange)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private func gameAreaView(geometry: GeometryProxy) -> some View {
        ZStack {
            Color(red: 0.3, green: 0.7, blue: 0.3)
                .cornerRadius(12)

            Path { path in
                let pathPoints = viewModel.pathPoints
                if pathPoints.count > 0 {
                    path.move(to: pathPoints[0])
                    for point in pathPoints.dropFirst() {
                        path.addLine(to: point)
                    }
                }
            }
            .stroke(Color(red: 0.76, green: 0.64, blue: 0.46), lineWidth: 30)
            .cornerRadius(15)

            towersLayer
            enemiesLayer
            projectilesLayer
            carrotLayer
            startOverlay
        }
        .frame(height: geometry.size.height - 200)
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .onTapGesture { location in
            if !viewModel.gameStarted {
                viewModel.startGame()
            } else {
                viewModel.placeTower(at: location)
            }
        }
    }

    private var towersLayer: some View {
        ForEach(viewModel.towers) { tower in
            VStack(spacing: 2) {
                Image(systemName: tower.type.icon)
                    .font(.system(size: tower.type.size))
                    .foregroundColor(tower.type.color)

                if tower.level > 1 {
                    Text("★\(tower.level)")
                        .font(.system(size: 8))
                        .foregroundColor(.yellow)
                }
            }
            .position(x: tower.x, y: tower.y)
        }
    }

    private var enemiesLayer: some View {
        ForEach(viewModel.enemies) { enemy in
            VStack(spacing: 2) {
                Text(enemy.type.emoji)
                    .font(.system(size: enemy.size))

                if enemy.isBoss {
                    Text("BOSS")
                        .font(.system(size: 6, weight: .bold))
                        .foregroundColor(.red)
                }

                Rectangle()
                    .fill(Color.red)
                    .frame(width: 25, height: 3)
                    .overlay(
                        Rectangle()
                            .fill(Color.green)
                            .frame(width: 25 * CGFloat(enemy.health) / CGFloat(enemy.maxHealth), height: 3)
                    )
            }
            .position(x: enemy.x, y: enemy.y)
        }
    }

    private var projectilesLayer: some View {
        ForEach(viewModel.projectiles) { projectile in
            Circle()
                .fill(projectile.type == .cannon ? .black : .yellow)
                .frame(width: projectile.size, height: projectile.size)
                .position(x: projectile.x, y: projectile.y)
        }
    }

    private var carrotLayer: some View {
        Group {
            if let carrotPos = viewModel.carrotPosition {
                VStack {
                    Text("🥕")
                        .font(.system(size: 40))

                    Rectangle()
                        .fill(Color.red)
                        .frame(width: 40, height: 4)
                        .overlay(
                            Rectangle()
                                .fill(Color.green)
                                .frame(width: 40 * CGFloat(viewModel.carrotHealth) / 100, height: 4)
                        )
                }
                .position(x: carrotPos.x, y: carrotPos.y)
            }
        }
    }

    private var startOverlay: some View {
        Group {
            if !viewModel.gameStarted {
                VStack(spacing: 16) {
                    Image(systemName: "carrot.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.orange)
                    Text("点击开始游戏")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                }
            }
        }
    }

    @ViewBuilder
    private var towerSelectionView: some View {
        if viewModel.gameStarted && viewModel.gold >= 50 {
            towerButtonsView
                .padding(.top, 8)
        }
    }

    private var towerButtonsView: some View {
        HStack(spacing: 20) {
            ForEach(CarrotDefenseViewModel.TowerType.allCases, id: \.self) { type in
                towerButton(for: type)
            }
        }
    }

    private func towerButton(for type: CarrotDefenseViewModel.TowerType) -> some View {
        Button(action: { viewModel.selectTowerType(type) }) {
            towerButtonContent(type: type)
        }
    }

    private func towerButtonContent(type: CarrotDefenseViewModel.TowerType) -> some View {
        VStack(spacing: 4) {
            Image(systemName: type.icon)
                .font(.system(size: 24))
            Text("\(type.cost)")
                .font(.system(size: 12))
        }
        .foregroundColor(viewModel.selectedTowerType == type ? .white : .gray)
        .frame(width: 60, height: 60)
        .background(towerButtonBackground(type: type))
        .cornerRadius(10)
    }

    private func towerButtonBackground(type: CarrotDefenseViewModel.TowerType) -> Color {
        if viewModel.selectedTowerType == type {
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

            Text("保卫萝卜")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.orange)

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
    CarrotDefenseView()
}
