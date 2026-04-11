//
//  ThreeKingdomsView.swift
//  MyFirstApp
//
//  Three Kingdoms Game View
//

import SwiftUI

struct ThreeKingdomsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ThreeKingdomsViewModel()
    @State private var showGameInfo = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color(red: 0.2, green: 0.1, blue: 0.05), Color(red: 0.3, green: 0.15, blue: 0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Game content
                    if viewModel.gamePhase == .mainMenu {
                        mainMenuView
                    } else if viewModel.gamePhase == .cityView {
                        cityDetailView
                    }

                    Spacer()
                }

                // Message overlay
                if viewModel.showMessage {
                    VStack {
                        Spacer()
                        Text(viewModel.message)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(10)
                            .padding(.bottom, 100)
                    }
                    .transition(.opacity)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                viewModel.showMessage = false
                            }
                        }
                    }
                }
            }
        }
        .alert("游戏说明", isPresented: $showGameInfo) {
            Button("确定", role: .cancel) {}
        } message: {
            Text("三国志是一个策略经营游戏。你扮演曹操，招募武将、发展城市、征服天下！\n\n- 招募武将需要金币\n- 发展城市可以提升经济和人口\n- 进攻敌方城市可以扩张领土\n- 每回合结束时获得税收收入")
        }
    }

    private var headerView: some View {
        HStack {
            Button(action: {
                if viewModel.gamePhase == .cityView {
                    viewModel.gamePhase = .mainMenu
                    viewModel.selectedCity = nil
                } else {
                    dismiss()
                }
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }

            Spacer()

            Text("三国志")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button(action: { showGameInfo = true }) {
                Image(systemName: "info.circle")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
        }
        .padding(.bottom, 8)
    }

    private var mainMenuView: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Player stats
                playerStatsView
                    .padding(.horizontal, 16)

                // Action buttons
                actionButtonsView
                    .padding(.horizontal, 16)

                // Cities section
                citiesSection
                    .padding(.horizontal, 16)

                // Generals section
                generalsSection
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
            }
            .padding(.top, 16)
        }
    }

    private var playerStatsView: some View {
        HStack(spacing: 20) {
            VStack {
                Text("\(viewModel.gold)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.yellow)
                Text("金币")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
            }

            Divider()
                .frame(height: 40)
                .background(Color.white.opacity(0.3))

            VStack {
                Text("\(viewModel.turn)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                Text("回合")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
            }

            Divider()
                .frame(height: 40)
                .background(Color.white.opacity(0.3))

            VStack {
                Text("\(viewModel.getOwnedCities().count)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.green)
                Text("城池")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
            }

            Divider()
                .frame(height: 40)
                .background(Color.white.opacity(0.3))

            VStack {
                Text("\(viewModel.recruitedGenerals.count)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.orange)
                Text("武将")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .padding()
        .background(Color.black.opacity(0.3))
        .cornerRadius(12)
    }

    private var actionButtonsView: some View {
        HStack(spacing: 12) {
            Button(action: { viewModel.nextTurn() }) {
                HStack {
                    Image(systemName: "arrow.right.circle.fill")
                    Text("下一回合")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.blue)
                .cornerRadius(10)
            }

            Button(action: { viewModel.recruitRandomGeneral() }) {
                HStack {
                    Image(systemName: "person.badge.plus")
                    Text("招募武将")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.orange)
                .cornerRadius(10)
            }
        }
    }

    private var citiesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("城池")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(viewModel.cities) { city in
                    cityCard(city)
                }
            }
        }
    }

    private func cityCard(_ city: City) -> some View {
        let kingdomColor: Color = {
            switch city.kingdom {
            case .wei: return .red
            case .shu: return .green
            case .wu: return .blue
            case .neutral: return .gray
            }
        }()

        return Button(action: {
            viewModel.selectCity(city)
        }) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(city.name)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                    if city.isCapital {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.yellow)
                    }
                }

                HStack {
                    Circle()
                        .fill(kingdomColor)
                        .frame(width: 8, height: 8)
                    Text(city.kingdom.rawValue)
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.7))
                }

                HStack(spacing: 8) {
                    Label("\(city.population)", systemImage: "person.2.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.6))
                    Label("\(city.army)", systemImage: "shield.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(kingdomColor.opacity(0.3))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(kingdomColor, lineWidth: 1)
            )
        }
    }

    private var generalsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("可招募武将")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(viewModel.generals.filter { !$0.isRecruited }) { general in
                    generalCard(general)
                }
            }
        }
    }

    private func generalCard(_ general: General) -> some View {
        let cost = (general.power + general.intelligence) * 10

        return Button(action: {
            viewModel.recruitGeneral(general)
        }) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(general.name)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)

                    Spacer()

                    Text("\(cost)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.yellow)
                    Image(systemName: "coins")
                        .font(.system(size: 10))
                        .foregroundColor(.yellow)
                }

                Text(general.kingdom.rawValue)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.7))

                HStack(spacing: 8) {
                    Label("武力 \(general.power)", systemImage: "bolt.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.red)
                }

                HStack(spacing: 8) {
                    Label("智力 \(general.intelligence)", systemImage: "brain.head.profile")
                        .font(.system(size: 10))
                        .foregroundColor(.blue)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.black.opacity(0.3))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.orange, lineWidth: 1)
            )
        }
    }

    private var cityDetailView: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let city = viewModel.selectedCity {
                    // City info
                    VStack(spacing: 12) {
                        Text(city.name)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)

                        HStack(spacing: 20) {
                            statItem(title: "人口", value: "\(city.population)", icon: "person.2.fill")
                            statItem(title: "经济", value: "\(city.economy)", icon: "dollarsign.circle.fill")
                            statItem(title: "军队", value: "\(city.army)", icon: "shield.fill")
                            statItem(title: "防御", value: "\(city.defense)", icon: "lock.shield.fill")
                        }
                    }
                    .padding()
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(12)
                    .padding(.horizontal, 16)

                    // Actions
                    VStack(spacing: 12) {
                        Text("城池操作")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Button(action: { viewModel.developCity() }) {
                            HStack {
                                Image(systemName: "hammer.fill")
                                Text("发展城市 (200金币)")
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.green)
                            .cornerRadius(10)
                        }

                        Button(action: { viewModel.recruitSoldiers() }) {
                            HStack {
                                Image(systemName: "person.3.fill")
                                Text("征兵 (100金币)")
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.blue)
                            .cornerRadius(10)
                        }

                        if city.kingdom == .neutral || (city.kingdom != .wei && city.kingdom != .shu && city.kingdom != .wu) {
                            Button(action: { viewModel.attackCity(city) }) {
                                HStack {
                                    Image(systemName: "sword.fill")
                                    Text("进攻此城")
                                }
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.red)
                                .cornerRadius(10)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.top, 16)
        }
    }

    private func statItem(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.yellow)
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.7))
        }
    }
}

#Preview {
    ThreeKingdomsView()
}
