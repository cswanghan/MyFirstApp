//
//  RacingView.swift
//  MyFirstApp
//
//  Racing Game View
//

import SwiftUI

struct RacingView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = RacingViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Score display
                scoreDisplay
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Game area
                gameArea
                    .padding(.top, 16)

                Spacer()
            }
        }
        .onChange(of: viewModel.isGameOver) { _, isGameOver in
            if isGameOver {
                showGameOverAlert = true
            }
        }
        .alert("游戏结束!", isPresented: $showGameOverAlert) {
            Button("再来一局") {
                viewModel.startNewGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("最终得分: \(viewModel.score)")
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

            Text("赛车游戏")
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

    // MARK: - Score Display

    private var scoreDisplay: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("得分")
                    .font(.system(size: 14))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.score)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("速度")
                    .font(.system(size: 14))
                    .foregroundColor(.appSecondaryText)
                Text("Lv.\(viewModel.speedLevel)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.red)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.appCellBackground)
        .cornerRadius(12)
    }

    // MARK: - Game Area

    private var gameArea: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let roadWidth = width * 0.7

            ZStack {
                // Road background
                Rectangle()
                    .fill(Color(red: 0.3, green: 0.3, blue: 0.3))
                    .frame(width: roadWidth, height: height)
                    .offset(x: 0)

                // Road lines
                roadLines(roadWidth: roadWidth, height: height)

                // Player car
                playerCar(roadWidth: roadWidth, height: height)

                // Obstacles
                ForEach(viewModel.obstacles) { obstacle in
                    obstacleView(obstacle: obstacle, roadWidth: roadWidth, height: height)
                }
            }
            .frame(width: width, height: height)
            .background(Color(red: 0.1, green: 0.5, blue: 0.2))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        viewModel.updatePlayerPosition(value.location.x, roadWidth: roadWidth)
                    }
            )
        }
        .padding(.horizontal, 16)
    }

    private func roadLines(roadWidth: CGFloat, height: CGFloat) -> some View {
        let lineSpacing: CGFloat = 60

        return ZStack {
            ForEach(0..<Int(height / lineSpacing) + 2, id: \.self) { i in
                Rectangle()
                    .fill(Color.white)
                    .frame(width: 4, height: 30)
                    .offset(y: CGFloat(i) * lineSpacing - height + (viewModel.roadOffset.truncatingRemainder(dividingBy: lineSpacing)))
            }
        }
        .frame(width: roadWidth, height: height)
    }

    private func playerCar(roadWidth: CGFloat, height: CGFloat) -> some View {
        let carWidth: CGFloat = 40
        let carHeight: CGFloat = 70

        return RoundedRectangle(cornerRadius: 8)
            .fill(Color.red)
            .frame(width: carWidth, height: carHeight)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white, lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
            .position(
                x: roadWidth / 2 + viewModel.playerOffsetX,
                y: height - 100
            )
    }

    private func obstacleView(obstacle: Obstacle, roadWidth: CGFloat, height: CGFloat) -> some View {
        let carWidth: CGFloat = 40
        let carHeight: CGFloat = 70

        return RoundedRectangle(cornerRadius: 8)
            .fill(Color.blue)
            .frame(width: carWidth, height: carHeight)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white, lineWidth: 2)
            )
            .position(
                x: roadWidth / 2 + obstacle.x,
                y: obstacle.y
            )
    }
}

#Preview {
    RacingView()
}
