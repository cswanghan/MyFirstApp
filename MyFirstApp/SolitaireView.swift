//
//  SolitaireView.swift
//  MyFirstApp
//
//  Solitaire (Klondike) Card Game View
//

import SwiftUI

struct SolitaireView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SolitaireViewModel()
    @State private var showGameOverAlert = false

    private let cardAspectRatio: CGFloat = 1.4

    var body: some View {
        ZStack {
            Color.appMainBackground.ignoresSafeArea()

            VStack(spacing: 8) {
                // Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Score and moves
                scoreView
                    .padding(.horizontal, 16)

                // Game area
                gameArea
                    .padding(.horizontal, 8)

                // Buttons
                actionButtons
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)

                Spacer()
            }
        }
        .onChange(of: viewModel.isGameWon) { _, won in
            if won {
                showGameOverAlert = true
            }
        }
        .alert("恭喜!", isPresented: $showGameOverAlert) {
            Button("再来一局") {
                viewModel.startNewGame()
            }
            Button("返回", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("你成功完成了纸牌接龙!\n得分: \(viewModel.score)\n步数: \(viewModel.moves)")
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.appPrimaryText)
            }

            Spacer()

            Text("纸牌接龙")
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

    // MARK: - Score View

    private var scoreView: some View {
        HStack(spacing: 40) {
            VStack {
                Text("得分")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.score)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            VStack {
                Text("步数")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.moves)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }

            VStack {
                Text("回收")
                    .font(.system(size: 12))
                    .foregroundColor(.appSecondaryText)
                Text("\(viewModel.stock.count)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.appPrimaryText)
            }
        }
    }

    // MARK: - Game Area

    private var gameArea: some View {
        VStack(spacing: 8) {
            // Top row: Stock, Waste, and Foundations
            topRow

            // Bottom row: Tableau
            tableauRow
        }
    }

    private var topRow: some View {
        HStack(spacing: 6) {
            // Stock pile
            stockPile
                .frame(maxWidth: .infinity)

            // Waste pile
            wastePile
                .frame(maxWidth: .infinity)

            // Spacer
            Spacer()
                .frame(width: 20)

            // Foundations
            foundationsRow
                .frame(maxWidth: .infinity)
        }
    }

    private var stockPile: some View {
        ZStack {
            // Card back
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.appAccent)
                .frame(height: 70)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                )
        }
        .onTapGesture {
            viewModel.drawFromStock()
        }
    }

    private var wastePile: some View {
        ZStack {
            if let card = viewModel.waste.last {
                SolitaireCardView(card: card, isFaceUp: true)
                    .frame(height: 70)
                    .onTapGesture {
                        if let lastCard = viewModel.waste.last {
                            // Try to move to foundation
                            let foundationIndex = lastCard.suit.rawValue.first?.asciiValue ?? 0
                            let suitIndex = Int(foundationIndex) % 4

                            if viewModel.foundations[suitIndex].isEmpty && lastCard.rank == 1 {
                                viewModel.moveToFoundation(from: "waste", pileIndex: 0, cardIndex: viewModel.waste.count - 1)
                            } else if let top = viewModel.foundations[suitIndex].last,
                                      lastCard.suit == top.suit && lastCard.rank == top.rank + 1 {
                                viewModel.moveToFoundation(from: "waste", pileIndex: 0, cardIndex: viewModel.waste.count - 1)
                            } else {
                                // Move to tableau
                                for i in 0..<7 {
                                    if viewModel.tableau[i].isEmpty && lastCard.rank == 13 {
                                        viewModel.moveWasteToTableau(i)
                                        return
                                    }
                                    if let destCard = viewModel.tableau[i].last,
                                       lastCard.suit.isRed != destCard.suit.isRed && lastCard.rank == destCard.rank - 1 {
                                        viewModel.moveWasteToTableau(i)
                                        return
                                    }
                                }
                            }
                        }
                    }
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.gray.opacity(0.5), style: StrokeStyle(lineWidth: 2, dash: [5]))
                    .frame(height: 70)
            }
        }
    }

    private var foundationsRow: some View {
        HStack(spacing: 6) {
            ForEach(0..<4, id: \.self) { index in
                FoundationPile(
                    cards: viewModel.foundations[index],
                    suitIndex: index
                )
            }
        }
    }

    private var tableauRow: some View {
        HStack(spacing: 6) {
            ForEach(0..<7, id: \.self) { index in
                TableauPile(
                    cards: viewModel.tableau[index],
                    pileIndex: index,
                    onCardTap: { cardIndex in
                        handleTableauTap(pileIndex: index, cardIndex: cardIndex)
                    }
                )
            }
        }
    }

    private func handleTableauTap(pileIndex: Int, cardIndex: Int) {
        let pile = viewModel.tableau[pileIndex]
        guard cardIndex < pile.count else { return }

        let card = pile[cardIndex]
        guard card.isFaceUp else { return }

        // Try to move to foundation
        let foundationIndex = card.suit.rawValue.first?.asciiValue ?? 0
        let suitIndex = Int(foundationIndex) % 4

        if viewModel.foundations[suitIndex].isEmpty && card.rank == 1 {
            viewModel.moveToFoundation(from: "tableau", pileIndex: pileIndex, cardIndex: cardIndex)
            return
        }

        if let top = viewModel.foundations[suitIndex].last,
           card.suit == top.suit && card.rank == top.rank + 1 {
            viewModel.moveToFoundation(from: "tableau", pileIndex: pileIndex, cardIndex: cardIndex)
            return
        }

        // Try to move to another tableau
        for destIndex in 0..<7 where destIndex != pileIndex {
            let destPile = viewModel.tableau[destIndex]
            if destPile.isEmpty && card.rank == 13 {
                viewModel.moveInTableau(from: pileIndex, to: destIndex)
                return
            }
            if let destCard = destPile.last,
               card.suit.isRed != destCard.suit.isRed && card.rank == destCard.rank - 1 {
                viewModel.moveInTableau(from: pileIndex, to: destIndex)
                return
            }
        }
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: 16) {
            Button(action: { viewModel.drawFromStock() }) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("翻牌")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.appButtonBackground)
                .cornerRadius(8)
            }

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
        }
    }
}

