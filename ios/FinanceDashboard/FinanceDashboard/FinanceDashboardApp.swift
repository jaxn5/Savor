//
//  FinanceDashboardApp.swift
//  FinanceDashboard
//
//  Created by Buster Henderson on 12/22/26.
//

import SwiftUI

@main
struct FinanceDashboardApp: App {
    @StateObject private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(authViewModel)
        }
    }
}
