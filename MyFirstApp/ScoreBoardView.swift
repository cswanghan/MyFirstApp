//
//  ScoreBoardView.swift
//  MyFirstApp
//
//  Score display component
//

import SwiftUI

struct ScoreBoardView: View {
    let score: Int
    let bestScore: Int

    var body: some View {
        HStack(spacing: 12) {
            ScoreBox(title: "分数", value: score, isLarge: true)
            ScoreBox(title: "最高", value: bestScore, isLarge: false)
        }
    }
}

struct ScoreBox: View {
    let title: String
    let value: Int
    let isLarge: Bool

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.8))

            Text("\(value)")
                .font(.system(size: isLarge ? 24 : 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.appMainBackground)
        .cornerRadius(6)
    }
}

#Preview {
    VStack {
        ScoreBoardView(score: 128, bestScore: 2048)
        ScoreBox(title: "分数", value: 1024, isLarge: true)
            .frame(width: 100)
    }
    .padding()
    .background(ThemeManager.shared.cellBackground)
}
