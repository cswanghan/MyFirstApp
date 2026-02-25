//
//  HomeView.swift
//  MyFirstApp
//
//  Home screen with game list
//

import SwiftUI

struct HomeView: View {
    @State private var selectedGame: GameType?
    @State private var showSettings = false
    @State private var showThemeSelector = false
    @State private var showAbout = false
    @State private var navigationPath = NavigationPath()

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ZStack {
                Color.appMainBackground
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView

                    // Game Grid
                    gameGridView
                        .padding(.horizontal, 20)
                        .padding(.top, 20)

                    Spacer()

                    // Settings button
                    settingsButton
                        .padding(.horizontal, 40)
                        .padding(.bottom, 16)
                }
                .navigationDestination(for: GameType.self) { gameType in
                    gameDestinationView(for: gameType)
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showThemeSelector) {
                ThemeSelectorView()
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Text("小游戏合集")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(ThemeManager.shared.primaryText)

            Spacer()

            // Theme button
            Button(action: { showThemeSelector = true }) {
                Image(systemName: "paintpalette.fill")
                    .font(.system(size: 20))
                    .foregroundColor(ThemeManager.shared.accentColor)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }

    // MARK: - Game Grid

    private var gameGridView: some View {
        let columns = [
            GridItem(.flexible(), spacing: 14),
            GridItem(.flexible(), spacing: 14)
        ]

        return ScrollView {
            LazyVGrid(columns: columns, spacing: 14) {
            // Row 1
            NavigationLink(value: GameType.game2048) {
                GameCardView(gameType: .game2048)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.sudoku) {
                GameCardView(gameType: .sudoku)
            }
            .buttonStyle(PlainButtonStyle())

            // Row 2
            NavigationLink(value: GameType.puzzle) {
                GameCardView(gameType: .puzzle)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.memory) {
                GameCardView(gameType: .memory)
            }
            .buttonStyle(PlainButtonStyle())

            // Row 3
            NavigationLink(value: GameType.match3) {
                GameCardView(gameType: .match3)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.breakout) {
                GameCardView(gameType: .breakout)
            }
            .buttonStyle(PlainButtonStyle())

            // Row 4
            NavigationLink(value: GameType.pinball) {
                GameCardView(gameType: .pinball)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.catching) {
                GameCardView(gameType: .catching)
            }
            .buttonStyle(PlainButtonStyle())

            // Row 5
            NavigationLink(value: GameType.shooter) {
                GameCardView(gameType: .shooter)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.minesweeper) {
                GameCardView(gameType: .minesweeper)
            }
            .buttonStyle(PlainButtonStyle())

            // Row 6
            NavigationLink(value: GameType.tetris) {
                GameCardView(gameType: .tetris)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.snake) {
                GameCardView(gameType: .snake)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.gomoku) {
                GameCardView(gameType: .gomoku)
            }
            .buttonStyle(PlainButtonStyle())

            // Row 7 - New games
            NavigationLink(value: GameType.submarine) {
                GameCardView(gameType: .submarine)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.kungfu) {
                GameCardView(gameType: .kungfu)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.maze) {
                GameCardView(gameType: .maze)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.sudokuAdvanced) {
                GameCardView(gameType: .sudokuAdvanced)
            }
            .buttonStyle(PlainButtonStyle())

            // Row 8 - More games
            NavigationLink(value: GameType.popStar) {
                GameCardView(gameType: .popStar)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.diamond) {
                GameCardView(gameType: .diamond)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.jewel) {
                GameCardView(gameType: .jewel)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.iceFire) {
                GameCardView(gameType: .iceFire)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.mario) {
                GameCardView(gameType: .mario)
            }
            .buttonStyle(PlainButtonStyle())

            // Row 9 - New games
            NavigationLink(value: GameType.fighting) {
                GameCardView(gameType: .fighting)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.thunderShooter) {
                GameCardView(gameType: .thunderShooter)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.carrotDefense) {
                GameCardView(gameType: .carrotDefense)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.sokoban) {
                GameCardView(gameType: .sokoban)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.plantsVsZombies) {
                GameCardView(gameType: .plantsVsZombies)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.airplaneBattle) {
                GameCardView(gameType: .airplaneBattle)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.tankBattle) {
                GameCardView(gameType: .tankBattle)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.threeKingdoms) {
                GameCardView(gameType: .threeKingdoms)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.cityBuilding) {
                GameCardView(gameType: .cityBuilding)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.restaurant) {
                GameCardView(gameType: .restaurant)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.hotel) {
                GameCardView(gameType: .hotel)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.match3Advanced) {
                GameCardView(gameType: .match3Advanced)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.fruitNinja) {
                GameCardView(gameType: .fruitNinja)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.connect) {
                GameCardView(gameType: .connect)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.pairMatching) {
                GameCardView(gameType: .pairMatching)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.solitaire) {
                GameCardView(gameType: .solitaire)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.freeCell) {
                GameCardView(gameType: .freeCell)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.skiing) {
                GameCardView(gameType: .skiing)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.racing) {
                GameCardView(gameType: .racing)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.checkers) {
                GameCardView(gameType: .checkers)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.bubbleShooter) {
                GameCardView(gameType: .bubbleShooter)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.parkour) {
                GameCardView(gameType: .parkour)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.zuma) {
                GameCardView(gameType: .zuma)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.tetrisBattle) {
                GameCardView(gameType: .tetrisBattle)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.towerDefense) {
                GameCardView(gameType: .towerDefense)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.mining) {
                GameCardView(gameType: .mining)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.farm) {
                GameCardView(gameType: .farm)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.chineseChess) {
                GameCardView(gameType: .chineseChess)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.go) {
                GameCardView(gameType: .go)
            }
            .buttonStyle(PlainButtonStyle())

            // New games
            NavigationLink(value: GameType.threeKingdomsCard) {
                GameCardView(gameType: .threeKingdomsCard)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.werewolf) {
                GameCardView(gameType: .werewolf)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.game2048Challenge) {
                GameCardView(gameType: .game2048Challenge)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.game2048Classic) {
                GameCardView(gameType: .game2048Classic)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.sudokuMaster) {
                GameCardView(gameType: .sudokuMaster)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.numberSlidingPuzzle) {
                GameCardView(gameType: .numberSlidingPuzzle)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.starTrek) {
                GameCardView(gameType: .starTrek)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.pinballExpert) {
                GameCardView(gameType: .pinballExpert)
            }
            .buttonStyle(PlainButtonStyle())

            NavigationLink(value: GameType.blockElimination) {
                GameCardView(gameType: .blockElimination)
            }
            .buttonStyle(PlainButtonStyle())
        }
        }
    }

    // MARK: - Game Destination

    @ViewBuilder
    private func gameDestinationView(for gameType: GameType) -> some View {
        switch gameType {
        case .game2048:
            GameView()
        case .minesweeper:
            MinesweeperView()
        case .tetris:
            TetrisView()
        case .snake:
            SnakeView()
        case .sudoku:
            SudokuView()
        case .memory:
            MemoryView()
        case .match3:
            Match3View()
        case .breakout:
            BreakoutView()
        case .puzzle:
            PuzzleView()
        case .pinball:
            PinballView()
        case .catching:
            CatchingView()
        case .shooter:
            ShooterView()
        case .gomoku:
            GomokuView()
        case .connect:
            ConnectView()
        case .pairMatching:
            PairMatchingView()
        case .submarine:
            SubmarineView()
        case .kungfu:
            KungfuView()
        case .maze:
            MazeView()
        case .sudokuAdvanced:
            SudokuAdvancedView()
        case .popStar:
            PopStarView()
        case .diamond:
            DiamondView()
        case .jewel:
            JewelView()
        case .iceFire:
            IceFireView()
        case .mario:
            MarioView()
        case .fighting:
            FightingView()
        case .thunderShooter:
            ThunderShooterView()
        case .carrotDefense:
            CarrotDefenseView()
        case .sokoban:
            SokobanView()
        case .plantsVsZombies:
            PlantsVsZombiesView()
        case .airplaneBattle:
            AirplaneBattleView()
        case .tankBattle:
            TankBattleView()
        case .threeKingdoms:
            ThreeKingdomsView()
        case .cityBuilding:
            CityBuildingView()
        case .restaurant:
            RestaurantView()
        case .hotel:
            HotelView()
        case .match3Advanced:
            Match3AdvancedView()
        case .fruitNinja:
            FruitNinjaView()
        case .skiing:
            SkiView()
        case .klotski:
            KlotskiView()
        case .zuma:
            ZumaView()
        case .tetrisBattle:
            TetrisBattleView()
        case .towerDefense:
            TowerDefenseView()
        case .solitaire:
            SolitaireView()
        case .freeCell:
            FreeCellView()
        case .chineseChess:
            ChineseChessView()
        case .go:
            GoView()
        case .racing:
            RacingView()
        case .runner:
            RunnerView()
        case .snakeBattle:
            SnakeBattleView()
        case .mining:
            MiningView()
        case .farm:
            FarmView()
        case .threeKingdomsCard:
            ThreeKingdomsCardView()
        case .werewolf:
            WerewolfView()
        case .blockElimination:
            BlockEliminationView()
        case .game2048Challenge:
            Game2048ChallengeView()
        case .game2048Classic:
            Game2048ClassicView()
        case .sudokuMaster:
            SudokuMasterView()
        case .numberSlidingPuzzle:
            NumberSlidingPuzzleView()
        case .starTrek:
            StarTrekView()
        case .pinballExpert:
            PinballExpertView()
        case .bubbleShooter:
            BubbleShooterView()
        case .checkers:
            CheckersView()
        case .parkour:
            ParkourView()
        }
    }

    // MARK: - Settings Button

    private var settingsButton: some View {
        HStack(spacing: 12) {
            // About button
            Button(action: {
                showAbout = true
            }) {
                HStack {
                    Image(systemName: "info.circle.fill")
                    Text(L("home.about"))
                }
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(ThemeManager.shared.secondaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(ThemeManager.shared.secondaryButtonBackground)
                .cornerRadius(GameConstants.buttonCornerRadius)
            }

            // Settings button
            Button(action: {
                showSettings = true
            }) {
                HStack {
                    Image(systemName: "gearshape.fill")
                    Text(L("home.settings"))
                }
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(ThemeManager.shared.secondaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(ThemeManager.shared.secondaryButtonBackground)
                .cornerRadius(GameConstants.buttonCornerRadius)
            }
        }
    }
}

// MARK: - Game Card View

struct GameCardView: View {
    let gameType: GameType
    private let iconSize: CGFloat = 44

    var body: some View {
        VStack(spacing: 10) {
            // 统一icon尺寸，确保所有卡片icon大小一致
            Image(systemName: gameType.icon)
                .font(.system(size: 36))
                .foregroundColor(.white)
                .frame(width: iconSize, height: iconSize)
                .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)

            Text(gameType.rawValue)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            Text(gameType.description)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.75))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 12)
        .background(cardBackgroundColor)
        .cornerRadius(16)
        .shadow(color: cardShadowColor, radius: 8, x: 0, y: 4)
    }

