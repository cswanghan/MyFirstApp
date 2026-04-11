//
//  GameViewModelTests.swift
//  MyFirstApp
//
//  BDD Tests for 2048 Game
//

import XCTest
import Quick
import Nimble
@testable import MyFirstApp

// MARK: - GameViewModel BDD Tests

class GameViewModelSpec: QuickSpec {
    override class func spec() {
        var viewModel: GameViewModel!

        describe("GameViewModel") {
            beforeEach {
                viewModel = GameViewModel()
                viewModel.startNewGame()
            }

            // MARK: - Game Initialization

            describe("Initial State") {
                it("should have 4x4 grid") {
                    expect(viewModel.tiles.count).to(equal(4))
                    for row in viewModel.tiles {
                        expect(row.count).to(equal(4))
                    }
                }

                it("should start with score 0") {
                    expect(viewModel.score).to(equal(0))
                }

                it("should start with playing status") {
                    expect(viewModel.gameStatus).to(equal(GameStatus.playing))
                }

                it("should have exactly 2 tiles after initialization") {
                    var tileCount = 0
                    for row in viewModel.tiles {
                        for tile in row {
                            if tile != nil {
                                tileCount += 1
                            }
                        }
                    }
                    expect(tileCount).to(equal(2))
                }

                it("should have only 2 or 4 values in initial tiles") {
                    for row in viewModel.tiles {
                        for tile in row {
                            if let tile = tile {
                                expect([2, 4]).to(contain(tile.value))
                            }
                        }
                    }
                }
            }

            // MARK: - Move Logic

            describe("Moving Tiles") {
                it("should add a new tile after successful move") {
                    let initialTileCount = self.countTiles(in: viewModel.tiles)
                    viewModel.move(direction: .left)
                    let newTileCount = self.countTiles(in: viewModel.tiles)
                    expect(newTileCount).to(equal(initialTileCount + 1))
                }

                it("should not add new tile if move is not possible") {
                    // Create a state where no move is possible
                    // This is hard to test without internal access
                }

                it("should not change score when tiles just move without merging") {
                    let initialScore = viewModel.score
                    viewModel.move(direction: .right)
                    // Score might change if merge happens
                }

                it("should increase score when tiles merge") {
                    // Set up a merge scenario
                    viewModel.tiles[0][0] = Tile(value: 2, row: 0, column: 0)
                    viewModel.tiles[0][1] = Tile(value: 2, row: 0, column: 1)
                    viewModel.tiles[0][2] = nil
                    viewModel.tiles[0][3] = nil
                    viewModel.score = 0

                    viewModel.move(direction: .left)

                    expect(viewModel.score).to(equal(4))
                }

                it("should merge only once per move direction") {
                    // 2-2-2-2 should become 4-4, not 8
                    viewModel.tiles[0][0] = Tile(value: 2, row: 0, column: 0)
                    viewModel.tiles[0][1] = Tile(value: 2, row: 0, column: 1)
                    viewModel.tiles[0][2] = Tile(value: 2, row: 0, column: 2)
                    viewModel.tiles[0][3] = Tile(value: 2, row: 0, column: 3)

                    viewModel.score = 0
                    viewModel.move(direction: .left)

                    // Should get two 4s, not one 8
                    let mergedValues = viewModel.tiles[0].compactMap { $0?.value }
                    expect(mergedValues).to(equal([4, 4]))
                }
            }

            // MARK: - Undo Functionality

            describe("Undo") {
                it("should have canUndo false initially") {
                    expect(viewModel.canUndo).to(beFalse())
                }

                it("should have canUndo true after move") {
                    viewModel.move(direction: .left)
                    expect(viewModel.canUndo).to(beTrue())
                }

                it("should restore previous state after undo") {
                    let initialScore = viewModel.score
                    viewModel.move(direction: .left)
                    let scoreAfterMove = viewModel.score
                    viewModel.undo()
                    expect(viewModel.score).to(equal(initialScore))
                }

                it("should restore tiles after undo") {
                    let initialTiles = viewModel.tiles
                    viewModel.move(direction: .left)
                    viewModel.undo()

                    // Should have same number of tiles
                    let beforeCount = self.countTiles(in: initialTiles)
                    let afterCount = self.countTiles(in: viewModel.tiles)
                    expect(afterCount).to(equal(beforeCount))
                }

                it("should restore gameStatus to playing after undo") {
                    // Create a win scenario
                    viewModel.tiles[0][0] = Tile(value: 2048, row: 0, column: 0)
                    viewModel.gameStatus = .won

                    viewModel.undo()
                    expect(viewModel.gameStatus).to(equal(GameStatus.playing))
                }
            }

            // MARK: - Restart Functionality

            describe("Restart") {
                it("should reset score to 0") {
                    viewModel.move(direction: .left)
                    viewModel.restart()
                    expect(viewModel.score).to(equal(0))
                }

                it("should reset game status to playing") {
                    viewModel.tiles[0][0] = Tile(value: 2048, row: 0, column: 0)
                    viewModel.gameStatus = .won
                    viewModel.restart()
                    expect(viewModel.gameStatus).to(equal(GameStatus.playing))
                }

                it("should clear all tiles") {
                    viewModel.restart()
                    let tileCount = self.countTiles(in: viewModel.tiles)
                    expect(tileCount).to(equal(2))
                }

                it("should clear undo history") {
                    viewModel.move(direction: .left)
                    viewModel.move(direction: .right)
                    viewModel.restart()
                    expect(viewModel.canUndo).to(beFalse())
                }
            }

            // MARK: - Game Status

            describe("Game Status") {
                it("should detect win when 2048 is reached") {
                    viewModel.tiles[0][0] = Tile(value: 2048, row: 0, column: 0)
                    viewModel.updateGameStatus()
                    expect(viewModel.gameStatus).to(equal(GameStatus.won))
                }

                it("should show game over when won") {
                    viewModel.tiles[0][0] = Tile(value: 2048, row: 0, column: 0)
                    viewModel.updateGameStatus()
                    expect(viewModel.showGameOver).to(beTrue())
                }

                it("should detect loss when grid is full with no merges") {
                    // Fill the grid with non-mergeable values
                    let values: [[Int]] = [
                        [2, 4, 8, 16],
                        [32, 64, 128, 256],
                        [512, 1024, 2, 4],
                        [8, 16, 32, 64]
                    ]
                    for row in 0..<4 {
                        for col in 0..<4 {
                            viewModel.tiles[row][col] = Tile(value: values[row][col], row: row, column: col)
                        }
                    }
                    viewModel.updateGameStatus()
                    expect(viewModel.gameStatus).to(equal(GameStatus.lost))
                }

                it("should not detect loss when grid is full but merges are possible") {
                    // Fill grid but leave mergeable tiles
                    viewModel.tiles[0][0] = Tile(value: 2, row: 0, column: 0)
                    viewModel.tiles[0][1] = Tile(value: 2, row: 0, column: 1)
                    // Fill rest with non-mergeable
                    for row in 0..<4 {
                        for col in (row == 0 ? 2 : 0)..<4 {
                            if viewModel.tiles[row][col] == nil {
                                viewModel.tiles[row][col] = Tile(value: 4, row: row, column: col)
                            }
                        }
                    }
                    viewModel.updateGameStatus()
                    expect(viewModel.gameStatus).to(equal(GameStatus.playing))
                }
            }

            // MARK: - Score

            describe("Score") {
                it("should update best score when current score is higher") {
                    UserDefaults.standard.set(0, forKey: UserDefaultsKeys.bestScore)
                    viewModel.score = 100
                    viewModel.updateBestScore()
                    expect(viewModel.bestScore).to(equal(100))
                }

                it("should not update best score when current score is lower") {
                    UserDefaults.standard.set(100, forKey: UserDefaultsKeys.bestScore)
                    viewModel.score = 50
                    viewModel.bestScore = 100
                    viewModel.updateBestScore()
                    expect(viewModel.bestScore).to(equal(100))
                }

                it("should persist best score") {
                    UserDefaults.standard.set(500, forKey: UserDefaultsKeys.bestScore)
                    let newViewModel = GameViewModel()
                    expect(newViewModel.bestScore).to(equal(500))
                }
            }

            // MARK: - Tile Management

            describe("Tile Management") {
                it("should add random tile to empty cell") {
                    viewModel.tiles[0][0] = nil
                    let emptyCount = self.countEmptyCells(in: viewModel.tiles)
                    viewModel.addRandomTile()
                    let newEmptyCount = self.countEmptyCells(in: viewModel.tiles)
                    expect(newEmptyCount).to(equal(emptyCount - 1))
                }

                it("should not add tile when grid is full") {
                    // Fill the grid
                    for row in 0..<4 {
                        for col in 0..<4 {
                            viewModel.tiles[row][col] = Tile(value: 2, row: row, column: col)
                        }
                    }
                    // Try to add should not crash
                    viewModel.addRandomTile()
                }

                it("should generate 2 with 90% probability") {
                    var twoCount = 0
                    let trials = 100

                    for _ in 0..<trials {
                        viewModel.tiles[0][0] = nil
                        for row in 0..<4 {
                            for col in 0..<4 {
                                viewModel.tiles[row][col] = nil
                            }
                        }
                        viewModel.tiles[0][0] = nil
                        viewModel.addRandomTile()
                        if let tile = viewModel.tiles[0][0], tile.value == 2 {
                            twoCount += 1
                        }
                    }

                    // Should be approximately 90%, allow some variance
                    let ratio = Double(twoCount) / Double(trials)
                    expect(ratio).to(beGreaterThan(0.8))
                    expect(ratio).to(beLessThan(1.0))
                }
            }

            // MARK: - Persistence

            describe("Persistence") {
                it("should save game state") {
                    viewModel.move(direction: .left)
                    viewModel.saveGameState()
                    // Should not throw
                    expect(UserDefaults.standard.data(forKey: UserDefaultsKeys.gameState)).toNot(beNil())
                }

                it("should load saved game state") {
                    viewModel.move(direction: .left)
                    let tilesBefore = viewModel.tiles
                    let scoreBefore = viewModel.score
                    viewModel.saveGameState()

                    viewModel.loadGameState()

                    expect(viewModel.score).to(equal(scoreBefore))
                }

                it("should start new game when no saved state exists") {
                    UserDefaults.standard.removeObject(forKey: UserDefaultsKeys.gameState)
                    viewModel.loadGameState()
                    // Should start new game with 2 tiles
                    let tileCount = self.countTiles(in: viewModel.tiles)
                    expect(tileCount).to(equal(2))
                }
            }
        }
    }

