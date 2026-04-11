//
//  HotelView.swift
//  MyFirstApp
//
//  Hotel Management Game View
//

import SwiftUI

struct HotelView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = HotelViewModel()

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.blue.opacity(0.3), Color.blue.opacity(0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Stats
                    statsView
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Rooms
                    roomsSection
                        .padding(.horizontal, 16)
                        .padding(.top, 16)

                    Spacer()

                    // Action buttons
                    actionButtons
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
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
                            .padding(.bottom, 150)
                    }
                }

                // Start/Game Over overlay
                if !viewModel.gameStarted || viewModel.gameOver {
                    overlayView
                }
            }
        }
    }

    private var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }

            Spacer()

            Text("酒店经营")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Color.clear.frame(width: 20, height: 20)
        }
        .padding(.bottom, 8)
    }

    private var statsView: some View {
        HStack(spacing: 12) {
            statItem(title: "资金", value: "\(viewModel.money)", icon: "dollarsign.circle.fill", color: .yellow)
            statItem(title: "声望", value: "\(viewModel.reputation)", icon: "star.fill", color: .orange)
            statItem(title: "天数", value: "\(viewModel.day)", icon: "calendar", color: .blue)
            statItem(title: "入住率", value: "\(Int(viewModel.getOccupancyRate()))%", icon: "person.fill", color: .green)
        }
        .padding()
        .background(Color.black.opacity(0.3))
        .cornerRadius(12)
    }

    private func statItem(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
    }

    private var roomsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("房间")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)

                Spacer()

                Text("总收入: \(viewModel.getTotalIncome())元/天")
                    .font(.system(size: 12))
                    .foregroundColor(.yellow)
            }

            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(viewModel.rooms) { room in
                        roomCard(room)
                    }
                }
            }
        }
    }

    private func roomCard(_ room: Room) -> some View {
        VStack(spacing: 6) {
            Image(systemName: room.type.icon)
                .font(.system(size: 24))
                .foregroundColor(room.isOccupied ? .red : room.type.color)

            Text(room.type.rawValue)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white)

            if room.isOccupied {
                Text(room.guestName)
                    .font(.system(size: 10))
                    .foregroundColor(.yellow)

                Text("住 \(room.daysRemaining) 天")
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.7))
            } else {
                HStack(spacing: 2) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 8))
                    Text("\(room.cleanliness)%")
                        .font(.system(size: 10))
                }
                .foregroundColor(room.cleanliness < 50 ? .red : .green)

                HStack(spacing: 8) {
                    Button(action: { viewModel.cleanRoom(room) }) {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 12))
                            .foregroundColor(.white)
                            .padding(6)
                            .background(Color.green)
                            .cornerRadius(4)
                    }

                    if room.type != .presidential {
                        Button(action: { viewModel.upgradeRoom(room) }) {
                            Image(systemName: "arrow.up.circle")
                                .font(.system(size: 12))
                                .foregroundColor(.white)
                                .padding(6)
                                .background(Color.orange)
                                .cornerRadius(4)
                        }
                    }
                }
            }

            Text("¥\(room.type.price)/晚")
                .font(.system(size: 9))
                .foregroundColor(.yellow)
        }
        .padding(10)
        .frame(width: 100)
        .background(room.isOccupied ? Color.red.opacity(0.2) : Color.black.opacity(0.3))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(room.isOccupied ? Color.red : room.type.color.opacity(0.5), lineWidth: 1)
        )
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button(action: { viewModel.buildNewRoom() }) {
                VStack(spacing: 4) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                    Text("新建房间")
                        .font(.system(size: 12))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.blue)
                .cornerRadius(10)
            }

            Button(action: { viewModel.advertise() }) {
                VStack(spacing: 4) {
                    Image(systemName: "megaphone.fill")
                        .font(.system(size: 20))
                    Text("宣传")
                        .font(.system(size: 12))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.purple)
                .cornerRadius(10)
            }
        }
    }

    private var overlayView: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                if viewModel.gameOver {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.red)

                    Text("酒店破产")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Text("最终资金: ¥\(viewModel.money)")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.8))

                    Text("服务客人: \(viewModel.guestsServed) 位")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                } else {
                    Image(systemName: "bed.double.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)

                    Text("酒店经营")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Text("管理房间，接待客人\n打造豪华酒店！")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }

                Button(action: { viewModel.startGame() }) {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("开始营业")
                    }
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 14)
                    .background(Color.blue)
                    .cornerRadius(25)
                }
            }
        }
    }
}

#Preview {
    HotelView()
}
