//
//  RestaurantViewModel.swift
//  MyFirstApp
//
//  Restaurant Management Game ViewModel
//

import SwiftUI
import Combine

enum DishType: String, CaseIterable {
    case noodles = "拉面"
    case rice = "炒饭"
    case dumplings = "饺子"
    case burger = "汉堡"
    case pizza = "披萨"
    case sushi = "寿司"

    var icon: String {
        switch self {
        case .noodles: return "takeoutbag.and.cup.and.straw.fill"
        case .rice: return "bowl.rice.fill"
        case .dumplings: return "fork.knife"
        case .burger: return "hamburger"
        case .pizza: return "circle.hexagongrid.fill"
        case .sushi: return "fish.fill"
        }
    }

    var price: Int {
        switch self {
        case .noodles: return 15
        case .rice: return 20
        case .dumplings: return 25
        case .burger: return 30
        case .pizza: return 40
        case .sushi: return 50
        }
    }

    var cookTime: Int {
        switch self {
        case .noodles: return 3
        case .rice: return 4
        case .dumplings: return 5
        case .burger: return 6
        case .pizza: return 8
        case .sushi: return 10
        }
    }

    var color: Color {
        switch self {
        case .noodles: return .orange
        case .rice: return .yellow
        case .dumplings: return .pink
        case .burger: return .brown
        case .pizza: return .red
        case .sushi: return .blue
        }
    }
}

struct Order: Identifiable {
    let id = UUID()
    let dish: DishType
    var remainingTime: Int
    var isReady: Bool = false
    var isDelivered: Bool = false
}

struct Chef: Identifiable {
    let id = UUID()
    var name: String
    var skill: Int
    var isBusy: Bool = false
    var currentDish: DishType?
    var progress: Int = 0
}

class RestaurantViewModel: ObservableObject {
    @Published var money: Int = 500
    @Published var reputation: Int = 50
    @Published var day: Int = 1
    @Published var customersServed: Int = 0
    @Published var orders: [Order] = []
    @Published var chefs: [Chef] = []
    @Published var gameStarted: Bool = false
    @Published var gameOver: Bool = false
    @Published var message: String = ""
    @Published var showMessage: Bool = false

    private var gameTimer: Timer?
    private var orderTimer: Timer?

    init() {
        initializeChefs()
    }

    func initializeChefs() {
        chefs = [
            Chef(name: "张厨师", skill: 80),
            Chef(name: "李厨师", skill: 70),
            Chef(name: "王厨师", skill: 60)
        ]
    }

    func startGame() {
        gameStarted = true
        gameOver = false
        money = 500
        reputation = 50
        day = 1
        customersServed = 0
        orders = []
        initializeChefs()

        startTimers()
    }

    func startTimers() {
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateGame()
        }

        orderTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] _ in
            self?.generateOrder()
        }
    }

    func stopTimers() {
        gameTimer?.invalidate()
        orderTimer?.invalidate()
    }

    func updateGame() {
        // Update order timers
        for i in orders.indices where !orders[i].isDelivered {
            if !orders[i].isReady {
                orders[i].remainingTime -= 1
                if orders[i].remainingTime <= 0 {
                    // Order failed
                    reputation = max(0, reputation - 5)
                    showGameMessage("订单超时！顾客不满意")
                    orders.remove(at: i)
                    break
                }
            }
        }

        // Update chef progress
        for i in chefs.indices where chefs[i].isBusy {
            if let dish = chefs[i].currentDish {
                let speed = Double(chefs[i].skill) / 100.0
                chefs[i].progress += Int(10 * speed)

                if chefs[i].progress >= dish.cookTime * 10 {
                    // Dish is ready
                    chefs[i].isBusy = false
                    chefs[i].progress = 0

                    // Find and complete the order
                    if let orderIndex = orders.firstIndex(where: { $0.dish == dish && !$0.isReady && $0.remainingTime > 0 }) {
                        orders[orderIndex].isReady = true
                        showGameMessage("\(dish.rawValue) 已做好！")
                    }

                    chefs[i].currentDish = nil
                }
            }
        }

        // Check game over
        if reputation <= 0 {
            gameOver = true
            stopTimers()
        }

        // Day progression
        if customersServed > 0 && customersServed % 10 == 0 {
            day += 1
        }
    }

    func generateOrder() {
        guard orders.count < 5 else { return }

        let dish = DishType.allCases.randomElement()!
        let timeLimit = dish.cookTime * 3

        let order = Order(dish: dish, remainingTime: timeLimit)
        orders.append(order)
    }

    func assignChef(to order: Order) {
        guard let orderIndex = orders.firstIndex(where: { $0.id == order.id }) else { return }
        guard !orders[orderIndex].isReady else { return }

        // Find available chef
        if let chefIndex = chefs.firstIndex(where: { !$0.isBusy }) {
            chefs[chefIndex].isBusy = true
            chefs[chefIndex].currentDish = orders[orderIndex].dish
            chefs[chefIndex].progress = 0

            showGameMessage("开始烹饪 \(orders[orderIndex].dish.rawValue)")
        } else {
            showGameMessage("没有空闲的厨师！")
        }
    }

    func deliverOrder(_ order: Order) {
        guard let orderIndex = orders.firstIndex(where: { $0.id == order.id }) else { return }
        guard orders[orderIndex].isReady else {
            showGameMessage("订单还未完成！")
            return
        }

        let dish = orders[orderIndex].dish
        let tip = Int(Double(dish.price) * Double(reputation) / 200.0)
        money += dish.price + tip
        reputation = min(100, reputation + 2)
        customersServed += 1

        orders.remove(at: orderIndex)

        showGameMessage("订单完成！获得 \(dish.price + tip) 元")
    }

    func dismissOrder(_ order: Order) {
        guard let orderIndex = orders.firstIndex(where: { $0.id == order.id }) else { return }
        reputation = max(0, reputation - 3)
        orders.remove(at: orderIndex)
    }

    func hireChef() {
        let cost = 300
        guard money >= cost else {
            showGameMessage("资金不足，需要 \(cost) 元")
            return
        }

        guard chefs.count < 5 else {
            showGameMessage("厨师人数已达上限")
            return
        }

        money -= cost
        let names = ["赵厨师", "刘厨师", "陈厨师", "杨厨师", "周厨师"]
        let newChef = Chef(name: names[chefs.count], skill: Int.random(in: 50...90))
        chefs.append(newChef)

        showGameMessage("新厨师 \(newChef.name) 加入！")
    }

    func trainChef() {
        let cost = 100
        guard money >= cost else {
            showGameMessage("培训需要 \(cost) 元")
            return
        }

        if let index = chefs.firstIndex(where: { $0.skill < 100 }) {
            money -= cost
            chefs[index].skill = min(100, chefs[index].skill + 10)
            showGameMessage("\(chefs[index].name) 技能提升！")
        }
    }

    func upgradeKitchen() {
        let cost = 500
        guard money >= cost else {
            showGameMessage("升级厨房需要 \(cost) 元")
            return
        }

        money -= cost
        for i in chefs.indices {
            chefs[i].skill = min(100, chefs[i].skill + 5)
        }

        showGameMessage("厨房升级，烹饪速度提升！")
    }

    func showGameMessage(_ msg: String) {
        message = msg
        showMessage = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.showMessage = false
        }
    }

    deinit {
        stopTimers()
    }
}
