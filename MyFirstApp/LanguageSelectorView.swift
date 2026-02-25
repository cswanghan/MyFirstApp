//
//  LanguageSelectorView.swift
//  MyFirstApp
//
//  Language selection view
//

import SwiftUI

struct LanguageSelectorView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var localization = LocalizationManager.shared

    var body: some View {
        NavigationView {
            ZStack {
                Color.appMainBackground
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(AppLanguage.allCases) { language in
                            languageRow(language: language)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
            }
            .navigationTitle(L("language.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L("common.back")) {
                        dismiss()
                    }
                }
            }
        }
    }

    private func languageRow(language: AppLanguage) -> some View {
        Button(action: {
            localization.currentLanguage = language
            dismiss()
        }) {
            HStack {
                Text(language.displayName)
                    .font(.system(size: 17))
                    .foregroundColor(ThemeManager.shared.primaryText)

                Spacer()

                if localization.currentLanguage == language {
                    Image(systemName: "checkmark")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(ThemeManager.shared.accentColor)
                }
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(ThemeManager.shared.secondaryButtonBackground)
            .cornerRadius(10)
        }
        .padding(.bottom, 8)
    }
}

#Preview {
    LanguageSelectorView()
}
