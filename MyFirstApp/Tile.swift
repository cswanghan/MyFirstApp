//
//  Tile.swift
//  MyFirstApp
//
//  Tile model for 2048 game
//

import Foundation

typealias Tile = GameTile

struct GameTile: Identifiable, Equatable {
    let id: UUID
    var value: Int
    var row: Int
    var column: Int
    var isNew: Bool
    var isMerged: Bool

    init(value: Int, row: Int, column: Int, isNew: Bool = false, isMerged: Bool = false) {
        self.id = UUID()
        self.value = value
        self.row = row
        self.column = column
        self.isNew = isNew
        self.isMerged = isMerged
    }

    static func == (lhs: GameTile, rhs: GameTile) -> Bool {
        lhs.id == rhs.id
    }
}
