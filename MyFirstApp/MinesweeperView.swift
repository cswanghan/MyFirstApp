//
//  MinesweeperView.swift
//  MyFirstApp
//
//  Minesweeper game view
//

import SwiftUI
import Combine

struct MinesweeperView: View {
    @StateObject private var viewModel = MinesweeperViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showGameOver = false

    var body: some View {
        ZStack {
            Color.appMainBackground
                .ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView
                    .padding(.horizontal, GameConstants.horizontalPadding)

                Spacer()

                // Game Grid
                MinesweeperGridView(viewModel: viewModel)
                    .padding(.horizontal, GameConstants.horizontalPadding)

                Spacer()

                // Controls
                controlsView
                    .padding(.horizontal, GameConstants.horizontalPadding)
                    .padding(.bottom, 16)
            }
            .padding(.top, 16)
        }
        .onAppear {
            viewModel.startGame()
        }
        .alert(viewModel.gameStatus == .won ? "恭喜获胜" : "游戏结束", isPresented: $showGameOver) {
            Button("再来一局") {
                viewModel.startGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            if viewModel.gameStatus == .won {
                Text("恭喜你扫清了所有地雷！\n用时: \(viewModel.timeElapsed)s")
            } else {
                Text("你踩到地雷了！\n最终得分: \(viewModel.score)")
            }
        }
        .onReceive(viewModel.$gameOver) { isGameOver in
            if isGameOver {
                showGameOver = true
            }
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primaryText)
                    .frame(width: 44, height: 44)
            }

            Text("扫雷")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primaryText)

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "flag.fill")
                        .font(.system(size: 12))
                    Text("\(viewModel.minesRemaining)")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(.primaryText)

                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 12))
                    Text("\(viewModel.timeElapsed)s")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(.primaryText)
            }
        }
    }

    // MARK: - Controls

    private var controlsView: some View {
        VStack(spacing: 12) {
            HStack {
                // Flag mode toggle
                Button(action: {
                    viewModel.toggleFlagMode()
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: viewModel.isFlagMode ? "flag.fill" : "flag")
                        Text(viewModel.isFlagMode ? "标记模式" : "点击模式")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(viewModel.isFlagMode ? .white : .primaryText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(viewModel.isFlagMode ? Color.red : ThemeManager.shared.buttonBackground)
                    .cornerRadius(GameConstants.buttonCornerRadius)
                }

                Spacer()
                    .frame(width: 12)

                // New game
                Button(action: {
                    viewModel.startGame()
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.counterclockwise")
                        Text("新游戏")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(ThemeManager.shared.buttonBackground)
                    .cornerRadius(GameConstants.buttonCornerRadius)
                }
            }
        }
    }
}

// MARK: - Minesweeper Grid View

struct MinesweeperGridView: View {
    @ObservedObject var viewModel: MinesweeperViewModel
    private let columns = 9
    private let rows = 9
    private let cellSize: CGFloat = 36

    var body: some View {
        VStack(spacing: 2) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<columns, id: \.self) { col in
                        MinesweeperCellView(
                            cell: viewModel.grid[row][col],
                            size: cellSize
                        )
                        .onTapGesture {
                            viewModel.handleTap(row: row, col: col)
                        }
                        .onLongPressGesture(minimumDuration: 0.5) {
                            viewModel.handleLongPress(row: row, col: col)
                        }
                    }
                }
            }
        }
        .background(ThemeManager.shared.cellBackground)
        .padding(4)
        .background(Color.appMainBackground)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Minesweeper Cell View

struct MinesweeperCellView: View {
    let cell: MinesweeperCell
    let size: CGFloat

    var body: some View {
        ZStack {
            // Background
            if cell.isRevealed {
                ThemeManager.shared.emptyCellColor
            } else {
                ThemeManager.shared.buttonBackground
                    .cornerRadius(4)
            }

            // Content
            if cell.isRevealed {
                if cell.isMine {
                    Image(systemName: "mine")
                        .font(.system(size: size * 0.5))
                        .foregroundColor(.red)
                } else if cell.neighborMines > 0 {
                    Text("\(cell.neighborMines)")
                        .font(.system(size: size * 0.5, weight: .bold))
                        .foregroundColor(numberColor(for: cell.neighborMines))
                }
            } else if cell.isFlagged {
                Image(systemName: "flag.fill")
                    .font(.system(size: size * 0.5))
                    .foregroundColor(.red)
            }
        }
        .frame(width: size, height: size)
    }

    private func numberColor(for number: Int) -> Color {
        switch number {
        case 1: return .blue
        case 2: return .green
        case 3: return .red
        case 4: return .purple
        case 5: return .orange
        case 6: return .cyan
        case 7: return .black
        case 8: return .gray
        default: return .primaryText
        }
    }
}