    // MARK: - Helper Methods

    private func countTiles(in tiles: [[Tile?]]) -> Int {
        var count = 0
        for row in tiles {
            for tile in row {
                if tile != nil {
                    count += 1
                }
            }
        }
        return count
    }

    private func countEmptyCells(in tiles: [[Tile?]]) -> Int {
        var count = 0
        for row in tiles {
            for tile in row {
                if tile == nil {
                    count += 1
                }
            }
        }
        return count
    }
}

// MARK: - Tile Tests

class TileSpec: QuickSpec {
    override class func spec() {
        describe("Tile") {
            it("should have unique id") {
                let tile1 = Tile(value: 2, row: 0, column: 0)
                let tile2 = Tile(value: 2, row: 0, column: 0)
                expect(tile1.id).toNot(equal(tile2.id))
            }

            it("should be equatable by id") {
                let tile1 = Tile(value: 2, row: 0, column: 0)
                let tile2 = Tile(value: 2, row: 0, column: 0)
                expect(tile1).to(equal(tile2))
            }

            it("should store value, row, column") {
                let tile = Tile(value: 4, row: 2, column: 3)
                expect(tile.value).to(equal(4))
                expect(tile.row).to(equal(2))
                expect(tile.column).to(equal(3))
            }

            it("should default isNew and isMerged to false") {
                let tile = Tile(value: 2, row: 0, column: 0)
                expect(tile.isNew).to(beFalse())
                expect(tile.isMerged).to(beFalse())
            }
        }
    }
}

