//
//  SolitaireViewModel.swift
//  MyFirstApp
//
//  Solitaire (Klondike) Card Game ViewModel
//

import SwiftUI
import Combine

class SolitaireViewModel: ObservableObject {
    // Card suits
    enum Suit: String, CaseIterable {
        case hearts = "♥"
        case diamonds = "♦"
        case clubs = "♣"
        case spades = "♠"

        var color: Color {
            switch self {
            case .hearts, .diamonds: return .red
            case .clubs, .spades: return .black
            }
        }

        var isRed: Bool {
            return self == .hearts || self == .diamonds
        }
    }

    // Card model
    struct Card: Identifiable, Equatable {
        let id = UUID()
        let suit: Suit
        let rank: Int // 1-13 (A, 2-10, J, Q, K)
        var isFaceUp: Bool = false

        var displayRank: String {
            switch rank {
            case 1: return "A"
            case 11: return "J"
            case 12: return "Q"
            case 13: return "K"
            default: return "\(rank)"
            }
        }

        var displayColor: Color {
            return suit.color
        }

        static func == (lhs: Card, rhs: Card) -> Bool {
            return lhs.suit == rhs.suit && lhs.rank == rhs.rank
        }
    }

    // Game state
    @Published var stock: [Card] = []           // Draw pile
    @Published var waste: [Card] = []           // Discard pile
    @Published var foundations: [[Card]] = [[], [], [], []]  // 4 foundation piles
    @Published var tableau: [[Card]] = [[], [], [], [], [], [], []]  // 7 tableau piles

    @Published var score: Int = 0
    @Published var moves: Int = 0
    @Published var isGameWon: Bool = false

    // Selection state
    @Published var selectedCard: (pile: String, index: Int)? = nil

    init() {
        startNewGame()
    }

    func startNewGame() {
        // Create deck
        var deck: [Card] = []
        for suit in Suit.allCases {
            for rank in 1...13 {
                deck.append(Card(suit: suit, rank: rank))
            }
        }

        // Shuffle
        deck.shuffle()

        // Deal to tableau
        var newTableau: [[Card]] = [[], [], [], [], [], [], []]
        for i in 0..<7 {
            for j in 0...i {
                var card = deck.removeFirst()
                if j == i {
                    card.isFaceUp = true
                }
                newTableau[i].append(card)
            }
        }
        tableau = newTableau

        // Rest goes to stock
        stock = deck

        // Reset other piles
        waste = []
        foundations = [[], [], [], []]

        // Reset state
        score = 0
        moves = 0
        isGameWon = false
        selectedCard = nil
    }

    // Draw from stock
    func drawFromStock() {
        if stock.isEmpty {
            // Reset stock from waste
            stock = waste.reversed().map { card in
                var newCard = card
                newCard.isFaceUp = false
                return newCard
            }
            waste = []
            score = max(0, score - 50) // Penalty for recycling
        } else {
            var card = stock.removeFirst()
            card.isFaceUp = true
            waste.append(card)
        }
        moves += 1
    }

    // Move card to foundation
    func moveToFoundation(from pileType: String, pileIndex: Int, cardIndex: Int) {
        var card: Card

        switch pileType {
        case "waste":
            guard !waste.isEmpty else { return }
            card = waste.removeLast()
        case "tableau":
            guard cardIndex < tableau[pileIndex].count else { return }
            card = tableau[pileIndex].removeLast()
            // Flip next card if needed
            if !tableau[pileIndex].isEmpty {
                if let lastIndex = tableau[pileIndex].indices.last {
                    tableau[pileIndex][lastIndex].isFaceUp = true
                }
            }
        default:
            return
        }

        // Check if can place on foundation
        if let asciiValue = card.suit.rawValue.first?.asciiValue {
            let suitIndex = Int(asciiValue) % 4

            if foundations[suitIndex].isEmpty {
                if card.rank == 1 { // Ace
                    foundations[suitIndex].append(card)
                    score += 10
                }
            } else {
                let topCard = foundations[suitIndex].last!
                if card.suit == topCard.suit && card.rank == topCard.rank + 1 {
                    foundations[suitIndex].append(card)
                    score += 10
                }
            }
        }

        moves += 1
        checkWin()
    }