// MARK: - Solitaire Card View

struct SolitaireCardView: View {
    let card: SolitaireViewModel.Card
    let isFaceUp: Bool

    var body: some View {
        ZStack {
            if isFaceUp {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)

                VStack(spacing: 2) {
                    HStack {
                        Text(card.displayRank)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(card.displayColor)
                        Text(card.suit.rawValue)
                            .font(.system(size: 14))
                            .foregroundColor(card.displayColor)
                    }

                    Spacer()

                    Text(card.suit.rawValue)
                        .font(.system(size: 28))
                        .foregroundColor(card.displayColor)

                    Spacer()

                    HStack {
                        Text(card.suit.rawValue)
                            .font(.system(size: 14))
                            .foregroundColor(card.displayColor)
                        Text(card.displayRank)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(card.displayColor)
                    }
                }
                .padding(4)
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.appAccent)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            }
        }
    }
}

// MARK: - Foundation Pile

struct FoundationPile: View {
    let cards: [SolitaireViewModel.Card]
    let suitIndex: Int

    private var suitEmoji: String {
        switch suitIndex {
        case 0: return "♥"
        case 1: return "♦"
        case 2: return "♣"
        case 3: return "♠"
        default: return ""
        }
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.gray.opacity(0.5), style: StrokeStyle(lineWidth: 2, dash: [5]))
                .frame(height: 70)

            if let topCard = cards.last {
                SolitaireCardView(card: topCard, isFaceUp: true)
                    .frame(height: 70)
            } else {
                Text(suitEmoji)
                    .font(.system(size: 32))
                    .foregroundColor(.gray.opacity(0.5))
            }
        }
    }
}

// MARK: - Tableau Pile

struct TableauPile: View {
    let cards: [SolitaireViewModel.Card]
    let pileIndex: Int
    let onCardTap: (Int) -> Void

    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [3]))
                .frame(height: 200)

            VStack(spacing: 0) {
                ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                    SolitaireCardView(card: card, isFaceUp: card.isFaceUp)
                        .frame(height: 30)
                        .offset(y: CGFloat(index) * 25)
                        .onTapGesture {
                            onCardTap(index)
                        }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
}

#Preview {
    SolitaireView()
}