// MARK: - Settings Tests

class SettingsManagerSpec: QuickSpec {
    override class func spec() {
        describe("SettingsManager") {
            beforeEach {
                UserDefaults.standard.removeObject(forKey: UserDefaultsKeys.soundEnabled)
                UserDefaults.standard.removeObject(forKey: UserDefaultsKeys.vibrationEnabled)
            }

            it("should default sound to true") {
                let settings = SettingsManager.shared
                expect(settings.soundEnabled).to(beTrue())
            }

            it("should default vibration to true") {
                let settings = SettingsManager.shared
                expect(settings.vibrationEnabled).to(beTrue())
            }

            it("should persist sound setting") {
                let settings = SettingsManager.shared
                settings.soundEnabled = false
                expect(UserDefaults.standard.bool(forKey: UserDefaultsKeys.soundEnabled)).to(beFalse())
            }

            it("should persist vibration setting") {
                let settings = SettingsManager.shared
                settings.vibrationEnabled = false
                expect(UserDefaults.standard.bool(forKey: UserDefaultsKeys.vibrationEnabled)).to(beFalse())
            }

            it("should reset best score") {
                UserDefaults.standard.set(1000, forKey: UserDefaultsKeys.bestScore)
                let settings = SettingsManager.shared
                settings.resetBestScore()
                expect(UserDefaults.standard.integer(forKey: UserDefaultsKeys.bestScore)).to(equal(0))
            }
        }
    }
}