    // Move card within tableau
    func moveInTableau(from sourceIndex: Int, to destIndex: Int) {
        guard sourceIndex != destIndex else { return }
        guard !tableau[sourceIndex].isEmpty else { return }

        let sourcePile = tableau[sourceIndex]
        guard let cardIndex = sourcePile.firstIndex(where: { $0.isFaceUp }) else { return }

        let cardsToMove = Array(sourcePile[cardIndex...])
        let movingCard = cardsToMove.first!

        // Check if can place on destination
        if tableau[destIndex].isEmpty {
            if movingCard.rank == 13 { // King
                tableau[sourceIndex].removeSubrange(cardIndex...)
                tableau[destIndex].append(contentsOf: cardsToMove)
                score += 5
            }
        } else {
            let destCard = tableau[destIndex].last!
            if movingCard.suit.isRed != destCard.suit.isRed && movingCard.rank == destCard.rank - 1 {
                tableau[sourceIndex].removeSubrange(cardIndex...)
                tableau[destIndex].append(contentsOf: cardsToMove)
                score += 5
            }
        }

        // Flip next card if needed
        if !tableau[sourceIndex].isEmpty {
            if let lastIndex = tableau[sourceIndex].indices.last {
                tableau[sourceIndex][lastIndex].isFaceUp = true
            }
        }

        moves += 1
    }

    // Move card from waste to tableau
    func moveWasteToTableau(_ destIndex: Int) {
        guard !waste.isEmpty else { return }
        let card = waste.last!

        if tableau[destIndex].isEmpty {
            if card.rank == 13 { // King
                _ = waste.removeLast()
                tableau[destIndex].append(card)
                score += 5
            }
        } else {
            let destCard = tableau[destIndex].last!
            if card.suit.isRed != destCard.suit.isRed && card.rank == destCard.rank - 1 {
                _ = waste.removeLast()
                tableau[destIndex].append(card)
                score += 5
            }
        }

        moves += 1
    }

    // Auto move to foundation
    func autoMoveToFoundation() {
        // Try to move cards from tableau to foundation
        for i in 0..<7 {
            if let card = tableau[i].last, card.isFaceUp {
                if let asciiValue = card.suit.rawValue.first?.asciiValue {
                    let suitIndex = Int(asciiValue) % 4

                    if foundations[suitIndex].isEmpty {
                        if card.rank == 1 {
                            _ = tableau[i].removeLast()
                            foundations[suitIndex].append(card)
                            score += 10
                            if !tableau[i].isEmpty {
                                if let lastIdx = tableau[i].indices.last {
                                    tableau[i][lastIdx].isFaceUp = true
                                }
                            }
                            checkWin()
                            return
                        }
                    } else {
                        let topCard = foundations[suitIndex].last!
                        if card.suit == topCard.suit && card.rank == topCard.rank + 1 {
                            _ = tableau[i].removeLast()
                            foundations[suitIndex].append(card)
                            score += 10
                            if !tableau[i].isEmpty {
                                if let lastIdx = tableau[i].indices.last {
                                    tableau[i][lastIdx].isFaceUp = true
                                }
                            }
                            return
                        }
                    }
                }
            }
        }

        // Try from waste
        if let card = waste.last {
            if let asciiValue = card.suit.rawValue.first?.asciiValue {
                let suitIndex = Int(asciiValue) % 4

                if foundations[suitIndex].isEmpty && card.rank == 1 {
                    _ = waste.removeLast()
                    foundations[suitIndex].append(card)
                    score += 10
                } else if let topCard = foundations[suitIndex].last, card.suit == topCard.suit && card.rank == topCard.rank + 1 {
                    _ = waste.removeLast()
                    foundations[suitIndex].append(card)
                    score += 10
                }
                checkWin()
            }
        }
    }

    private func checkWin() {
        let total = foundations.reduce(0) { $0 + $1.count }
        if total == 52 {
            isGameWon = true
            score += 1000 // Win bonus
        }
    }

    func getCardString(_ card: Card) -> String {
        return card.displayRank + card.suit.rawValue
    }
}
