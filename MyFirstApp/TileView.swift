//
//  TileView.swift
//  MyFirstApp
//
//  Individual tile view for 2048 game with smooth animations
//

import SwiftUI

struct TileView: View {
    let tile: GameTile
    @State private var scale: CGFloat = 1.0
    @State private var previousValue: Int = 0

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: GameConstants.cornerRadius)
                .fill(Color.tileBackground(for: tile.value))
                .aspectRatio(1, contentMode: .fit)

            Text("\(tile.value)")
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .foregroundColor(Color.tileTextColor(for: tile.value))
        }
        .scaleEffect(scale)
        .onAppear {
            // New tile appear animation
            if tile.isNew {
                scale = 0.1
                withAnimation(Animation.easeOut(duration: GameConstants.appearAnimationDuration)) {
                    scale = 1.0
                }
            }
        }
        .onChange(of: tile.value) { newValue in
            // Merge animation when value changes
            if newValue != previousValue && !tile.isNew {
                scale = 1.2
                withAnimation(Animation.spring(response: 0.2, dampingFraction: 0.6)) {
                    scale = 1.0
                }
            }
            previousValue = newValue
        }
    }

    private var fontSize: CGFloat {
        if tile.value <= 4 {
            return GameConstants.fontSizeSmall
        } else if tile.value <= 64 {
            return GameConstants.fontSizeMedium
        } else if tile.value <= 256 {
            return GameConstants.fontSizeLarge
        } else if tile.value <= 1024 {
            return GameConstants.fontSizeXLarge
        } else {
            return GameConstants.fontSizeXXLarge
        }
    }
}

#Preview {
    TileView(tile: GameTile(value: 2048, row: 0, column: 0))
        .frame(width: 80, height: 80)
        .padding()
}
