//
//  FreeCellViewModel.swift
//  MyFirstApp
//
//  FreeCell Card Game ViewModel
//

import SwiftUI
import Combine

class FreeCellViewModel: ObservableObject {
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
        var isFaceUp: Bool = true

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
    @Published var tableau: [[Card]] = []    // 8 tableau columns
    @Published var foundations: [[Card]] = [[], [], [], []]  // 4 foundation piles
    @Published var freeCells: [Card?] = [nil, nil, nil, nil]  // 4 free cells

    @Published var score: Int = 0
    @Published var moves: Int = 0
    @Published var isGameWon: Bool = false

    // Selection state
    @Published var selectedSource: (type: String, index: Int)? = nil

    init() {
        startNewGame()
    }

    func startNewGame() {
        // Create deck
        var deck: [Card] = []
        for suit in Suit.allCases {
            for rank in 1...13 {
                var card = Card(suit: suit, rank: rank)
                card.isFaceUp = true
                deck.append(card)
            }
        }

        // Shuffle
        deck.shuffle()

        // Deal to 8 tableau columns (52 cards / 8 = 6-7 cards each)
        var newTableau: [[Card]] = [[], [], [], [], [], [], [], []]
        for (index, card) in deck.enumerated() {
            let column = index % 8
            newTableau[column].append(card)
        }
        tableau = newTableau

        // Reset other piles
        foundations = [[], [], [], []]
        freeCells = [nil, nil, nil, nil]

        // Reset state
        score = 0
        moves = 0
        isGameWon = false
        selectedSource = nil
    }

    // Calculate how many cards can be moved
    private func getMaxMovableCards() -> Int {
        let emptyFreeCells = freeCells.filter { $0 == nil }.count
        let emptyTableauColumns = tableau.filter { $0.isEmpty }.count

        // Formula: (empty free cells + 1) * 2^empty tableau columns
        return (emptyFreeCells + 1) * Int(pow(2, Double(emptyTableauColumns)))
    }

    // Move from free cell to tableau
    func moveFromFreeCellToTableau(freeCellIndex: Int, tableauIndex: Int) {
        guard let card = freeCells[freeCellIndex] else { return }

        let destColumn = tableau[tableauIndex]
        if destColumn.isEmpty {
            // Can place any card on empty column
            freeCells[freeCellIndex] = nil
            tableau[tableauIndex].append(card)
            score += 5
            moves += 1
        } else {
            let topCard = destColumn.last!
            // Must be alternate color and one rank lower
            if card.suit.isRed != topCard.suit.isRed && card.rank == topCard.rank - 1 {
                freeCells[freeCellIndex] = nil
                tableau[tableauIndex].append(card)
                score += 5
                moves += 1
            }
        }
    }

    // Move from tableau to free cell
    func moveToFreeCell(tableauIndex: Int) {
        guard !tableau[tableauIndex].isEmpty else { return }

        // Find first empty free cell
        if let emptyIndex = freeCells.firstIndex(where: { $0 == nil }) {
            let card = tableau[tableauIndex].removeLast()
            freeCells[emptyIndex] = card
            score += 3
            moves += 1
        }
    }

    // Move within tableau
    func moveWithinTableau(from sourceIndex: Int, to destIndex: Int) {
        guard sourceIndex != destIndex else { return }
        guard !tableau[sourceIndex].isEmpty else { return }

        let sourceColumn = tableau[sourceIndex]
        let cardsToMove = sourceColumn

        let movingCard = cardsToMove.last!
        let destColumn = tableau[destIndex]

        if destColumn.isEmpty {
            // Can place any card on empty column
            tableau[sourceIndex].removeAll()
            tableau[destIndex].append(contentsOf: cardsToMove)
            score += 5
            moves += 1
        } else {
            let destCard = destColumn.last!
            // Must be alternate color and one rank lower
            if movingCard.suit.isRed != destCard.suit.isRed && movingCard.rank == destCard.rank - 1 {
                tableau[sourceIndex].removeAll()
                tableau[destIndex].append(contentsOf: cardsToMove)
                score += 5
                moves += 1
            }
        }
    }

    // Move to foundation
    func moveToFoundation(fromType: String, fromIndex: Int) {
        switch fromType {
        case "tableau":
            guard !tableau[fromIndex].isEmpty else { return }
            let card = tableau[fromIndex].removeLast()
            tryMoveToFoundation(card: card)

        case "freecell":
            guard let card = freeCells[fromIndex] else { return }
            freeCells[fromIndex] = nil
            tryMoveToFoundation(card: card)

        default:
            break
        }
    }

    private func tryMoveToFoundation(card: Card) {
        if let asciiValue = card.suit.rawValue.first?.asciiValue {
            let suitIndex = Int(asciiValue) % 4

            if foundations[suitIndex].isEmpty {
                if card.rank == 1 { // Ace
                    foundations[suitIndex].append(card)
                    score += 25
                    moves += 1
                    checkWin()
                }
            } else {
                let topCard = foundations[suitIndex].last!
                if card.suit == topCard.suit && card.rank == topCard.rank + 1 {
                    foundations[suitIndex].append(card)
                    score += 25
                    moves += 1
                    checkWin()
                }
            }
        }
    }

    // Auto move to foundation
    func autoMoveToFoundation() {
        // Check tableau columns
        for colIndex in 0..<8 {
            if let card = tableau[colIndex].last {
                if let asciiValue = card.suit.rawValue.first?.asciiValue {
                    let suitIndex = Int(asciiValue) % 4

                    if foundations[suitIndex].isEmpty && card.rank == 1 {
                        _ = tableau[colIndex].removeLast()
                        foundations[suitIndex].append(card)
                        score += 25
                        checkWin()
                        return
                    }

                    if let topCard = foundations[suitIndex].last,
                       card.suit == topCard.suit && card.rank == topCard.rank + 1 {
                        _ = tableau[colIndex].removeLast()
                        foundations[suitIndex].append(card)
                        score += 25
                        checkWin()
                        return
                    }
                }
            }
        }

        // Check free cells
        for cellIndex in 0..<4 {
            if let card = freeCells[cellIndex] {
                if let asciiValue = card.suit.rawValue.first?.asciiValue {
                    let suitIndex = Int(asciiValue) % 4

                    if foundations[suitIndex].isEmpty && card.rank == 1 {
                        freeCells[cellIndex] = nil
                        foundations[suitIndex].append(card)
                        score += 25
                        checkWin()
                        return
                    }

                    if let topCard = foundations[suitIndex].last,
                       card.suit == topCard.suit && card.rank == topCard.rank + 1 {
                        freeCells[cellIndex] = nil
                        foundations[suitIndex].append(card)
                        score += 25
                        checkWin()
                        return
                    }
                }
            }
        }
    }

    private func checkWin() {
        let total = foundations.reduce(0) { $0 + $1.count }
        if total == 52 {
            isGameWon = true
            score += 10000 // Win bonus
        }
    }
}
