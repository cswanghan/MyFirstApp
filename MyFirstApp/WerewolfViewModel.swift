//
//  WerewolfViewModel.swift
//  MyFirstApp
//
//  ViewModel for Werewolf Game
//

import SwiftUI
import Combine

enum PlayerRole: String, CaseIterable {
    case villager = "村民"
    case werewolf = "狼人"
    case witch = "女巫"
    case prophet = "预言家"
    case hunter = "猎人"
    case guardian = "守卫"

    var roleDescription: String {
        switch self {
        case .werewolf: return "每晚可以杀害一名玩家"
        case .villager: return "白天投票找出狼人"
        case .witch: return "拥有解药和毒药"
        case .prophet: return "每晚可以查验一名玩家身份"
        case .hunter: return "被淘汰时可以带走一名玩家"
        case .guardian: return "每晚可以保护一名玩家"
        }
    }

    var icon: String {
        switch self {
        case .werewolf: return "moon.stars.fill"
        case .villager: return "person.fill"
        case .witch: return "wand.and.stars"
        case .prophet: return "eye.fill"
        case .hunter: return "scope"
        case .guardian: return "shield.fill"
        }
    }
}

struct WerewolfPlayer: Identifiable {
    let id = UUID()
    let name: String
    let role: PlayerRole
    var isAlive = true
    var isRevealed = false
    var voteCount = 0
    var hasVoted = false

    var icon: String {
        switch role {
        case .werewolf: return "moon.stars.fill"
        case .villager: return "person.fill"
        case .witch: return "wand.and.stars"
        case .prophet: return "eye.fill"
        case .hunter: return "scope"
        case .guardian: return "shield.fill"
        }
    }

    var roleDescription: String {
        switch role {
        case .werewolf: return "每晚可击杀一名玩家"
        case .villager: return "没有特殊能力"
        case .witch: return "可用毒药和解药"
        case .prophet: return "每晚可查验一名玩家身份"
        case .hunter: return "被杀后可开枪带走一人"
        case .guardian: return "每晚可保护一名玩家"
        }
    }
}

enum WerewolfPhase {
    case setup
    case night
    case werewolfAction
    case prophetAction
    case witchAction
    case guardianAction
    case day
    case discussion
    case voting
    case elimination
    case gameOver
}

class WerewolfViewModel: ObservableObject {
    @Published var players: [WerewolfPlayer] = []
    @Published var currentPhase: WerewolfPhase = .setup
    @Published var message: String = "游戏准备中..."
    @Published var showRoleReveal = false
    @Published var currentPlayerIndex = 0
    @Published var showGameOver = false
    @Published var winner: String = ""
    @Published var eliminatedPlayerIndex: Int?
    @Published var lastAction: String = ""
    @Published var showInfo = false

    // Player's own role
    @Published var playerRole: PlayerRole = .villager

    // Game state
    private var nightCount = 1

    init() {
        startNewGame()
    }

    func startNewGame() {
        players = []
        currentPhase = .setup
        nightCount = 1
        eliminatedPlayerIndex = nil
        showGameOver = false

        // Create players
        let playerNames = ["玩家", "狼人1", "狼人2", "村民1", "村民2", "女巫", "预言家", "守卫"]
        let roles: [PlayerRole] = [.villager, .werewolf, .werewolf, .villager, .villager, .witch, .prophet, .guardian]

        for i in 0..<playerNames.count {
            players.append(WerewolfPlayer(name: playerNames[i], role: roles[i]))
        }

        // Assign role to player (first player)
        playerRole = roles[0]

        // Shuffle roles
        var allRoles = roles
        allRoles.shuffle()
        for i in 0..<players.count {
            players[i] = WerewolfPlayer(name: playerNames[i], role: allRoles[i])
        }

        // Update player's assigned role
        playerRole = players[0].role
        players[0].isRevealed = true

        currentPhase = .day
        message = "第1天 - 天亮请睁眼"
    }

    func startNight() {
        currentPhase = .night
        message = "第\(nightCount)夜 - 天黑请闭眼"

        // Reset votes
        for i in 0..<players.count {
            players[i].hasVoted = false
            players[i].voteCount = 0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.werewolfPhase()
        }
    }

