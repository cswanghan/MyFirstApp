//
//  FarmViewModel.swift
//  MyFirstApp
//
//  Farm Game ViewModel
//

import SwiftUI
import Combine

enum CropType: String, CaseIterable {
    case wheat = "小麦"
    case corn = "玉米"
    case carrot = "胡萝卜"
    case tomato = "番茄"
    case strawberry = "草莓"
    case watermelon = "西瓜"

    var icon: String {
        switch self {
        case .wheat: return "leaf.fill"
        case .corn: return "oval.fill"
        case .carrot: return "carrot.fill"
        case .tomato: return "circle.fill"
        case .strawberry: return "heart.fill"
        case .watermelon: return "circle.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .wheat: return .yellow
        case .corn: return .orange
        case .carrot: return .orange
        case .tomato: return .red
        case .strawberry: return .pink
        case .watermelon: return .green
        }
    }

    var seedCost: Int {
        switch self {
        case .wheat: return 10
        case .corn: return 20
        case .carrot: return 15
        case .tomato: return 25
        case .strawberry: return 40
        case .watermelon: return 50
        }
    }

    var growTime: Int {
        switch self {
        case .wheat: return 5
        case .corn: return 8
        case .carrot: return 6
        case .tomato: return 10
        case .strawberry: return 12
        case .watermelon: return 15
        }
    }

    var harvestValue: Int {
        switch self {
        case .wheat: return 25
        case .corn: return 50
        case .carrot: return 40
        case .tomato: return 70
        case .strawberry: return 100
        case .watermelon: return 150
        }
    }
}

enum PlotState {
    case empty
    case planted(CropType, Int) // crop type, growth progress (0-100)
    case ready(CropType)
    case wilted
}

struct Plot: Identifiable {
    let id = UUID()
    var state: PlotState = .empty
    var row: Int = 0
    var col: Int = 0
}

class FarmViewModel: ObservableObject {
    @Published var money: Int = 200
    @Published var day: Int = 1
    @Published var plots: [[Plot]] = []
    @Published var selectedCrop: CropType = .wheat
    @Published var message: String = ""
    @Published var showMessage: Bool = false
    @Published var gameStarted: Bool = false
    @Published var gamePaused: Bool = false
    @Published var inventory: [CropType: Int] = [:]

    let gridRows = 4
    let gridCols = 4

    private var timer: Timer?
    private let dayDuration: TimeInterval = 2.0

    init() {
        initializeFarm()
    }

    func initializeFarm() {
        plots = Array(repeating: Array(repeating: Plot(), count: gridCols), count: gridRows)
        for row in 0..<gridRows {
            for col in 0..<gridCols {
                plots[row][col].row = row
                plots[row][col].col = col
            }
        }
    }

    func startGame() {
        gameStarted = true
        gamePaused = false
        money = 200
        day = 1
        initializeFarm()
        startTimer()
    }

    func pauseGame() {
        gamePaused = true
        timer?.invalidate()
    }

    func resumeGame() {
        gamePaused = false
        startTimer()
    }

    func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: dayDuration, repeats: true) { [weak self] _ in
            self?.nextDay()
        }
    }

    func nextDay() {
        day += 1

        // Grow crops
        for row in 0..<gridRows {
            for col in 0..<gridCols {
                if case .planted(let crop, let progress) = plots[row][col].state {
                    let newProgress = progress + (100 / crop.growTime)
                    if newProgress >= 100 {
                        plots[row][col].state = .ready(crop)
                    } else {
                        plots[row][col].state = .planted(crop, newProgress)
                    }
                }
            }
        }

        // Random events
        let randomEvent = Int.random(in: 0...20)
        if randomEvent < 2 {
            // Weather event
            showGameMessage("天气不错！作物生长加速")
            for row in 0..<gridRows {
                for col in 0..<gridCols {
                    if case .planted(let crop, let progress) = plots[row][col].state {
                        let newProgress = min(100, progress + 20)
                        plots[row][col].state = .planted(crop, newProgress)
                    }
                }
            }
        } else if randomEvent < 4 {
            showGameMessage("害虫来袭！部分作物枯萎")
            // Random wilt some crops
            for _ in 0..<2 {
                let row = Int.random(in: 0..<gridRows)
                let col = Int.random(in: 0..<gridCols)
                if case .planted = plots[row][col].state {
                    plots[row][col].state = .wilted
                }
            }
        }
    }

    func plant(at row: Int, col: Int) {
        guard row >= 0 && row < gridRows && col >= 0 && col < gridCols else { return }
        guard case .empty = plots[row][col].state else {
            showGameMessage("这里已经有作物了")
            return
        }

        guard money >= selectedCrop.seedCost else {
            showGameMessage("资金不足，需要 \(selectedCrop.seedCost) 元")
            return
        }

        money -= selectedCrop.seedCost
        plots[row][col].state = .planted(selectedCrop, 0)
        showGameMessage("种植了 \(selectedCrop.rawValue)")
    }

    func harvest(at row: Int, col: Int) {
        guard row >= 0 && row < gridRows && col >= 0 && col < gridCols else { return }

        switch plots[row][col].state {
        case .ready(let crop):
            money += crop.harvestValue
            plots[row][col].state = .empty

            // Add to inventory
            inventory[crop, default: 0] += 1
            showGameMessage("收获 \(crop.rawValue)! +\(crop.harvestValue) 元")

        case .wilted:
            plots[row][col].state = .empty
            showGameMessage("清除了枯萎的作物")

        case .planted:
            showGameMessage("还没成熟呢")

        case .empty:
            showGameMessage("这里没有作物")
        }
    }

    func water(at row: Int, col: Int) {
        guard row >= 0 && row < gridRows && col >= 0 && col < gridCols else { return }

        guard case .planted(let crop, let progress) = plots[row][col].state else {
            showGameMessage("这里没有作物")
            return
        }

        let waterCost = 5
        guard money >= waterCost else {
            showGameMessage("浇水需要 \(waterCost) 元")
            return
        }

        money -= waterCost
        let newProgress = min(100, progress + 30)
        if newProgress >= 100 {
            plots[row][col].state = .ready(crop)
        } else {
            plots[row][col].state = .planted(crop, newProgress)
        }
        showGameMessage("浇水成功！作物生长加速")
    }

    func selectCrop(_ crop: CropType) {
        selectedCrop = crop
    }

    func showGameMessage(_ msg: String) {
        message = msg
        showMessage = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.showMessage = false
        }
    }

    func getTotalHarvests() -> Int {
        return inventory.values.reduce(0, +)
    }

    deinit {
        timer?.invalidate()
    }
}
