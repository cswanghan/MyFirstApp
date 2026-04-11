//
//  PairMatchingViewModel.swift
//  MyFirstApp
//
//  Pair Matching Game ViewModel - Find and eliminate matching images
//

import SwiftUI
import Combine

class PairMatchingViewModel: ObservableObject {
    @Published var cards: [PairCard] = []
    @Published var selectedIndices: [Int] = []
    @Published var matchedPairs: Set<Int> = []
    @Published var score: Int = 0
    @Published var moves: Int = 0
    @Published var isGameWon: Bool = false
    @Published var canSelect: Bool = true
    @Published var timeElapsed: Int = 0

    private var timer: Timer?
    private let columns = 6
    private let rows = 6

    // Image sets for matching
    private let imageSets: [String] = [
        "🍎", "🍊", "🍋", "🍇", "🍓", "🥝", "🍑", "🍒",
        "🥭", "🍍", "🥥", "🍌", "🫐", "🍈", "🍉", "🍐",
        "🌸", "🌺", "🌻", "🌷", "🌹", "💐", "🍀", "🌿"
    ]

    init() {
        startNewGame()
    }

    func startNewGame() {
        stopTimer()

        // Create pairs of cards (36 cards = 18 pairs for 6x6 grid)
        let totalPairs = (columns * rows) / 2
        var selectedImages: [String] = []

        // Select random images
        let shuffledImages = imageSets.shuffled()
        for i in 0..<totalPairs {
            let image = shuffledImages[i % shuffledImages.count]
            selectedImages.append(image)
            selectedImages.append(image)
        }

        // Create cards and shuffle
        var newCards: [PairCard] = []
        for (index, image) in selectedImages.enumerated() {
            newCards.append(PairCard(id: index, image: image))
        }

        cards = newCards.shuffled()
        selectedIndices = []
        matchedPairs = []
        score = 0
        moves = 0
        isGameWon = false
        canSelect = true
        timeElapsed = 0

        startTimer()
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.timeElapsed += 1
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    func selectCard(at index: Int) {
        guard canSelect else { return }
        guard !selectedIndices.contains(index) else { return }
        guard !matchedPairs.contains(index / 2) else { return }

        selectedIndices.append(index)

        if selectedIndices.count == 2 {
            moves += 1
            canSelect = false

            let firstIndex = selectedIndices[0]
            let secondIndex = selectedIndices[1]

            let firstImage = cards[firstIndex].image
            let secondImage = cards[secondIndex].image

            if firstImage == secondImage {
                // Match found!
                let pairId = min(firstIndex, secondIndex) / 2
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    self.matchedPairs.insert(pairId)
                    self.score += 10 + max(0, 30 - self.timeElapsed) // Bonus for speed
                    self.selectedIndices = []
                    self.canSelect = true
                    self.checkWin()
                }
            } else {
                // No match
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.selectedIndices = []
                    self.canSelect = true
                }
            }
        }
    }

    private func checkWin() {
        if matchedPairs.count == (columns * rows) / 2 {
            isGameWon = true
            stopTimer()
            // Bonus score for completing
            score += max(0, 100 - timeElapsed)
        }
    }

    func isSelected(_ index: Int) -> Bool {
        return selectedIndices.contains(index)
    }

    func isMatched(_ index: Int) -> Bool {
        let pairId = index / 2
        return matchedPairs.contains(pairId)
    }

    func formatTime(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}

struct PairCard: Identifiable {
    let id: Int
    let image: String
}
