//
//  FreeCellView.swift
//  MyFirstApp
//
//  FreeCell Game View
//

import SwiftUI

struct FreeCellView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = FreeCellViewModel()

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Score
                scoreView
                    .padding(.horizontal, 16)

                // Game area
                ScrollView {
                    VStack(spacing: 16) {
                        // Foundation piles
                        HStack(spacing: 8) {
                            ForEach(0..<4, id: \.self) { index in
                                FoundationCellView(
                                    cards: viewModel.foundations[index],
                                    index: index
                                )
                            }
                        }

                        // Free cells
                        HStack(spacing: 8) {
                            ForEach(0..<4, id: \.self) { index in
                                FreeCellView2(
                                    card: viewModel.freeCells[index],
                                    index: index,
                                    onTap: { viewModel.moveToFreeCell(tableauIndex: index) }
                                )
                            }
                        }

                        // Tableau
                        ForEach(0..<8, id: \.self) { col in
                            TableauView(
                                cards: viewModel.tableau[col],
                                columnIndex: col,
                                onCardTap: { cardIndex in
                                    handleTableauTap(columnIndex: col, cardIndex: cardIndex)
                                },
                                onEmptyTap: {
                                    handleTableauEmptyTap(columnIndex: col)
                                }
                            )
                        }
                    }
                    .padding()
                }

                // Action buttons
                actionButtons
                    .padding(.horizontal, 40)
                    .padding(.bottom, 16)
            }
        }
        .onAppear {
            viewModel.startNewGame()
        }
    }

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appPrimaryText)
            }

            Spacer()

            Text("空当接龙")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.appPrimaryText)

            Spacer()

            Button(action: { viewModel.startNewGame() }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appPrimaryText)
            }
        }
    }

    private var scoreView: some View {
        HStack(spacing: 40) {
            VStack {
                Text("得分")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.score)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            VStack {
                Text("步数")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.moves)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }
        }
        .padding(.vertical, 8)
    }

    private var actionButtons: some View {
        HStack(spacing: 16) {
            Button(action: { viewModel.autoMoveToFoundation() }) {
                HStack {
                    Image(systemName: "checkmark.circle")
                    Text("自动")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.green)
                .cornerRadius(8)
            }

            Button(action: { viewModel.startNewGame() }) {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("重置")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.appButtonBackground)
                .cornerRadius(8)
            }
        }
    }

    private func handleTableauTap(columnIndex: Int, cardIndex: Int) {
        let column = viewModel.tableau[columnIndex]
        guard cardIndex < column.count else { return }

        let card = column[cardIndex]

        // If it's the last card, try to move to free cell
        if cardIndex == column.count - 1 {
            if viewModel.freeCells.contains(where: { $0 == nil }) {
                viewModel.moveToFreeCell(tableauIndex: columnIndex)
                return
            }
        }

        // Try to move to foundation
        if let asciiValue = card.suit.rawValue.first?.asciiValue {
            let suitIndex = Int(asciiValue) % 4

            if viewModel.foundations[suitIndex].isEmpty && card.rank == 1 {
                viewModel.moveToFoundation(fromType: "tableau", fromIndex: columnIndex)
                return
            }

            if let topCard = viewModel.foundations[suitIndex].last,
               card.suit == topCard.suit && card.rank == topCard.rank + 1 {
                viewModel.moveToFoundation(fromType: "tableau", fromIndex: columnIndex)
                return
            }
        }

        // Try to move to another tableau column
        for destIndex in 0..<8 where destIndex != columnIndex {
            let destColumn = viewModel.tableau[destIndex]

            if destColumn.isEmpty {
                viewModel.moveWithinTableau(from: columnIndex, to: destIndex)
                return
            }

            if let destCard = destColumn.last,
               card.suit.isRed != destCard.suit.isRed && card.rank == destCard.rank - 1 {
                viewModel.moveWithinTableau(from: columnIndex, to: destIndex)
                return
            }
        }
    }

    private func handleTableauEmptyTap(columnIndex: Int) {
        // Try to move from free cell to empty tableau
        for cellIndex in 0..<4 {
            if let card = viewModel.freeCells[cellIndex] {
                viewModel.freeCells[cellIndex] = nil
                viewModel.tableau[columnIndex].append(card)
                viewModel.moves += 1
                return
            }
        }
    }
}

struct FoundationCellView: View {
    let cards: [FreeCellViewModel.Card]
    let index: Int

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.gray.opacity(0.5), lineWidth: 2)
                .frame(width: 50, height: 70)

            if let card = cards.last {
                FreeCellCardView(card: card)
            }
        }
    }
}

struct FreeCellCardView: View {
    let card: FreeCellViewModel.Card

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)

            VStack(spacing: 0) {
                HStack {
                    Text(card.displayRank)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(card.displayColor)
                    Text(card.suit.rawValue)
                        .font(.system(size: 8))
                        .foregroundColor(card.displayColor)
                }

                Spacer()

                Text(card.suit.rawValue)
                    .font(.system(size: 18))
                    .foregroundColor(card.displayColor)

                Spacer()

                HStack {
                    Text(card.suit.rawValue)
                        .font(.system(size: 8))
                        .foregroundColor(card.displayColor)
                    Text(card.displayRank)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(card.displayColor)
                }
            }
            .padding(2)
        }
    }
}

struct FreeCellView2: View {
    let card: FreeCellViewModel.Card?
    let index: Int
    let onTap: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.gray.opacity(0.5), lineWidth: 2)
                .frame(width: 50, height: 70)

            if let card = card {
                FreeCellCardView(card: card)
                    .onTapGesture {
                        onTap()
                    }
            }
        }
        .onTapGesture {
            onTap()
        }
    }
}

struct TableauView: View {
    let cards: [FreeCellViewModel.Card]
    let columnIndex: Int
    let onCardTap: (Int) -> Void
    let onEmptyTap: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            if cards.isEmpty {
                Color.clear
                    .frame(height: 100)
                    .onTapGesture {
                        onEmptyTap()
                    }
            } else {
                ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                    FreeCellCardView(card: card)
                        .offset(y: CGFloat(index) * 25)
                        .onTapGesture {
                            onCardTap(index)
                        }
                }
            }
        }
    }
}

#Preview {
    FreeCellView()
}
