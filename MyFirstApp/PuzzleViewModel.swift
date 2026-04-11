//
//  PuzzleViewModel.swift
//  MyFirstApp
//
//  Puzzle Game ViewModel
//

import SwiftUI
import Combine

class PuzzleViewModel: ObservableObject {
    @Published var tiles: [PuzzleTile] = []
    @Published var emptyPosition: Int = 8
    @Published var moveCount: Int = 0
    @Published var isSolved: Bool = false
    @Published var gameStarted: Bool = false
    @Published var elapsedTime: Int = 0

    private var timer: Timer?
    private let gridSize = 3

    init() {
        startNewGame()
    }

    func startNewGame() {
        // Create solved state first
        tiles = (0..<gridSize * gridSize - 1).map { index in
            PuzzleTile(value: index + 1, position: index)
        }
        tiles.append(PuzzleTile(value: 0, position: gridSize * gridSize - 1))

        emptyPosition = gridSize * gridSize - 1

        // Shuffle
        shuffle()

        moveCount = 0
        isSolved = false
        gameStarted = false
        elapsedTime = 0
        stopTimer()
    }

    private func shuffle() {
        // Make 100 random valid moves
        for _ in 0..<100 {
            let neighbors = getNeighbors(of: emptyPosition)
            if let randomNeighbor = neighbors.randomElement() {
                swap(emptyPosition, with: randomNeighbor)
            }
        }
    }

    private func getNeighbors(of index: Int) -> [Int] {
        var neighbors: [Int] = []
        let row = index / gridSize
        let col = index % gridSize

        if row > 0 { neighbors.append(index - gridSize) } // up
        if row < gridSize - 1 { neighbors.append(index + gridSize) } // down
        if col > 0 { neighbors.append(index - 1) } // left
        if col < gridSize - 1 { neighbors.append(index + 1) } // right

        return neighbors
    }

    func moveTile(at index: Int) {
        guard !isSolved else { return }

        let neighbors = getNeighbors(of: emptyPosition)
        guard neighbors.contains(index) else { return }

        swap(emptyPosition, with: index)
        emptyPosition = index
        moveCount += 1

        if !gameStarted {
            gameStarted = true
            startTimer()
        }

        checkSolved()
    }

    private func swap(_ pos1: Int, with pos2: Int) {
        if let idx1 = tiles.firstIndex(where: { $0.position == pos1 }),
           let idx2 = tiles.firstIndex(where: { $0.position == pos2 }) {
            let temp = tiles[idx1].position
            tiles[idx1].position = tiles[idx2].position
            tiles[idx2].position = temp
        }
    }

    private func checkSolved() {
        let isSolved = tiles.enumerated().allSatisfy { index, tile in
            tile.value == 0 || tile.position == tile.value - 1
        }

        if isSolved {
            self.isSolved = true
            stopTimer()
        }
    }

    func getTile(at position: Int) -> PuzzleTile? {
        return tiles.first { $0.position == position }
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            self.elapsedTime += 1
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    var formattedTime: String {
        let minutes = elapsedTime / 60
        let seconds = elapsedTime % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct PuzzleTile: Identifiable {
    let id = UUID()
    let value: Int
    var position: Int
}
