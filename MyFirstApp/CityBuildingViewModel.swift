//
//  CityBuildingViewModel.swift
//  MyFirstApp
//
//  City Building Game ViewModel
//

import SwiftUI
import Combine

enum BuildingType: String, CaseIterable {
    case house = "住宅"
    case shop = "商店"
    case factory = "工厂"
    case park = "公园"
    case school = "学校"
    case hospital = "医院"
    case stadium = "体育场"
    case museum = "博物馆"

    var icon: String {
        switch self {
        case .house: return "house.fill"
        case .shop: return "storefront.fill"
        case .factory: return "building.2.fill"
        case .park: return "leaf.fill"
        case .school: return "book.fill"
        case .hospital: return "cross.fill"
        case .stadium: return "sportscourt.fill"
        case .museum: return "building.columns.fill"
        }
    }

    var cost: Int {
        switch self {
        case .house: return 100
        case .shop: return 200
        case .factory: return 300
        case .park: return 150
        case .school: return 250
        case .hospital: return 400
        case .stadium: return 350
        case .museum: return 300
        }
    }

    var income: Int {
        switch self {
        case .house: return 5
        case .shop: return 15
        case .factory: return 25
        case .park: return 0
        case .school: return 0
        case .hospital: return 0
        case .stadium: return 10
        case .museum: return 8
        }
    }

    var population: Int {
        switch self {
        case .house: return 50
        case .shop: return 0
        case .factory: return 0
        case .park: return 0
        case .school: return 0
        case .hospital: return 0
        case .stadium: return 0
        case .museum: return 0
        }
    }

    var happiness: Int {
        switch self {
        case .house: return 0
        case .shop: return 5
        case .factory: return -5
        case .park: return 15
        case .school: return 10
        case .hospital: return 20
        case .stadium: return 15
        case .museum: return 10
        }
    }

    var color: Color {
        switch self {
        case .house: return .orange
        case .shop: return .yellow
        case .factory: return .gray
        case .park: return .green
        case .school: return .blue
        case .hospital: return .red
        case .stadium: return .purple
        case .museum: return .brown
        }
    }
}

struct Building: Identifiable {
    let id = UUID()
    let type: BuildingType
    var level: Int
    let x: Int
    let y: Int
}

class CityBuildingViewModel: ObservableObject {
    @Published var money: Int = 1000
    @Published var population: Int = 100
    @Published var happiness: Int = 50
    @Published var day: Int = 1
    @Published var buildings: [Building] = []
    @Published var selectedBuildingType: BuildingType?
    @Published var gameStarted: Bool = false
    @Published var gamePaused: Bool = false
    @Published var message: String = ""
    @Published var showMessage: Bool = false
    @Published var gridSize: Int = 5
    @Published var placedBuildings: [[Building?]] = []

    private var timer: Timer?
    private let dayDuration: TimeInterval = 3.0

    init() {
        initializeGrid()
    }

    func initializeGrid() {
        placedBuildings = Array(repeating: Array(repeating: nil, count: gridSize), count: gridSize)
    }

    func startGame() {
        gameStarted = true
        gamePaused = false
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

        // Calculate daily income
        let dailyIncome = buildings.reduce(0) { $0 + ($1.type.income * $1.level) }
        money += dailyIncome

        // Update population
        let populationChange = buildings.reduce(0) { $0 + ($1.type.population * $1.level) }
        population += populationChange

        // Update happiness
        var happinessChange = buildings.reduce(0) { $0 + ($1.type.happiness * $1.level) }
        happinessChange += population / 100  // More population = more happiness
        happiness = max(0, min(100, happiness + happinessChange))

        // Random events
        let randomEvent = Int.random(in: 0...20)
        if randomEvent < 2 {
            let bonus = Int.random(in: 100...300)
            money += bonus
            showGameMessage("税收增加！获得 \(bonus) 元")
        } else if randomEvent < 4 {
            showGameMessage("城市庆典！幸福度提升")
            happiness = min(100, happiness + 10)
        }

        checkGameState()
    }

    func placeBuilding(at x: Int, y: Int) {
        guard let type = selectedBuildingType else {
            showGameMessage("请先选择要建造的建筑")
            return
        }

        guard money >= type.cost else {
            showGameMessage("资金不足，需要 \(type.cost) 元")
            return
        }

        guard x >= 0 && x < gridSize && y >= 0 && y < gridSize else {
            return
        }

        guard placedBuildings[y][x] == nil else {
            showGameMessage("此位置已有建筑")
            return
        }

        money -= type.cost
        let building = Building(type: type, level: 1, x: x, y: y)
        buildings.append(building)
        placedBuildings[y][x] = building

        // Update stats immediately
        population += type.population
        happiness = max(0, min(100, happiness + type.happiness))

        showGameMessage("成功建造 \(type.rawValue)！")
    }

    func upgradeBuilding(at x: Int, y: Int) {
        guard x >= 0 && x < gridSize && y >= 0 && y < gridSize else { return }
        guard let building = placedBuildings[y][x] else { return }

        let upgradeCost = building.type.cost * building.level

        guard money >= upgradeCost else {
            showGameMessage("升级需要 \(upgradeCost) 元")
            return
        }

        money -= upgradeCost

        if let index = buildings.firstIndex(where: { $0.id == building.id }) {
            buildings[index].level += 1
            placedBuildings[y][x] = buildings[index]
        }

        population += building.type.population
        happiness = max(0, min(100, happiness + building.type.happiness))

        showGameMessage("\(building.type.rawValue) 升级到 \(building.level + 1) 级！")
    }

    func demolishBuilding(at x: Int, y: Int) {
        guard x >= 0 && x < gridSize && y >= 0 && y < gridSize else { return }
        guard let building = placedBuildings[y][x] else { return }

        let refund = building.type.cost * building.level / 2
        money += refund

        if let index = buildings.firstIndex(where: { $0.id == building.id }) {
            buildings.remove(at: index)
        }

        population -= building.type.population * building.level
        happiness = max(0, min(100, happiness - building.type.happiness * building.level))

        placedBuildings[y][x] = nil
        showGameMessage("拆除建筑，获得 \(refund) 元")
    }

    func selectBuildingType(_ type: BuildingType?) {
        selectedBuildingType = type
    }

    func showGameMessage(_ msg: String) {
        message = msg
        showMessage = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.showMessage = false
        }
    }

    func checkGameState() {
        if population >= 1000 && buildings.count >= 10 {
            showGameMessage("恭喜！你的城市已经发展起来了！")
        }
    }

    func getDailyIncome() -> Int {
        return buildings.reduce(0) { $0 + ($1.type.income * $1.level) }
    }

    deinit {
        timer?.invalidate()
    }
}