// MARK: - Minesweeper Game Model

struct MinesweeperCell: Identifiable, Equatable {
    let id = UUID()
    var row: Int
    var col: Int
    var isMine: Bool = false
    var isRevealed: Bool = false
    var isFlagged: Bool = false
    var neighborMines: Int = 0
}

enum MinesweeperStatus {
    case playing
    case won
    case lost
}

@MainActor
class MinesweeperViewModel: ObservableObject {
    @Published var grid: [[MinesweeperCell]] = []
    @Published var score: Int = 0
    @Published var timeElapsed: Int = 0
    @Published var minesRemaining: Int = 10
    @Published var gameStatus: MinesweeperStatus = .playing
    @Published var gameOver: Bool = false
    @Published var isFlagMode: Bool = false

    private let rows = 9
    private let cols = 9
    private let totalMines = 10
    private var timer: Timer?

    init() {
        startGame()
    }

    func startGame() {
        grid = []
        score = 0
        timeElapsed = 0
        minesRemaining = totalMines
        gameStatus = .playing
        gameOver = false
        isFlagMode = false

        for row in 0..<rows {
            var rowCells: [MinesweeperCell] = []
            for col in 0..<cols {
                rowCells.append(MinesweeperCell(row: row, col: col))
            }
            grid.append(rowCells)
        }

        placeMines()
        calculateNeighbors()
        startTimer()
    }

    private func placeMines() {
        var minesPlaced = 0
        while minesPlaced < totalMines {
            let row = Int.random(in: 0..<rows)
            let col = Int.random(in: 0..<cols)
            if !grid[row][col].isMine {
                grid[row][col].isMine = true
                minesPlaced += 1
            }
        }
    }

    private func calculateNeighbors() {
        for row in 0..<rows {
            for col in 0..<cols {
                if grid[row][col].isMine { continue }
                grid[row][col].neighborMines = countNeighborMines(row: row, col: col)
            }
        }
    }

    private func countNeighborMines(row: Int, col: Int) -> Int {
        var count = 0
        for dr in -1...1 {
            for dc in -1...1 {
                if dr == 0 && dc == 0 { continue }
                let nr = row + dr
                let nc = col + dc
                if nr >= 0 && nr < rows && nc >= 0 && nc < cols && grid[nr][nc].isMine {
                    count += 1
                }
            }
        }
        return count
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.timeElapsed += 1
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    func handleTap(row: Int, col: Int) {
        guard gameStatus == .playing else { return }
        if isFlagMode {
            toggleFlag(row: row, col: col)
        } else {
            revealCell(row: row, col: col)
        }
    }

    func handleLongPress(row: Int, col: Int) {
        guard gameStatus == .playing else { return }
        toggleFlag(row: row, col: col)
    }

    func toggleFlagMode() {
        isFlagMode.toggle()
    }

    private func toggleFlag(row: Int, col: Int) {
        guard !grid[row][col].isRevealed else { return }
        grid[row][col].isFlagged.toggle()
        minesRemaining += grid[row][col].isFlagged ? -1 : 1
    }

    private func revealCell(row: Int, col: Int) {
        guard !grid[row][col].isFlagged && !grid[row][col].isRevealed else { return }
        grid[row][col].isRevealed = true

        if grid[row][col].isMine {
            gameOver = true
            gameStatus = .lost
            stopTimer()
            revealAllMines()
        } else {
            score += 10 * grid[row][col].neighborMines + 10
            if grid[row][col].neighborMines == 0 {
                revealEmptyNeighbors(row: row, col: col)
            }
            checkWinCondition()
        }
    }

    private func revealEmptyNeighbors(row: Int, col: Int) {
        for dr in -1...1 {
            for dc in -1...1 {
                if dr == 0 && dc == 0 { continue }
                let nr = row + dr
                let nc = col + dc
                if nr >= 0 && nr < rows && nc >= 0 && nc < cols {
                    if !grid[nr][nc].isRevealed && !grid[nr][nc].isFlagged {
                        revealCell(row: nr, col: nc)
                    }
                }
            }
        }
    }

    private func revealAllMines() {
        for row in 0..<rows {
            for col in 0..<cols {
                if grid[row][col].isMine {
                    grid[row][col].isRevealed = true
                }
            }
        }
    }

    private func checkWinCondition() {
        var revealedCount = 0
        for row in 0..<rows {
            for col in 0..<cols {
                if grid[row][col].isRevealed && !grid[row][col].isMine {
                    revealedCount += 1
                }
            }
        }
        if revealedCount == (rows * cols) - totalMines {
            gameStatus = .won
            gameOver = true
            stopTimer()
            score += max(1000 - timeElapsed * 5, 100)
        }
    }
}

#Preview {
    MinesweeperView()
}