    private var cardShadowColor: Color {
        cardBackgroundColor.opacity(0.4)
    }

    private var cardBackgroundColor: Color {
        switch gameType {
        case .game2048:
            return Color(red: 0.56, green: 0.48, blue: 0.40)
        case .sudoku:
            return Color(red: 0.36, green: 0.48, blue: 0.92)
        case .snake:
            return Color(red: 0.20, green: 0.78, blue: 0.35)
        case .tetris:
            return Color(red: 1.0, green: 0.42, blue: 0.42)
        case .minesweeper:
            return Color(red: 1.0, green: 0.23, blue: 0.19)
        case .memory:
            return Color(red: 0.69, green: 0.32, blue: 0.87)
        case .match3:
            return Color(red: 1.0, green: 0.58, blue: 0.0)
        case .breakout:
            return Color(red: 0.35, green: 0.34, blue: 0.84)
        case .puzzle:
            return Color(red: 1.0, green: 0.18, blue: 0.33)
        case .pinball:
            return Color(red: 0.19, green: 0.69, blue: 0.78)
        case .catching:
            return Color(red: 1.0, green: 0.84, blue: 0.04)
        case .shooter:
            return Color(red: 1.0, green: 0.22, blue: 0.37)
        case .gomoku:
            return Color(red: 0.36, green: 0.48, blue: 0.92)
        case .submarine:
            return Color(red: 0.0, green: 0.48, blue: 1.0)
        case .kungfu:
            return Color(red: 1.0, green: 0.34, blue: 0.13)
        case .maze:
            return Color(red: 0.30, green: 0.69, blue: 0.31)
        case .sudokuAdvanced:
            return Color(red: 0.61, green: 0.15, blue: 0.69)
        case .popStar:
            return Color(red: 1.0, green: 0.84, blue: 0.0)
        case .diamond:
            return Color(red: 0.0, green: 0.81, blue: 0.82)
        case .jewel:
            return Color(red: 0.60, green: 0.20, blue: 0.80)
        case .iceFire:
            return Color(red: 0.0, green: 0.75, blue: 1.0)
        case .mario:
            return Color(red: 1.0, green: 0.0, blue: 0.0)
        case .fighting:
            return Color(red: 1.0, green: 0.27, blue: 0.0)
        case .thunderShooter:
            return Color(red: 1.0, green: 0.84, blue: 0.0)
        case .carrotDefense:
            return Color(red: 1.0, green: 0.55, blue: 0.0)
        case .sokoban:
            return Color(red: 0.55, green: 0.27, blue: 0.07)
        case .plantsVsZombies:
            return Color(red: 0.13, green: 0.55, blue: 0.13)
        case .airplaneBattle:
            return Color(red: 0.12, green: 0.56, blue: 1.0)
        case .tankBattle:
            return Color(red: 0.18, green: 0.55, blue: 0.34)
        case .threeKingdoms:
            return Color(red: 0.85, green: 0.65, blue: 0.13)
        case .cityBuilding:
            return Color(red: 0.20, green: 0.80, blue: 0.20)
        case .restaurant:
            return Color(red: 1.0, green: 0.39, blue: 0.28)
        case .hotel:
            return Color(red: 0.26, green: 0.41, blue: 0.88)
        case .match3Advanced:
            return Color(red: 1.0, green: 0.08, blue: 0.58)
        case .fruitNinja:
            return Color(red: 0.49, green: 0.99, blue: 0.0)
        case .connect:
            return Color(red: 0.24, green: 0.71, blue: 0.85)
        case .skiing:
            return Color(red: 0.53, green: 0.81, blue: 0.92)
        case .racing:
            return Color(red: 1.0, green: 0.27, blue: 0.27)
        case .checkers:
            return Color(red: 0.55, green: 0.27, blue: 0.07)
        case .parkour:
            return Color(red: 1.0, green: 0.55, blue: 0.0)
        case .zuma:
            return Color(red: 1.0, green: 0.4, blue: 0.2)
        case .klotski:
            return Color(red: 0.55, green: 0.27, blue: 0.07)
        case .tetrisBattle:
            return Color(red: 0.61, green: 0.35, blue: 0.71)
        case .towerDefense:
            return Color(red: 0.16, green: 0.55, blue: 0.34)
        case .solitaire:
            return Color(red: 0.13, green: 0.59, blue: 0.33)
        case .freeCell:
            return Color(red: 0.13, green: 0.59, blue: 0.95)
        case .pairMatching:
            return Color(red: 1.0, green: 0.25, blue: 0.51)
        case .runner:
            return Color(red: 0.20, green: 0.80, blue: 0.20)
        case .snakeBattle:
            return Color(red: 0.0, green: 1.0, blue: 0.5)
        case .chineseChess:
            return Color(red: 0.55, green: 0.27, blue: 0.07)
        case .go:
            return Color(red: 0.18, green: 0.31, blue: 0.31)
        case .threeKingdomsCard:
            return Color(red: 0.85, green: 0.65, blue: 0.13)
        case .werewolf:
            return Color(red: 0.29, green: 0.0, blue: 0.51)
        case .game2048Challenge:
            return Color(red: 1.0, green: 0.42, blue: 0.42)
        case .game2048Classic:
            return Color(red: 0.56, green: 0.48, blue: 0.40)
        case .pinballExpert:
            return Color(red: 0.19, green: 0.69, blue: 0.78)
        case .starTrek:
            return Color(red: 0.0, green: 0.45, blue: 0.73)
        case .blockElimination:
            return Color(red: 0.40, green: 0.60, blue: 0.80)
        case .mining:
            return Color(red: 0.55, green: 0.47, blue: 0.33)
        case .farm:
            return Color(red: 0.34, green: 0.68, blue: 0.28)
        case .sudokuMaster:
            return Color(red: 0.61, green: 0.15, blue: 0.69)
        case .numberSlidingPuzzle:
            return Color(red: 0.55, green: 0.27, blue: 0.07)
        case .bubbleShooter:
            return Color(red: 0.61, green: 0.35, blue: 0.71)
        }
    }
}

#Preview {
    HomeView()
}
