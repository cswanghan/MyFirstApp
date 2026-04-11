//
//  HotelViewModel.swift
//  MyFirstApp
//
//  Hotel Management Game ViewModel
//

import SwiftUI
import Combine

enum RoomType: String, CaseIterable {
    case standard = "标准间"
    case deluxe = "豪华间"
    case suite = "套房"
    case presidential = "总统套房"

    var icon: String {
        switch self {
        case .standard: return "bed.double"
        case .deluxe: return "bed.double.fill"
        case .suite: return "star.fill"
        case .presidential: return "crown.fill"
        }
    }

    var price: Int {
        switch self {
        case .standard: return 100
        case .deluxe: return 200
        case .suite: return 400
        case .presidential: return 1000
        }
    }

    var level: Int {
        switch self {
        case .standard: return 1
        case .deluxe: return 2
        case .suite: return 3
        case .presidential: return 4
        }
    }

    var color: Color {
        switch self {
        case .standard: return .blue
        case .deluxe: return .green
        case .suite: return .orange
        case .presidential: return .purple
        }
    }
}

struct Room: Identifiable {
    let id = UUID()
    let type: RoomType
    var isOccupied: Bool = false
    var guestName: String = ""
    var daysRemaining: Int = 0
    var cleanliness: Int = 100
}

class HotelViewModel: ObservableObject {
    @Published var money: Int = 2000
    @Published var reputation: Int = 50
    @Published var day: Int = 1
    @Published var guestsServed: Int = 0
    @Published var rooms: [Room] = []
    @Published var gameStarted: Bool = false
    @Published var gameOver: Bool = false
    @Published var selectedTab: Int = 0
    @Published var message: String = ""
    @Published var showMessage: Bool = false

    private var gameTimer: Timer?

    init() {
        initializeRooms()
    }

    func initializeRooms() {
        rooms = [
            Room(type: .standard),
            Room(type: .standard),
            Room(type: .standard),
            Room(type: .deluxe),
            Room(type: .deluxe),
            Room(type: .suite),
            Room(type: .presidential)
        ]
    }

    func startGame() {
        gameStarted = true
        gameOver = false
        money = 2000
        reputation = 50
        day = 1
        guestsServed = 0
        initializeRooms()

        startTimer()
    }

    func startTimer() {
        gameTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.updateGame()
        }
    }

    func stopTimer() {
        gameTimer?.invalidate()
    }

    func updateGame() {
        day += 1

        // Process occupied rooms
        for i in rooms.indices where rooms[i].isOccupied {
            rooms[i].daysRemaining -= 1
            rooms[i].cleanliness = max(0, rooms[i].cleanliness - 5)

            if rooms[i].daysRemaining <= 0 {
                // Guest checks out
                let payment = rooms[i].type.price * 3
                let tip = Int(Double(payment) * Double(reputation) / 200.0)
                money += payment + tip
                guestsServed += 1

                reputation = min(100, reputation + 2)

                rooms[i].isOccupied = false
                rooms[i].guestName = ""
                rooms[i].daysRemaining = 0

                showGameMessage("客人退房，获得 \(payment + tip) 元")
            }
        }

        // Check for new guests
        let availableRooms = rooms.filter { !$0.isOccupied && $0.cleanliness > 30 }
        if !availableRooms.isEmpty {
            // Random chance of new guest
            if Int.random(in: 0...2) == 0 {
                let guestTypes: [RoomType] = [.standard, .standard, .standard, .deluxe, .deluxe, .suite, .presidential]
                let roomType = guestTypes.randomElement()!

                if let roomIndex = rooms.firstIndex(where: { $0.type == roomType && !$0.isOccupied && $0.cleanliness > 30 }) {
                    let names = ["张三", "李四", "王五", "赵六", "孙七", "周八", "吴九", "郑十"]
                    let stayDays = Int.random(in: 1...3)

                    rooms[roomIndex].isOccupied = true
                    rooms[roomIndex].guestName = names.randomElement()!
                    rooms[roomIndex].daysRemaining = stayDays

                    showGameMessage("\(rooms[roomIndex].guestName) 入住 \(roomType.rawValue)")
                }
            }
        }

        // Decrease reputation for dirty rooms
        let dirtyRooms = rooms.filter { $0.cleanliness < 50 && !$0.isOccupied }
        if !dirtyRooms.isEmpty {
            reputation = max(0, reputation - dirtyRooms.count)
        }

        // Daily expenses
        let expenses = rooms.count * 10
        money -= expenses

        // Check game over
        if money < 0 {
            gameOver = true
            stopTimer()
        }
    }

    func cleanRoom(_ room: Room) {
        guard let index = rooms.firstIndex(where: { $0.id == room.id }) else { return }
        guard !room.isOccupied else {
            showGameMessage("房间有人住，无法打扫")
            return
        }

        let cost = 20
        guard money >= cost else {
            showGameMessage("资金不足，需要 \(cost) 元")
            return
        }

        money -= cost
        rooms[index].cleanliness = 100
        reputation = min(100, reputation + 3)

        showGameMessage("房间打扫干净！")
    }

    func upgradeRoom(_ room: Room) {
        guard let index = rooms.firstIndex(where: { $0.id == room.id }) else { return }
        guard !room.isOccupied else {
            showGameMessage("房间有人住，无法升级")
            return
        }

        let upgradeCosts: [RoomType: Int] = [
            .standard: 500,
            .deluxe: 800,
            .suite: 1200,
            .presidential: 2000
        ]

        let currentType = room.type
        let nextType: RoomType?

        switch currentType {
        case .standard: nextType = .deluxe
        case .deluxe: nextType = .suite
        case .suite: nextType = .presidential
        case .presidential: nextType = nil
        }

        guard let newType = nextType else {
            showGameMessage("已经是最高级别房间")
            return
        }

        let cost = upgradeCosts[newType] ?? 0

        guard money >= cost else {
            showGameMessage("升级需要 \(cost) 元")
            return
        }

        money -= cost
        rooms[index] = Room(type: newType)

        showGameMessage("房间升级为 \(newType.rawValue)！")
    }

    func buildNewRoom() {
        let cost = 800
        guard money >= cost else {
            showGameMessage("建新房间需要 \(cost) 元")
            return
        }

        guard rooms.count < 20 else {
            showGameMessage("房间数量已达上限")
            return
        }

        money -= cost
        rooms.append(Room(type: .standard))

        showGameMessage("新房间建好了！")
    }

    func advertise() {
        let cost = 100
        guard money >= cost else {
            showGameMessage("宣传需要 \(cost) 元")
            return
        }

        money -= cost
        reputation = min(100, reputation + 10)

        showGameMessage("广告宣传完成！声望提升")
    }

    func showGameMessage(_ msg: String) {
        message = msg
        showMessage = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.showMessage = false
        }
    }

    func getOccupancyRate() -> Double {
        let occupied = rooms.filter { $0.isOccupied }.count
        return Double(occupied) / Double(rooms.count) * 100
    }

    func getTotalIncome() -> Int {
        return rooms.filter { $0.isOccupied }.reduce(0) { $0 + $1.type.price }
    }

    deinit {
        stopTimer()
    }
}
