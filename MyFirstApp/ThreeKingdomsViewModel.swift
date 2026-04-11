//
//  ThreeKingdomsViewModel.swift
//  MyFirstApp
//
//  Three Kingdoms Game ViewModel
//

import SwiftUI
import Combine

enum Kingdom: String, CaseIterable {
    case wei = "魏"
    case shu = "蜀"
    case wu = "吴"
    case neutral = "中立"
}

struct General: Identifiable {
    let id = UUID()
    let name: String
    let kingdom: Kingdom
    var power: Int
    var intelligence: Int
    var loyalty: Int
    var isGeneral: Bool
    var isRecruited: Bool = false
}

struct City: Identifiable {
    let id = UUID()
    let name: String
    var kingdom: Kingdom
    var population: Int
    var economy: Int
    var army: Int
    var defense: Int
    var isCapital: Bool = false
}

class ThreeKingdomsViewModel: ObservableObject {
    @Published var gold: Int = 1000
    @Published var turn: Int = 1
    @Published var selectedGeneral: General?
    @Published var selectedCity: City?
    @Published var gamePhase: GamePhase = .mainMenu
    @Published var message: String = "欢迎来到三国志世界！"
    @Published var showMessage: Bool = false

    @Published var cities: [City] = []
    @Published var generals: [General] = []
    @Published var recruitedGenerals: [General] = []

    enum GamePhase {
        case mainMenu
        case cityView
        case generalView
        case battle
        case gameOver
    }

    init() {
        setupGame()
    }

    func setupGame() {
        // Initialize cities
        cities = [
            City(name: "洛阳", kingdom: .wei, population: 50000, economy: 1000, army: 5000, defense: 100, isCapital: true),
            City(name: "许昌", kingdom: .wei, population: 30000, economy: 600, army: 3000, defense: 80),
            City(name: "成都", kingdom: .shu, population: 40000, economy: 700, army: 4000, defense: 90, isCapital: true),
            City(name: "建业", kingdom: .wu, population: 35000, economy: 800, army: 3500, defense: 85, isCapital: true),
            City(name: "长安", kingdom: .neutral, population: 20000, economy: 400, army: 1500, defense: 70),
            City(name: "荆州", kingdom: .neutral, population: 25000, economy: 500, army: 2000, defense: 75),
            City(name: "寿春", kingdom: .neutral, population: 15000, economy: 300, army: 1000, defense: 60),
            City(name: "汉中", kingdom: .neutral, population: 10000, economy: 200, army: 800, defense: 50)
        ]

        // Initialize generals
        generals = [
            General(name: "曹操", kingdom: .wei, power: 95, intelligence: 90, loyalty: 90, isGeneral: true),
            General(name: "司马懿", kingdom: .wei, power: 85, intelligence: 98, loyalty: 75, isGeneral: true),
            General(name: "张辽", kingdom: .wei, power: 92, intelligence: 80, loyalty: 85, isGeneral: true),
            General(name: "刘备", kingdom: .shu, power: 88, intelligence: 90, loyalty: 98, isGeneral: true),
            General(name: "诸葛亮", kingdom: .shu, power: 70, intelligence: 100, loyalty: 95, isGeneral: true),
            General(name: "关羽", kingdom: .shu, power: 98, intelligence: 75, loyalty: 95, isGeneral: true),
            General(name: "孙权", kingdom: .wu, power: 85, intelligence: 88, loyalty: 90, isGeneral: true),
            General(name: "周瑜", kingdom: .wu, power: 90, intelligence: 92, loyalty: 85, isGeneral: true),
            General(name: "陆逊", kingdom: .wu, power: 88, intelligence: 90, loyalty: 80, isGeneral: true),
            General(name: "吕布", kingdom: .neutral, power: 100, intelligence: 60, loyalty: 50, isGeneral: true),
            General(name: "貂蝉", kingdom: .neutral, power: 30, intelligence: 85, loyalty: 70, isGeneral: true),
            General(name: "袁绍", kingdom: .neutral, power: 75, intelligence: 70, loyalty: 60, isGeneral: true)
        ]

        recruitedGenerals = []
        gold = 1000
        turn = 1
    }

