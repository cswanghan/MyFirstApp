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
                    Text(L("app.name"))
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
                    Text(L("about.description"))
                        .font(.system(size: 15))
                        .foregroundColor(ThemeManager.shared.secondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    Spacer()
                        .frame(height: 20)

                    // Creator info
                    VStack(spacing: 8) {
                        Text(L("about.creator"))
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
                            Text(L("about.feedback"))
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
            .navigationTitle(L("about.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L("about.back")) {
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