    func werewolfPhase() {
        currentPhase = .werewolfAction
        message = "狼人请睁眼，击杀一名玩家"

        // Auto-select a target for AI
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }

            // Find alive players who are not werewolves
            let aliveNonWolf = self.players.enumerated().filter { $0.element.isAlive && $0.element.role != .werewolf }
            if let target = aliveNonWolf.randomElement() {
                self.lastAction = "\(self.players[target.offset].name) 被击杀"
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                self?.prophetPhase()
            }
        }
    }

    func prophetPhase() {
        currentPhase = .prophetAction
        message = "预言家请睁眼，查验一名玩家身份"

        // Auto-resolve for AI
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }

            let alivePlayers = self.players.enumerated().filter { $0.element.isAlive && $0.offset != 0 }
            if let target = alivePlayers.randomElement() {
                let isWerewolf = target.element.role == .werewolf
                self.lastAction = "预言家查验: \(target.element.name) 是\(isWerewolf ? "狼人" : "好人")"
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                self?.witchPhase()
            }
        }
    }

    func witchPhase() {
        currentPhase = .witchAction
        message = "女巫请睁眼"

        // Auto-resolve for AI
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            self.lastAction = "女巫选择不使用技能"

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                self?.guardianPhase()
            }
        }
    }

    func guardianPhase() {
        currentPhase = .guardianAction
        message = "守卫请睁眼"

        // Auto-resolve for AI
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            self.lastAction = "守卫选择不保护"

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                self?.dayPhase()
            }
        }
    }

    func dayPhase() {
        currentPhase = .day
        nightCount += 1
        message = "第\(nightCount - 1)夜结束 - \(lastAction)"
        lastAction = ""
    }

    func startDiscussion() {
        currentPhase = .discussion
        message = "白天讨论时间"
    }

    func startVoting() {
        currentPhase = .voting
        message = "投票时间 - 选择要放逐的玩家"
    }

    func vote(for playerIndex: Int) {
        guard currentPhase == .voting else { return }
        guard players[playerIndex].isAlive else { return }

        players[playerIndex].voteCount += 1
        players[0].hasVoted = true

        message = "你投票给 \(players[playerIndex].name)"

        // AI voting
        for i in 1..<players.count {
            if players[i].isAlive && !players[i].hasVoted {
                // Simple AI: random vote
                let alivePlayers = players.enumerated().filter { $0.element.isAlive }
                if let target = alivePlayers.randomElement() {
                    players[target.offset].voteCount += 1
                    players[i].hasVoted = true
                }
            }
        }

        // Count votes
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.eliminationPhase()
        }
    }

    func eliminationPhase() {
        currentPhase = .elimination

        // Find player with most votes
        let alivePlayers = players.enumerated().filter { $0.element.isAlive }
        var maxVotes = 0
        var playerToEliminate: Int?

        for (index, player) in alivePlayers {
            if player.voteCount > maxVotes {
                maxVotes = player.voteCount
                playerToEliminate = index
            }
        }

        // Check for tie
        let tiedPlayers = alivePlayers.filter { $0.element.voteCount == maxVotes }
        if tiedPlayers.count > 1 {
            message = "平票，无人出局"
            checkWinCondition()
            return
        }

        if let targetIndex = playerToEliminate {
            players[targetIndex].isAlive = false
            players[targetIndex].isRevealed = true
            eliminatedPlayerIndex = targetIndex
            message = "\(players[targetIndex].name) 被投票出局，身份是 \(players[targetIndex].role.rawValue)"
        }

        checkWinCondition()
    }

    func checkWinCondition() {
        let aliveWerewolves = players.filter { $0.isAlive && $0.role == .werewolf }
        let aliveVillagers = players.filter { $0.isAlive && $0.role != .werewolf }

        if aliveWerewolves.isEmpty {
            showGameOver = true
            winner = "好人胜利！狼人全部出局"
            currentPhase = .gameOver
        } else if aliveWerewolves.count >= aliveVillagers.count {
            showGameOver = true
            winner = "狼人胜利！好人无法对抗"
            currentPhase = .gameOver
        } else {
            // Continue game
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                self?.startNight()
            }
        }
    }

    func restart() {
        startNewGame()
    }
}
