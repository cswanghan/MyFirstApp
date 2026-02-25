//
//  AboutView.swift
//  MyFirstApp
//
//  About page with app version, creator info, and contact email
//

import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    // App version from bundle
    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "v\(version) (\(build))"
    }

    // Creator info
    private let creatorName = "HanWang"
    private let creatorEmail = "hanwang@example.com"
    private let appDescription = "汇集多种经典小游戏的合集，包括休闲益智、棋牌桌游、动作射击等多种类型。"

    var body: some View {
        NavigationView {
            ZStack {
                Color.appMainBackground
                    .ignoresSafeArea()

                VStack(spacing: 32) {
                    Spacer()

                    // App icon
                    Image(systemName: "gamecontroller.fill")
                        .font(.system(size: 80))
                        .foregroundColor(ThemeManager.shared.accentColor)
                        .padding(.bottom, 8)

                    // App name
                    Text("小游戏合集")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(ThemeManager.shared.primaryText)

                    // Version
                    Text(appVersion)
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)

                    Divider()
                        .background(ThemeManager.shared.primaryText.opacity(0.2))
                        .padding(.horizontal, 40)

                    // Description
                    Text(appDescription)
                        .font(.system(size: 15))
                        .foregroundColor(ThemeManager.shared.secondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    Spacer()
                        .frame(height: 20)

                    // Creator info
                    VStack(spacing: 8) {
                        Text("制作者")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)

                        Text(creatorName)
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(ThemeManager.shared.primaryText)
                    }

                    Spacer()
                        .frame(height: 16)

                    // Contact email button
                    Button(action: {
                        if let url = URL(string: "mailto:\(creatorEmail)") {
                            UIApplication.shared.open(url)
                        }
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "envelope.fill")
                            Text("发送反馈")
                        }
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(ThemeManager.shared.buttonBackground)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 40)

                    Spacer()
                }
                .padding(.top, 40)
            }
            .navigationTitle("关于")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("返回") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AboutView()
}
