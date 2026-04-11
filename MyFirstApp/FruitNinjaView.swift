//
//  FruitNinjaView.swift
//  MyFirstApp
//
//  Fruit Ninja Game View - 切水果
//

import SwiftUI

struct FruitNinjaView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = FruitNinjaViewModel()
    @State private var showGameOverAlert = false
    @State private var swipePath: [CGPoint] = []
    @State private var lastSwipePoint: CGPoint?

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                Color(red: 0.15, green: 0.1, blue: 0.05)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Score display
                    HStack {
                        VStack(alignment: .leading) {
                            Text("得分: \(viewModel.score)")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.yellow)

                            Text("连击: \(viewModel.combo)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(viewModel.combo >= 3 ? .orange : .white)
                        }

                        Spacer()

                        VStack(alignment: .trailing) {
                            Text("生命: \(viewModel.lives)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.red)

                            Text("时间: \(viewModel.timeRemaining)s")
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    // Game area
                    ZStack {
                        // Swipe trail
                        if swipePath.count > 1 {
                            Path { path in
                                path.move(to: swipePath[0])
                                for point in swipePath.dropFirst() {
                                    path.addLine(to: point)
                                }
                            }
                            .stroke(
                                LinearGradient(
                                    colors: [.cyan, .white, .cyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 4
                            )
                        }

                        // Fruits
                        ForEach(viewModel.fruits) { fruit in
                            FruitView(fruit: fruit)
                                .position(x: fruit.x, y: fruit.y)
                        }

                        // Bombs
                        ForEach(viewModel.bombs) { bomb in
                            BombView(bomb: bomb)
                                .position(x: bomb.x, y: bomb.y)
                        }

                        // Sliced effects
                        ForEach(viewModel.sliceEffects) { effect in
                            SliceEffectView(effect: effect)
                                .position(x: effect.x, y: effect.y)
                        }

                        // Start overlay
                        if !viewModel.gameStarted && !viewModel.isPaused {
                            VStack(spacing: 16) {
                                Image(systemName: "leaf.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.green)
                                Text("切水果")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                                Text("滑动切割水果，躲避炸弹!")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                                Text("点击开始游戏")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.green)
                            }
                        }

                        // Pause overlay
                        if viewModel.isPaused && viewModel.gameStarted {
                            VStack(spacing: 16) {
                                Text("游戏暂停")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                                Button("继续") {
                                    viewModel.resumeGame()
                                }
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.green)
                                .padding(.horizontal, 40)
                                .padding(.vertical, 10)
                                .background(Color.green.opacity(0.3))
                                .cornerRadius(10)
                            }
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(20)
                        }
                    }
                    .frame(height: geometry.size.height - 180)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                if viewModel.gameStarted && !viewModel.isPaused {
                                    handleSwipe(at: value.location, in: geometry)
                                }
                            }
                            .onEnded { _ in
                                swipePath.removeAll()
                                lastSwipePoint = nil
                            }
                    )
                    .onTapGesture {
                        if !viewModel.gameStarted {
                            viewModel.startGame()
                        } else if viewModel.isPaused {
                            viewModel.resumeGame()
                        }
                    }

                    // Instructions
                    HStack(spacing: 20) {
                        Text("滑动切割")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)

                        Text("切到炸弹扣命")
                            .font(.system(size: 14))
                            .foregroundColor(.red.opacity(0.8))

                        Button {
                            viewModel.isPaused = true
                        } label: {
                            Image(systemName: "pause.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.top, 8)

                    Spacer()
                }
            }
            .onAppear {
                viewModel.setGameSize(width: geometry.size.width - 32, height: geometry.size.height - 180)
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
                Text("游戏结束!\n最终得分: \(viewModel.score)\n最高连击: \(viewModel.maxCombo)")
            }
        }
    }

    private func handleSwipe(at point: CGPoint, in geometry: GeometryProxy) {
        // Update swipe path for visual trail
        if let last = lastSwipePoint {
            let distance = hypot(point.x - last.x, point.y - last.y)
            if distance > 5 {
                swipePath.append(point)
                lastSwipePoint = point
                if swipePath.count > 10 {
                    swipePath.removeFirst()
                }
                viewModel.checkSlice(at: point)
            }
        } else {
            lastSwipePoint = point
            swipePath.append(point)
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

            Text("切水果")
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

// MARK: - Fruit View

struct FruitView: View {
    let fruit: NinjaFruit

    var body: some View {
        ZStack {
            // Fruit body
            Image(systemName: fruit.type.icon)
                .font(.system(size: fruit.size))
                .foregroundColor(fruit.type.color)
                .rotationEffect(.degrees(fruit.rotation))

            // Slice indicator when being sliced
            if fruit.isSliced {
                Image(systemName: fruit.type.icon)
                    .font(.system(size: fruit.size))
                    .foregroundColor(fruit.type.color)
                    .offset(x: 20)
                    .rotationEffect(.degrees(fruit.rotation + 30))
            }
        }
    }
}

// MARK: - Bomb View

struct BombView: View {
    let bomb: Bomb

    var body: some View {
        ZStack {
            Image(systemName: "circle.fill")
                .font(.system(size: bomb.size))
                .foregroundColor(.black)

            Image(systemName: "burst.fill")
                .font(.system(size: bomb.size * 0.6))
                .foregroundColor(.orange)

            if bomb.isSliced {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.red)
            }
        }
        .rotationEffect(.degrees(bomb.rotation))
    }
}

// MARK: - Slice Effect View

struct SliceEffectView: View {
    let effect: SliceEffect

    var body: some View {
        ZStack {
            ForEach(0..<2) { i in
                Image(systemName: effect.isBomb ? "xmark.circle.fill" : "leaf.fill")
                    .font(.system(size: effect.size))
                    .foregroundColor(effect.isBomb ? .red : .green)
                    .offset(x: effect.direction == 0 ? -20 : 20, y: effect.vOffset)
                    .opacity(effect.opacity)
                    .rotationEffect(.degrees(effect.direction == 0 ? -30 : 30))
            }
        }
    }
}

#Preview {
    FruitNinjaView()
}