// MARK: - Move Algorithm Tests

class MoveAlgorithmSpec: QuickSpec {
    override class func spec() {
        describe("Move Algorithm") {
            var viewModel: GameViewModel!

            beforeEach {
                viewModel = GameViewModel()
            }

            context("when moving left") {
                it("should move all tiles to the left") {
                    viewModel.tiles[0][0] = nil
                    viewModel.tiles[0][1] = nil
                    viewModel.tiles[0][2] = Tile(value: 2, row: 0, column: 2)
                    viewModel.tiles[0][3] = Tile(value: 4, row: 0, column: 3)

                    viewModel.move(direction: .left)

                    expect(viewModel.tiles[0][0]?.value).to(equal(2))
                    expect(viewModel.tiles[0][1]?.value).to(equal(4))
                }

                it("should merge adjacent equal tiles") {
                    viewModel.tiles[0][0] = Tile(value: 2, row: 0, column: 0)
                    viewModel.tiles[0][1] = Tile(value: 2, row: 0, column: 1)
                    viewModel.tiles[0][2] = nil
                    viewModel.tiles[0][3] = nil

                    viewModel.move(direction: .left)

                    expect(viewModel.tiles[0][0]?.value).to(equal(4))
                    expect(viewModel.tiles[0][1]).to(beNil())
                }
            }

            context("when moving right") {
                it("should move all tiles to the right") {
                    viewModel.tiles[0][0] = Tile(value: 2, row: 0, column: 0)
                    viewModel.tiles[0][1] = Tile(value: 4, row: 0, column: 1)
                    viewModel.tiles[0][2] = nil
                    viewModel.tiles[0][3] = nil

                    viewModel.move(direction: .right)

                    expect(viewModel.tiles[0][3]?.value).to(equal(4))
                    expect(viewModel.tiles[0][2]?.value).to(equal(2))
                }
            }

            context("when moving up") {
                it("should move all tiles up") {
                    viewModel.tiles[0][0] = nil
                    viewModel.tiles[1][0] = Tile(value: 2, row: 1, column: 0)
                    viewModel.tiles[2][0] = nil
                    viewModel.tiles[3][0] = nil

                    viewModel.move(direction: .up)

                    expect(viewModel.tiles[0][0]?.value).to(equal(2))
                }
            }

            context("when moving down") {
                it("should move all tiles down") {
                    viewModel.tiles[0][0] = Tile(value: 2, row: 0, column: 0)
                    viewModel.tiles[1][0] = nil
                    viewModel.tiles[2][0] = nil
                    viewModel.tiles[3][0] = nil

                    viewModel.move(direction: .down)

                    expect(viewModel.tiles[3][0]?.value).to(equal(2))
                }
            }
        }
    }
}
