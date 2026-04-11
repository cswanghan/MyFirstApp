//
//  MemoryViewModel.swift
//  MyFirstApp
//
//  Memory Card Game ViewModel
//

import SwiftUI
import Combine

class MemoryViewModel: ObservableObject {
    @Published var cards: [MemoryCard] = []
    @Published var flippedIndices: [Int] = []
    @Published var matchedIndices: Set<Int> = []
    @Published var score: Int = 0
    @Published var moves: Int = 0
    @Published var isGameWon: Bool = false
    @Published var canFlip: Bool = true

    private let icons = ["🍎", "🍊", "🍋", "🍇", "🍓", "🥝", "🍑", "🍒"]

    init() {
        startNewGame()
    }

    func startNewGame() {
        // Create pairs of cards
        var newCards: [MemoryCard] = []
        for (index, icon) in icons.enumerated() {
            newCards.append(MemoryCard(id: index * 2, icon: icon))
            newCards.append(MemoryCard(id: index * 2 + 1, icon: icon))
        }

        // Shuffle
        cards = newCards.shuffled()
        flippedIndices = []
        matchedIndices = []
        score = 0
        moves = 0
        isGameWon = false
        canFlip = true
    }

    func flipCard(at index: Int) {
        guard canFlip else { return }
        guard !flippedIndices.contains(index) else { return }
        guard !matchedIndices.contains(index) else { return }

        flippedIndices.append(index)

        if flippedIndices.count == 2 {
            moves += 1
            canFlip = false

            let firstIndex = flippedIndices[0]
            let secondIndex = flippedIndices[1]

            if cards[firstIndex].icon == cards[secondIndex].icon {
                // Match!
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    self.matchedIndices.insert(firstIndex)
                    self.matchedIndices.insert(secondIndex)
                    self.score += 10
                    self.flippedIndices = []
                    self.canFlip = true
                    self.checkWin()
                }
            } else {
                // No match
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    self.flippedIndices = []
                    self.canFlip = true
                }
            }
        }
    }

    private func checkWin() {
        if matchedIndices.count == cards.count {
            isGameWon = true
            // Bonus score for fewer moves
            score += max(0, (20 - moves) * 5)
        }
    }

    func isFlipped(_ index: Int) -> Bool {
        return flippedIndices.contains(index)
    }

    func isMatched(_ index: Int) -> Bool {
        return matchedIndices.contains(index)
    }
}

struct MemoryCard: Identifiable {
    let id: Int
    let icon: String
}
