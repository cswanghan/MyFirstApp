//
//  ThemeSelectorView.swift
//  MyFirstApp
//
//  Theme selection view
//

import SwiftUI

struct ThemeSelectorView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var themeManager = ThemeManager.shared

    var body: some View {
        ZStack {
            ThemeManager.shared.mainBackground
                .ignoresSafeArea()

            VStack(spacing: 24) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(ThemeManager.shared.primaryText)
                    }

                    Spacer()

                    Text("选择主题")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(ThemeManager.shared.primaryText)

                    Spacer()

                    Color.clear
                        .frame(width: 44, height: 44)
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)

                // Theme Options
                VStack(spacing: 16) {
                    ForEach(ThemeType.allCases) { theme in
                        ThemeCard(theme: theme, isSelected: themeManager.currentTheme == theme) {
                            themeManager.currentTheme = theme
                            dismiss()
                        }
                    }
                }
                .padding(.horizontal, 16)

                Spacer()
            }
        }
    }
}

// MARK: - Theme Card
struct ThemeCard: View {
    let theme: ThemeType
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Icon with theme color
                ZStack {
                    Circle()
                        .fill(themeColor)
                        .frame(width: 50, height: 50)

                    Image(systemName: theme.icon)
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                }

                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(theme.rawValue)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(ThemeManager.shared.primaryText)

                    Text(theme.description)
                        .font(.system(size: 14))
                        .foregroundColor(ThemeManager.shared.secondaryText)
                }

                Spacer()

                // Checkmark
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(themeColor)
                }
            }
            .padding(16)
            .background(ThemeManager.shared.cardBackground)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? themeColor : Color.clear, lineWidth: 2)
            )
            .shadow(color: themeColor.opacity(isSelected ? 0.3 : 0), radius: 8)
        }
    }

    private var themeColor: Color {
        switch theme {
        case .cyberpunk: return Color(red: 1.0, green: 0.0, blue: 1.0)
        case .minimal: return Color(red: 0.0, green: 0.48, blue: 1.0)
        case .neon: return Color(red: 0.0, green: 1.0, blue: 0.53)
        }
    }
}

#Preview {
    ThemeSelectorView()
}