    func nextTurn() {
        turn += 1

        // Collect taxes from owned cities
        for i in cities.indices where cities[i].kingdom == .wei || cities[i].kingdom == .shu || cities[i].kingdom == .wu {
            gold += cities[i].economy / 10
        }

        // Random events
        let randomEvent = Int.random(in: 0...10)
        if randomEvent < 2 {
            let goldGain = Int.random(in: 100...300)
            gold += goldGain
            showMessage("商业繁荣！获得 \(goldGain) 金币")
        } else if randomEvent < 4 {
            showMessage("有贤才来投奔你！")
            recruitRandomGeneral()
        }
    }

    func selectCity(_ city: City) {
        selectedCity = city
        gamePhase = .cityView
    }

    func recruitGeneral(_ general: General) {
        let cost = (general.power + general.intelligence) * 10
        if gold >= cost && !general.isRecruited {
            gold -= cost
            if let index = generals.firstIndex(where: { $0.name == general.name }) {
                generals[index].isRecruited = true
                recruitedGenerals.append(generals[index])
            }
            showMessage("成功招募 \(general.name)！")
        } else if gold < cost {
            showMessage("金币不足，需要 \(cost) 金币")
        }
    }

    func recruitRandomGeneral() {
        let availableGenerals = generals.filter { $0.kingdom == .neutral && !$0.isRecruited }
        if let general = availableGenerals.randomElement() {
            recruitGeneral(general)
        }
    }

    func attackCity(_ targetCity: City) {
        guard let city = selectedCity else { return }
        guard city.kingdom == .wei || city.kingdom == .shu || city.kingdom == .wu else {
            showMessage("请先选择一座已占领的城市")
            return
        }

        let attackPower = recruitedGenerals.reduce(0) { $0 + $1.power }
        let defensePower = targetCity.defense + targetCity.army / 10

        if attackPower > defensePower {
            if let index = cities.firstIndex(where: { $0.name == targetCity.name }) {
                cities[index].kingdom = city.kingdom
                cities[index].army = attackPower
                cities[index].defense = defensePower + 10
                showMessage("战斗胜利！成功占领 \(targetCity.name)！")
            }
        } else {
            showMessage("进攻失败！兵力不足")
        }

        gamePhase = .mainMenu
    }

    func developCity() {
        guard let city = selectedCity else { return }
        guard city.kingdom == .wei || city.kingdom == .shu || city.kingdom == .wu else {
            showMessage("只能发展已占领的城市")
            return
        }

        let cost = 200
        if gold >= cost {
            gold -= cost
            if let index = cities.firstIndex(where: { $0.name == city.name }) {
                cities[index].economy += 100
                cities[index].population += 1000
                cities[index].defense += 5
            }
            showMessage("\(city.name) 发展成功！")
        } else {
            showMessage("金币不足，需要 \(cost) 金币")
        }
    }

    func recruitSoldiers() {
        guard let city = selectedCity else { return }
        guard city.kingdom == .wei || city.kingdom == .shu || city.kingdom == .wu else {
            showMessage("只能在你占领的城市征兵")
            return
        }

        let cost = 100
        if gold >= cost {
            gold -= cost
            if let index = cities.firstIndex(where: { $0.name == city.name }) {
                cities[index].army += 500
            }
            showMessage("征兵成功！")
        } else {
            showMessage("金币不足，需要 \(cost) 金币")
        }
    }

    func getPlayerKingdom() -> Kingdom {
        return .wei // Player is Wei
    }

    func getOwnedCities() -> [City] {
        return cities.filter { $0.kingdom == getPlayerKingdom() }
    }

    func getEnemyCities() -> [City] {
        let playerKingdom = getPlayerKingdom()
        return cities.filter { $0.kingdom != playerKingdom && $0.kingdom != .neutral }
    }

    func showMessage(_ msg: String) {
        message = msg
        showMessage = true
    }
}
