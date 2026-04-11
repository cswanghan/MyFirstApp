//
//  GameGridView.swift
//  MyFirstApp
//
//  Main game grid view with smooth animations
//

import SwiftUI

struct GameGridView: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        GeometryReader { geometry in
            let cellSize = calculateCellSize(geometry: geometry)
            let spacing = GameConstants.cellSpacing

            ZStack {
                // Background
                RoundedRectangle(cornerRadius: GameConstants.containerCornerRadius)
                    .fill(ThemeManager.shared.cellBackground)

                // Empty cells grid
                VStack(spacing: spacing) {
                    ForEach(0..<GameConstants.gridSize, id: \.self) { row in
                        HStack(spacing: spacing) {
                            ForEach(0..<GameConstants.gridSize, id: \.self) { column in
                                EmptyCellView(size: cellSize)
                            }
                        }
                    }
                }
                .padding(spacing)

                // Animated tiles
                ForEach(getAllTiles(), id: \.id) { tile in
                    let position = calculatePosition(
                        row: tile.row,
                        column: tile.column,
                        cellSize: cellSize,
                        spacing: spacing
                    )

                    TileView(tile: tile)
                        .frame(width: cellSize, height: cellSize)
                        .position(position)
                        .animation(Animation.easeOut(duration: GameConstants.moveAnimationDuration), value: tile.row)
                        .animation(Animation.easeOut(duration: GameConstants.moveAnimationDuration), value: tile.column)
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func calculateCellSize(geometry: GeometryProxy) -> CGFloat {
        let availableWidth = geometry.size.width - (GameConstants.cellSpacing * CGFloat(GameConstants.gridSize + 1))
        let cellSize = availableWidth / CGFloat(GameConstants.gridSize)
        return max(cellSize, 0)
    }

    private func calculatePosition(row: Int, column: Int, cellSize: CGFloat, spacing: CGFloat) -> CGPoint {
        let totalCellSize = cellSize + spacing
        let offset = cellSize / 2 + spacing

        let x = offset + CGFloat(column) * totalCellSize
        let y = offset + CGFloat(row) * totalCellSize

        return CGPoint(x: x, y: y)
    }

    private func getAllTiles() -> [GameTile] {
        var tiles: [GameTile] = []
        for row in 0..<GameConstants.gridSize {
            for col in 0..<GameConstants.gridSize {
                if let tile = viewModel.getTile(at: row, column: col) {
                    tiles.append(tile)
                }
            }
        }
        return tiles
    }
}

struct EmptyCellView: View {
    let size: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: GameConstants.cornerRadius)
            .fill(ThemeManager.shared.emptyCellColor)
            .frame(width: size, height: size)
    }
}

#Preview {
    let viewModel = GameViewModel()
    return GameGridView(viewModel: viewModel)
        .frame(width: 350, height: 350)
        .padding()
        .background(Color.appMainBackground)
}
