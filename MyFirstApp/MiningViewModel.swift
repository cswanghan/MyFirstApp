//
//  MiningViewModel.swift
//  MyFirstApp
//
//  Mining Game ViewModel
//

import SwiftUI
import Combine

enum OreType: String, CaseIterable {
    case coal = "煤"
    case iron = "铁"
    case gold = "金"
    case diamond = "钻石"
    case emerald = "翡翠"

    var icon: String {
        switch self {
        case .coal: return "circle.fill"
        case .iron: return "circle.grid.3x3.fill"
        case .gold: return "star.fill"
        case .diamond: return "diamond.fill"
        case .emerald: return "gem.fill"
        }
    }

    var color: Color {
        switch self {
        case .coal: return .gray
        case .iron: return Color.gray.opacity(0.7)
        case .gold: return .yellow
        case .diamond: return .cyan
        case .emerald: return .green
        }
    }

    var value: Int {
        switch self {
        case .coal: return 10
        case .iron: return 25
        case .gold: return 50
        case .diamond: return 100
        case .emerald: return 75
        }
    }
}

struct Ore: Identifiable {
    let id = UUID()
    let type: OreType
    var row: Int
    var col: Int
    var revealed: Bool = false
    var collected: Bool = false
}

class MiningViewModel: ObservableObject {
    @Published var money: Int = 100
    @Published var energy: Int = 100
    @Published var depth: Int = 0
    @Published var grid: [[Ore?]] = []
    @Published var selectedTool: ToolType = .pickaxe
    @Published var message: String = ""
    @Published var showMessage: Bool = false
    @Published var gameStarted: Bool = false
    @Published var isGameOver: Bool = false

    let gridRows = 8
    let gridCols = 8

    enum ToolType: String, CaseIterable {
        case pickaxe = "镐"
        case drill = "钻头"
        case dynamite = "炸药"

        var icon: String {
            switch self {
            case .pickaxe: return "hammer.fill"
            case .drill: return "arrow.down.circle.fill"
            case .dynamite: return "flame.fill"
            }
        }

        var cost: Int {
            switch self {
            case .pickaxe: return 0
            case .drill: return 10
            case .dynamite: return 20
            }
        }

        var energyCost: Int {
            switch self {
            case .pickaxe: return 5
            case .drill: return 15
            case .dynamite: return 30
            }
        }
    }

    init() {
        initializeGrid()
    }

    func initializeGrid() {
        grid = Array(repeating: Array(repeating: nil, count: gridCols), count: gridRows)
        generateOres()
    }

    func generateOres() {
        for row in 0..<gridRows {
            for col in 0..<gridCols {
                let random = Int.random(in: 0...100)
                var oreType: OreType?

                if random < 5 {
                    oreType = .diamond
                } else if random < 10 {
                    oreType = .emerald
                } else if random < 20 {
                    oreType = .gold
                } else if random < 35 {
                    oreType = .iron
                } else if random < 50 {
                    oreType = .coal
                }

                if let type = oreType {
                    grid[row][col] = Ore(type: type, row: row, col: col)
                }
            }
        }
    }

    func startGame() {
        gameStarted = true
        money = 100
        energy = 100
        depth = 0
        initializeGrid()
        isGameOver = false
    }

    func dig(at row: Int, col: Int) {
        guard gameStarted else { return }
        guard energy >= selectedTool.energyCost else {
            showGameMessage("体力不足!")
            return
        }

        // Check if there's ore at this position
        if let ore = grid[row][col], !ore.collected {
            energy -= selectedTool.energyCost
            var newOre = ore
            newOre.revealed = true

            // Collect the ore
            let value = ore.type.value * (selectedTool == .dynamite ? 2 : 1)
            money += value
            newOre.collected = true
            grid[row][col] = newOre

            showGameMessage("发现 \(ore.type.rawValue)! +\(value) 元")

            // Check for level completion
            checkLevelCompletion()
        } else {
            // Empty dig
            energy -= selectedTool.energyCost / 2
            if selectedTool == .dynamite {
                // Dynamite reveals and collects nearby ores
                revealNearbyOres(row: row, col: col)
            }
        }

        // Check game over
        if energy <= 0 {
            isGameOver = true
        }
    }

    func revealNearbyOres(row: Int, col: Int) {
        let directions = [(-1,-1), (-1,0), (-1,1), (0,-1), (0,1), (1,-1), (1,0), (1,1)]

        for (dr, dc) in directions {
            let newRow = row + dr
            let newCol = col + dc

            if newRow >= 0 && newRow < gridRows && newCol >= 0 && newCol < gridCols {
                if var ore = grid[newRow][newCol], !ore.revealed {
                    ore.revealed = true
                    let value = ore.type.value * 2
                    money += value
                    ore.collected = true
                    grid[newRow][newCol] = ore
                    showGameMessage("炸出 \(ore.type.rawValue)! +\(value) 元")
                }
            }
        }
    }

    func checkLevelCompletion() {
        let allCollected = grid.flatMap { $0 }.allSatisfy { ore in
            ore == nil || ore?.collected == true
        }

        if allCollected {
            depth += 1
            showGameMessage("恭喜通过 \(depth) 层!")
            generateOres()
        }
    }

    func selectTool(_ tool: ToolType) {
        selectedTool = tool
    }

    func buyEnergy() {
        let cost = 20
        if money >= cost {
            money -= cost
            energy = min(100, energy + 30)
            showGameMessage("购买体力 +30")
        } else {
            showGameMessage("资金不足，需要 \(cost) 元")
        }
    }

    func showGameMessage(_ msg: String) {
        message = msg
        showMessage = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.showMessage = false
        }
    }
}
