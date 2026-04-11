//
//  CatchingView.swift
//  MyFirstApp
//
//  Fruit Catching Game View
//

import SwiftUI

struct CatchingView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = CatchingViewModel()
    @State private var showGameOverAlert = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.appMainBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score and lives
                    HStack {
                        Text("得分: \(viewModel.score)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.appPrimaryText)

                        Spacer()

                        Text("生命: \(viewModel.lives)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(viewModel.lives <= 1 ? .red : .appPrimaryText)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        Color.appCellBackground
                            .cornerRadius(12)

                        // Fruits
                        ForEach(viewModel.fruits) { fruit in
                            Text(fruit.type.icon)
                                .font(.system(size: 30))
                                .position(x: fruit.x, y: fruit.y)
                        }

                        // Basket
                        Image(systemName: "basket.fill")
                            .font(.system(size: 40))
                            .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.04))
                            .position(x: viewModel.basketX, y: geometry.size.height - 80)

                        // Start overlay
                        if !viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.04))
                                Text("点击开始游戏")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.appPrimaryText)
                            }
                        }
                    }
                    .frame(height: geometry.size.height - 160)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                viewModel.moveBasket(to: value.location.x)
                            }
                    )
                    .onTapGesture {
                        if !viewModel.gameStarted {
                            viewModel.startGame()
                        }
                    }

                    // Instructions
                    Text("左右滑动控制篮子")
                        .font(.system(size: 14))
                        .foregroundColor(.appSecondaryText)
                        .padding(.top, 8)

                    Spacer()
                }
            }
            .onAppear {
                viewModel.setGameSize(width: geometry.size.width - 32, height: geometry.size.height - 160)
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
                    .foregroundColor(.appPrimaryText)
            }

            Spacer()

            Text("接水果")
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
}

#Preview {
    CatchingView()
}
