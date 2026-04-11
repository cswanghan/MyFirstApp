//
//  ThreeKingdomsCardViewModel.swift
//  MyFirstApp
//
//  ViewModel for Three Kingdoms Card Game
//

import SwiftUI
import Combine

enum CardSuit: String, CaseIterable {
    case spade = "♠"
    case heart = "♥"
    case club = "♣"
    case diamond = "♦"
}

enum CardRank: Int, CaseIterable {
    case A = 1, two = 2, three = 3, four = 4, five = 5, six = 6, seven = 7, eight = 8, nine = 9, ten = 10, J = 11, Q = 12, K = 13
}

struct Card: Identifiable, Equatable {
    let id = UUID()
    let suit: CardSuit
    let rank: CardRank
    var isFaceUp = false

    var color: Color {
        switch suit {
        case .heart, .diamond:
            return .red
        case .spade, .club:
            return .black
        }
    }

    var displayName: String {
        let rankName: String
        switch rank {
        case .A: rankName = "A"
        case .two: rankName = "2"
        case .three: rankName = "3"
        case .four: rankName = "4"
        case .five: rankName = "5"
        case .six: rankName = "6"
        case .seven: rankName = "7"
        case .eight: rankName = "8"
        case .nine: rankName = "9"
        case .ten: rankName = "10"
        case .J: rankName = "J"
        case .Q: rankName = "Q"
        case .K: rankName = "K"
        }
        return "\(rankName)\(suit.rawValue)"
    }
}

enum GamePhase {
    case playerTurn
    case drawPhase
    case playPhase
    case opponentTurn
    case gameOver
}

class ThreeKingdomsCardViewModel: ObservableObject {
    @Published var playerHand: [Card] = []
    @Published var opponentHand: [Card] = []
    @Published var playerDeck: [Card] = []
    @Published var opponentDeck: [Card] = []
    @Published var playerPlayedCards: [Card] = []
    @Published var opponentPlayedCards: [Card] = []
    @Published var selectedCardIndex: Int?
    @Published var playerScore: Int = 0
    @Published var opponentScore: Int = 0
    @Published var currentPhase: GamePhase = .drawPhase
    @Published var message: String = "开始游戏"
    @Published var showGameOver = false
    @Published var winner: String = ""
    @Published var playerHealth: Int = 3
    @Published var opponentHealth: Int = 3

    init() {
        startNewGame()
    }

    func startNewGame() {
        playerHand = []
        opponentHand = []
        playerDeck = createDeck()
        opponentDeck = createDeck()
        playerPlayedCards = []
        opponentPlayedCards = []
        playerScore = 0
        opponentScore = 0
        playerHealth = 3
        opponentHealth = 3
        selectedCardIndex = nil
        showGameOver = false
        winner = ""

        // Shuffle and deal initial hands
        playerDeck.shuffle()
        opponentDeck.shuffle()

        for _ in 0..<5 {
            if let card = playerDeck.popLast() {
                var newCard = card
                newCard.isFaceUp = true
                playerHand.append(newCard)
            }
            if let card = opponentDeck.popLast() {
                var newCard = card
                newCard.isFaceUp = false
                opponentHand.append(newCard)
            }
        }

        currentPhase = .drawPhase
        message = "你的回合 - 摸牌"
    }

    func createDeck() -> [Card] {
        var deck: [Card] = []
        for suit in CardSuit.allCases {
            for rank in CardRank.allCases {
                deck.append(Card(suit: suit, rank: rank))
            }
        }
        return deck
    }

    func drawCard() {
        guard currentPhase == .drawPhase else { return }

        if let card = playerDeck.popLast() {
            var newCard = card
            newCard.isFaceUp = true
            playerHand.append(newCard)
            message = "摸到 \(card.displayName) - 出牌"
            currentPhase = .playPhase
        } else {
            message = "牌堆已空，进入结算"
            endRound()
        }
    }

    func playCard(at index: Int) {
        guard currentPhase == .playPhase else { return }
        guard index < playerHand.count else { return }

        let card = playerHand[index]
        playerHand.remove(at: index)
        playerPlayedCards.append(card)
        selectedCardIndex = nil

        message = "你打出了 \(card.displayName)"

        // Resolve card effect
        resolveCardEffect(card, forPlayer: true)

        // Opponent turn
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            self?.opponentTurn()
        }
    }

    func selectCard(at index: Int) {
        guard currentPhase == .playPhase else { return }
        selectedCardIndex = index
    }

    func opponentTurn() {
        guard currentPhase == .opponentTurn || currentPhase == .playPhase else { return }

        currentPhase = .opponentTurn

        // Opponent draws
        if let card = opponentDeck.popLast() {
            var newCard = card
            newCard.isFaceUp = true
            opponentHand.append(newCard)
        }

        // Opponent plays a card
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }

            if !self.opponentHand.isEmpty {
                let playIndex = Int.random(in: 0..<self.opponentHand.count)
                let card = self.opponentHand[playIndex]
                self.opponentHand.remove(at: playIndex)
                self.opponentPlayedCards.append(card)

                self.message = "对手打出了 \(card.displayName)"
                self.resolveCardEffect(card, forPlayer: false)
            }

            // End round after opponent plays
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.endRound()
            }
        }
    }

    func resolveCardEffect(_ card: Card, forPlayer: Bool) {
        let value = card.rank.rawValue

        if forPlayer {
            // Player's card effect
            if value >= 10 {
                // Damage opponent
                opponentHealth -= 1
                message = "你打出了 \(card.displayName)，造成1点伤害！"
            } else if value <= 5 {
                // Draw more cards
                if let extraCard = playerDeck.popLast() {
                    var newCard = extraCard
                    newCard.isFaceUp = true
                    playerHand.append(newCard)
                }
                message = "你打出了 \(card.displayName)，额外摸一张牌"
            } else {
                message = "你打出了 \(card.displayName)"
            }
        } else {
            // Opponent's card effect
            if value >= 10 {
                playerHealth -= 1
                message = "对手打出了 \(card.displayName)，受到1点伤害！"
            } else if value <= 5 {
                if let extraCard = opponentDeck.popLast() {
                    var newCard = extraCard
                    newCard.isFaceUp = true
                    opponentHand.append(newCard)
                }
                message = "对手打出了 \(card.displayName)"
            } else {
                message = "对手打出了 \(card.displayName)"
            }
        }

        checkGameOver()
    }

    func endRound() {
        // Update scores
        if let playerCard = playerPlayedCards.last {
            playerScore += playerCard.rank.rawValue
        }
        if let opponentCard = opponentPlayedCards.last {
            opponentScore += opponentCard.rank.rawValue
        }

        // Clear played cards
        playerPlayedCards.removeAll()
        opponentPlayedCards.removeAll()

        // Check if game is over
        if playerHealth <= 0 || opponentHealth <= 0 {
            checkGameOver()
            return
        }

        // Continue to next round
        currentPhase = .drawPhase
        message = "你的回合 - 摸牌"
    }

    func checkGameOver() {
        if playerHealth <= 0 || opponentHealth <= 0 || playerDeck.isEmpty || opponentDeck.isEmpty {
            showGameOver = true
            if playerHealth > opponentHealth {
                winner = "你赢了！"
            } else if opponentHealth > playerHealth {
                winner = "对手赢了！"
            } else {
                winner = "平局！"
            }
            currentPhase = .gameOver
        }
    }

    func restart() {
        startNewGame()
    }
}
