//
//  Match3AdvancedView.swift
//  MyFirstApp
//
//  Match-3 Advanced Game View
//

import SwiftUI

struct Match3AdvancedView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = Match3AdvancedViewModel()
    @State private var tileSize: CGFloat = 40

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.purple.opacity(0.4), Color.pink.opacity(0.2)],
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

                    Spacer()

                    // Info
                    infoView
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
                }

                // Message overlay
                if viewModel.showMessage {
                    VStack {
                        Spacer()
                        Text(viewModel.message)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(12)
                            .padding(.bottom, 200)
                    }
                }

                // Game Over / Win overlay
                if viewModel.gameOver || viewModel.gameWon {
                    overlayView
                }
            }
        }
    }

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }

            Spacer()

            Text("对对碰高级版")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button(action: { viewModel.startNewGame() }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
        }
        .padding(.bottom, 8)
    }

    private var statsView: some View {
        HStack(spacing: 16) {
            VStack(spacing: 4) {
                Text("\(viewModel.score)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.yellow)
                Text("得分")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)

            VStack(spacing: 4) {
                Text("\(viewModel.moves)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.orange)
                Text("步数")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)

            VStack(spacing: 4) {
                Text("\(viewModel.level)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.green)
                Text("关卡")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)

            VStack(spacing: 4) {
                Text("\(viewModel.targetScore)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.red)
                Text("目标")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .background(Color.black.opacity(0.3))
        .cornerRadius(12)
    }

    private var gameGridView: some View {
        VStack(spacing: 4) {
            ForEach(0..<viewModel.gridSize, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(0..<viewModel.gridSize, id: \.self) { col in
                        tileView(row: row, col: col)
                    }
                }
            }
        }
        .padding(8)
        .background(Color.black.opacity(0.3))
        .cornerRadius(12)
    }

    private func tileView(row: Int, col: Int) -> some View {
        let tile = viewModel.grid[row][col]

        return ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(tile.isSelected ? Color.white.opacity(0.3) : tile.type.color.opacity(0.6))
                .frame(width: tileSize, height: tileSize)

            Image(systemName: tile.type.icon)
                .font(.system(size: 24))
                .foregroundColor(tile.type.color)

            if tile.isMatched {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white, lineWidth: 3)
            }
        }
        .onTapGesture {
            viewModel.selectTile(at: row, col: col)
        }
    }

    private var infoView: some View {
        VStack(spacing: 8) {
            Text("交换相邻方块，三个或更多相同方块可消除")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.8))

            HStack(spacing: 16) {
                ForEach(AdvancedTileType.normal, id: \.self) { type in
                    Image(systemName: type.icon)
                        .font(.system(size: 16))
                        .foregroundColor(type.color)
                }
            }
        }
    }

    private var overlayView: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                if viewModel.gameWon {
                    Image(systemName: "star.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.yellow)

                    Text("恭喜过关！")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Text("得分: \(viewModel.score)")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.8))

                    Button(action: { viewModel.nextLevel() }) {
                        HStack {
                            Image(systemName: "arrow.right.circle.fill")
                            Text("下一关")
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 14)
                        .background(Color.green)
                        .cornerRadius(25)
                    }
                } else {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.red)

                    Text("游戏结束")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Text("最终得分: \(viewModel.score)")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.8))

                    Text("目标得分: \(viewModel.targetScore)")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.6))
                }

                Button(action: { viewModel.startNewGame() }) {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        Text("重新开始")
                    }
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 14)
                    .background(Color.blue)
                    .cornerRadius(25)
                }
            }
        }
    }
}

#Preview {
    Match3AdvancedView()
}
