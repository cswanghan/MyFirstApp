//
//  MyFirstAppApp.swift
//  MyFirstApp
//
//  Main app entry point
//

import SwiftUI

@main
struct MyFirstAppApp: App {
    @StateObject private var localization = LocalizationManager.shared

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(\.locale, localization.locale)
        }
    }
}
