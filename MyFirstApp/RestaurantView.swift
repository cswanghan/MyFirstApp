//
//  RestaurantView.swift
//  MyFirstApp
//
//  Restaurant Management Game View
//

import SwiftUI

struct RestaurantView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = RestaurantViewModel()

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.orange.opacity(0.4), Color.orange.opacity(0.1)],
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

                    // Orders section
                    ordersSection
                        .padding(.horizontal, 16)
                        .padding(.top, 16)

                    // Chefs section
                    chefsSection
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

            Text("餐厅经营")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Color.clear.frame(width: 20, height: 20)
        }
        .padding(.bottom, 8)
    }

    private var statsView: some View {
        HStack(spacing: 16) {
            statItem(title: "资金", value: "\(viewModel.money)", icon: "dollarsign.circle.fill", color: .yellow)
            statItem(title: "声望", value: "\(viewModel.reputation)", icon: "star.fill", color: .orange)
            statItem(title: "天数", value: "\(viewModel.day)", icon: "calendar", color: .blue)
            statItem(title: "顾客", value: "\(viewModel.customersServed)", icon: "person.2.fill", color: .green)
        }
        .padding()
        .background(Color.black.opacity(0.3))
        .cornerRadius(12)
    }

    private func statItem(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
    }

    private var ordersSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("订单")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)

            if viewModel.orders.isEmpty {
                Text("等待新订单...")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.orders) { order in
                            orderCard(order)
                        }
                    }
                }
            }
        }
    }

    private func orderCard(_ order: Order) -> some View {
        VStack(spacing: 8) {
            Image(systemName: order.dish.icon)
                .font(.system(size: 30))
                .foregroundColor(order.dish.color)

            Text(order.dish.rawValue)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)

            if order.isReady {
                Text("已做好")
                    .font(.system(size: 12))
                    .foregroundColor(.green)
            } else {
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 10))
                    Text("\(order.remainingTime)s")
                        .font(.system(size: 12))
                }
                .foregroundColor(order.remainingTime < 5 ? .red : .white.opacity(0.7))
            }

            if order.isReady {
                Button(action: { viewModel.deliverOrder(order) }) {
                    Text("上菜")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(Color.green)
                        .cornerRadius(15)
                }
            } else {
                Button(action: { viewModel.assignChef(to: order) }) {
                    Text("开始")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(Color.blue)
                        .cornerRadius(15)
                }
            }

            Button(action: { viewModel.dismissOrder(order) }) {
                Image(systemName: "xmark.circle")
                    .font(.system(size: 14))
                    .foregroundColor(.red.opacity(0.7))
            }
        }
        .padding()
        .background(Color.black.opacity(0.3))
        .cornerRadius(12)
        .frame(width: 110)
    }

    private var chefsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("厨师")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.chefs) { chef in
                        chefCard(chef)
                    }
                }
            }
        }
    }

    private func chefCard(_ chef: Chef) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "person.fill")
                .font(.system(size: 30))
                .foregroundColor(chef.isBusy ? .red : .green)

            Text(chef.name)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)

            Text("技能: \(chef.skill)%")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.7))

            if chef.isBusy {
                ProgressView(value: Double(chef.progress), total: 100)
                    .progressViewStyle(LinearProgressViewStyle(tint: .yellow))
                    .frame(width: 80)

                if let dish = chef.currentDish {
                    Text(dish.rawValue)
                        .font(.system(size: 10))
                        .foregroundColor(.yellow)
                }
            } else {
                Text("空闲")
                    .font(.system(size: 12))
                    .foregroundColor(.green)
            }
        }
        .padding()
        .background(Color.black.opacity(0.3))
        .cornerRadius(12)
        .frame(width: 110)
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button(action: { viewModel.hireChef() }) {
                VStack(spacing: 4) {
                    Image(systemName: "person.badge.plus")
                        .font(.system(size: 20))
                    Text("雇厨师")
                        .font(.system(size: 12))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.purple)
                .cornerRadius(10)
            }

            Button(action: { viewModel.trainChef() }) {
                VStack(spacing: 4) {
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 20))
                    Text("培训")
                        .font(.system(size: 12))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.blue)
                .cornerRadius(10)
            }

            Button(action: { viewModel.upgradeKitchen() }) {
                VStack(spacing: 4) {
                    Image(systemName: "hammer.fill")
                        .font(.system(size: 20))
                    Text("升级")
                        .font(.system(size: 12))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.orange)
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

                    Text("餐厅倒闭")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Text("最终声望: \(viewModel.reputation)")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.8))

                    Text("服务顾客: \(viewModel.customersServed) 位")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                } else {
                    Image(systemName: "fork.knife")
                        .font(.system(size: 60))
                        .foregroundColor(.orange)

                    Text("餐厅经营")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Text("接收订单，指派厨师\n上菜获得收益！")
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
                    .background(Color.orange)
                    .cornerRadius(25)
                }
            }
        }
    }
}

#Preview {
    RestaurantView()
}
