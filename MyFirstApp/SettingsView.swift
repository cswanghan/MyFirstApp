//
//  SettingsView.swift
//  MyFirstApp
//
//  Settings page
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var settings = SettingsManager.shared
    @ObservedObject private var localization = LocalizationManager.shared

    @State private var showResetConfirmation = false
    @State private var showLanguageSelector = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.appMainBackground
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Language setting
                    Button(action: {
                        showLanguageSelector = true
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "globe")
                                .font(.system(size: 20))
                                .foregroundColor(.primaryText)
                                .frame(width: 32)

                            Text(L("language.title"))
                                .font(.system(size: 17))
                                .foregroundColor(.primaryText)

                            Spacer()

                            Text(localization.currentLanguage.displayName)
                                .font(.system(size: 15))
                                .foregroundColor(.secondary)

                            Image(systemName: "chevron.right")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }

                    Divider()
                        .background(ThemeManager.shared.primaryText.opacity(0.2))
                        .padding(.horizontal, 16)

                    // Sound setting
                    SettingsRow(
                        icon: "speaker.wave.2.fill",
                        title: L("settings.sound"),
                        isOn: $settings.soundEnabled
                    )

                    Divider()
                        .background(ThemeManager.shared.primaryText.opacity(0.2))
                        .padding(.horizontal, 16)

                    // Vibration setting
                    SettingsRow(
                        icon: "iphone.radiowaves.left.and.right",
                        title: L("settings.vibration"),
                        isOn: $settings.vibrationEnabled
                    )

                    Divider()
                        .background(ThemeManager.shared.primaryText.opacity(0.2))
                        .padding(.horizontal, 16)

                    Spacer()
                        .frame(height: 32)

                    // Reset best score
                    Button(action: {
                        showResetConfirmation = true
                    }) {
                        VStack(spacing: 4) {
                            Text(L("settings.reset"))
                                .font(.system(size: 17, weight: .regular))
                                .foregroundColor(Color(red: 0.86, green: 0.21, blue: 0.27))

                            Text(L("settings.reset.confirm"))
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                    }

                    Spacer()
                }
            }
            .navigationTitle(L("settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L("common.back")) {
                        dismiss()
                    }
                }
            }
            .alert(L("settings.reset.message"), isPresented: $showResetConfirmation) {
                Button(L("settings.cancel"), role: .cancel) { }
                Button(L("settings.clear"), role: .destructive) {
                    settings.resetBestScore()
                }
            } message: {
                Text(L("settings.reset.confirm"))
            }
            .sheet(isPresented: $showLanguageSelector) {
                LanguageSelectorView()
            }
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.primaryText)
                .frame(width: 32)

            Text(title)
                .font(.system(size: 17))
                .foregroundColor(.primaryText)

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(ThemeManager.shared.buttonBackground)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

#Preview {
    SettingsView()
}
