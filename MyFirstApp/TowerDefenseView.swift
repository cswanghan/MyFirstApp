//
//  TowerDefenseView.swift
//  MyFirstApp
//
//  Tower Defense Game View
//

import SwiftUI

struct TowerDefenseView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = TowerDefenseViewModel()
    @State private var showGameOverAlert = false

    private let gridSize: CGFloat = 40

    var body: some View {
        ZStack {
            Color(red: 0.15, green: 0.2, blue: 0.1)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Stats
                HStack(spacing: 20) {
                    statItem(icon: "dollarsign.circle.fill", value: "\(viewModel.gold)", color: .yellow)
                    statItem(icon: "heart.fill", value: "\(viewModel.lives)", color: .red)
                    statItem(icon: "star.fill", value: "\(viewModel.score)", color: .orange)
                    statItem(icon: "waveform", value: "波 \(viewModel.wave)", color: .cyan)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)

                // Game area
                ZStack {
                    // Background grid
                    gameGrid

                    // Path
                    pathView

                    // Towers
                    ForEach(viewModel.towers) { tower in
                        towerView(tower: tower)
                    }

                    // Enemies
                    ForEach(viewModel.enemies) { enemy in
                        enemyView(enemy: enemy)
                    }

                    // Projectiles
                    ForEach(viewModel.projectiles) { projectile in
                        projectileView(projectile: projectile)
                    }
                }
                .frame(width: gridSize * 10, height: gridSize * 15)
                .clipped()
                .gesture(
                    TapGesture()
                        .onEnded { _ in
                            // Handled by individual cell taps
                        }
                )

                // Tower selection
                towerSelectionPanel
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
        }
        .onAppear {
            viewModel.startGame()
        }
        .onChange(of: viewModel.gameState) { _, newState in
            if newState == .gameOver || newState == .win {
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
            if viewModel.gameState == .win {
                Text("恭喜通关!\n最终得分: \(viewModel.score)")
            } else {
                Text("游戏结束!\n最终得分: \(viewModel.score)")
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

            Text("塔防游戏")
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

    // MARK: - Stat Item
    private func statItem(icon: String, value: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
        }
    }

    // MARK: - Game Grid
    private var gameGrid: some View {
        Canvas { context, size in
            // Draw grid lines
            for x in 0...10 {
                var path = Path()
                path.move(to: CGPoint(x: CGFloat(x) * gridSize, y: 0))
                path.addLine(to: CGPoint(x: CGFloat(x) * gridSize, y: size.height))
                context.stroke(path, with: .color(.gray.opacity(0.3)), lineWidth: 0.5)
            }

            for y in 0...15 {
                var path = Path()
                path.move(to: CGPoint(x: 0, y: CGFloat(y) * gridSize))
                path.addLine(to: CGPoint(x: size.width, y: CGFloat(y) * gridSize))
                context.stroke(path, with: .color(.gray.opacity(0.3)), lineWidth: 0.5)
            }
        }
    }

    // MARK: - Path View
    private var pathView: some View {
        Path { path in
            if viewModel.path.count > 1 {
                path.move(to: viewModel.path[0])
                for point in viewModel.path.dropFirst() {
                    path.addLine(to: point)
                }
            }
        }
        .stroke(Color(red: 0.4, green: 0.3, blue: 0.2), lineWidth: gridSize * 0.8)
    }

    // MARK: - Tower View
    private func towerView(tower: Tower) -> some View {
        ZStack {
            Circle()
                .fill(tower.color.opacity(0.3))
                .frame(width: tower.range * 2, height: tower.range * 2)

            Circle()
                .fill(tower.color)
                .frame(width: gridSize * 0.8, height: gridSize * 0.8)

            Image(systemName: tower.type.icon)
                .font(.system(size: 16))
                .foregroundColor(.white)
        }
        .position(tower.position)
    }

    // MARK: - Enemy View
    private func enemyView(enemy: TdEnemy) -> some View {
        ZStack {
            // Health bar background
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.red)
                .frame(width: gridSize * 0.7, height: 4)
                .offset(y: -gridSize * 0.5)

            // Health bar
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.green)
                .frame(width: gridSize * 0.7 * enemy.healthPercentage, height: 4)
                .offset(y: -gridSize * 0.5)

            // Enemy body
            Circle()
                .fill(Color.purple)
                .frame(width: gridSize * 0.6, height: gridSize * 0.6)
        }
        .position(enemy.position)
    }

    // MARK: - Projectile View
    private func projectileView(projectile: Projectile) -> some View {
        Circle()
            .fill(projectile.type.color)
            .frame(width: 8, height: 8)
            .position(projectile.position)
    }

    // MARK: - Tower Selection Panel
    private var towerSelectionPanel: some View {
        VStack(spacing: 8) {
            Text("选择塔: 金币 \(viewModel.gold)")
                .font(.system(size: 14))
                .foregroundColor(.white)

            HStack(spacing: 16) {
                ForEach(TowerType.allCases, id: \.self) { type in
                    towerButton(type: type)
                }
            }
        }
        .padding()
        .background(Color.black.opacity(0.5))
        .cornerRadius(12)
    }

    private func towerButton(type: TowerType) -> some View {
        let isSelected = viewModel.selectedTowerType == type
        let canAfford = viewModel.gold >= type.cost

        return Button(action: {
            viewModel.selectTowerType(type)
        }) {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(isSelected ? type.color : type.color.opacity(0.5))
                        .frame(width: 44, height: 44)

                    Image(systemName: type.icon)
                        .font(.system(size: 20))
                        .foregroundColor(canAfford ? .white : .gray)
                }
                .overlay(
                    Circle()
                        .stroke(isSelected ? Color.white : Color.clear, lineWidth: 2)
                )

                Text(type.rawValue)
                    .font(.system(size: 10))
                    .foregroundColor(canAfford ? .white : .gray)

                Text("\(type.cost)")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(canAfford ? .yellow : .gray)
            }
        }
        .disabled(!canAfford)
    }
}

#Preview {
    TowerDefenseView()
}
