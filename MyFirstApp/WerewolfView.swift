//
//  WerewolfView.swift
//  MyFirstApp
//
//  Werewolf Game View
//

import SwiftUI

struct WerewolfView: View {
    @StateObject private var viewModel = WerewolfViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.appMainBackground
                .ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                headerView

                // Player role
                playerRoleView

                // Message
                messageView

                // Players grid
                playersGrid

                Spacer()

                // Controls
                controlsView
            }
            .padding()
        }
        .alert("游戏结束", isPresented: $viewModel.showGameOver) {
            Button("再来一局") {
                viewModel.restart()
            }
        } message: {
            Text(viewModel.winner)
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primaryText)
                    .frame(width: 44, height: 44)
            }

            Spacer()

            Text("狼人杀")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primaryText)

            Spacer()

            Button(action: {
                viewModel.showInfo = true
            }) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(ThemeManager.shared.accentColor)
                    .frame(width: 44, height: 44)
            }
        }
    }

    // MARK: - Player Role

    private var playerRoleView: some View {
        HStack(spacing: 12) {
            Image(systemName: roleIcon(for: viewModel.playerRole))
                .font(.system(size: 24))
                .foregroundColor(roleColor(for: viewModel.playerRole))

            VStack(alignment: .leading, spacing: 2) {
                Text("你的身份: \(viewModel.playerRole.rawValue)")
                    .font(.headline)
                    .foregroundColor(.primaryText)

                Text(viewModel.playerRole.roleDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }

    private func roleIcon(for role: PlayerRole) -> String {
        role.icon
    }

    private func roleColor(for role: PlayerRole) -> Color {
        switch role {
        case .werewolf:
            return .purple
        case .villager:
            return .green
        case .witch:
            return .pink
        case .prophet:
            return .blue
        case .hunter:
            return .orange
        case .guardian:
            return .cyan
        }
    }

    // MARK: - Message

    private var messageView: some View {
        Text(viewModel.message)
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(.primaryText)
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity)
            .background(ThemeManager.shared.secondaryButtonBackground)
            .cornerRadius(8)
    }

    // MARK: - Players Grid

    private var playersGrid: some View {
        let columns = [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ]

        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(0..<viewModel.players.count, id: \.self) { index in
                playerCard(index: index)
            }
        }
    }

    private func playerCard(index: Int) -> some View {
        let player = viewModel.players[index]

        return VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(player.isAlive ? roleColor(for: player.role).opacity(0.3) : Color.gray.opacity(0.3))
                    .frame(width: 50, height: 50)

                if player.isRevealed {
                    Image(systemName: player.icon)
                        .font(.system(size: 24))
                        .foregroundColor(player.isAlive ? roleColor(for: player.role) : .gray)
                } else {
                    Image(systemName: "questionmark")
                        .font(.system(size: 24))
                        .foregroundColor(.gray)
                }

                if !player.isAlive {
                    Circle()
                        .stroke(Color.red, lineWidth: 2)
                        .frame(width: 50, height: 50)
                }
            }

            Text(player.name)
                .font(.caption)
                .foregroundColor(player.isAlive ? .primaryText : .gray)

            if player.isAlive && player.voteCount > 0 {
                Text("\(player.voteCount)票")
                    .font(.caption2)
                    .foregroundColor(.orange)
            }
        }
        .onTapGesture {
            if viewModel.currentPhase == .voting && player.isAlive {
                viewModel.vote(for: index)
            }
        }
        .opacity(player.isAlive ? 1 : 0.6)
    }

    // MARK: - Controls

    private var controlsView: some View {
        HStack(spacing: 12) {
            Button(action: {
                viewModel.startNight()
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "moon.fill")
                    Text("天黑")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(viewModel.currentPhase == .day ? ThemeManager.shared.buttonBackground : Color.gray)
                .cornerRadius(GameConstants.buttonCornerRadius)
            }
            .disabled(viewModel.currentPhase != .day)

            Button(action: {
                viewModel.startVoting()
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "hand.raised.fill")
                    Text("投票")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(ThemeManager.shared.secondaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(ThemeManager.shared.secondaryButtonBackground)
                .cornerRadius(GameConstants.buttonCornerRadius)
            }
            .disabled(viewModel.currentPhase != .day && viewModel.currentPhase != .discussion)

            Button(action: {
                viewModel.restart()
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.counterclockwise")
                    Text("重置")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(ThemeManager.shared.secondaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(ThemeManager.shared.secondaryButtonBackground)
                .cornerRadius(GameConstants.buttonCornerRadius)
            }
        }
    }
}

#Preview {
    WerewolfView()
}
