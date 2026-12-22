import SwiftUI

struct HomeView: View {
    @State private var selectedTab: FinanceTab = .dashboard
    @State private var isSettingsPresented = false

    var body: some View {
        NavigationStack {
            TabView(selection: $selectedTab) {
                DashboardView()
                    .tabItem {
                        Label("Dashboard", systemImage: "square.grid.2x2")
                    }
                    .tag(FinanceTab.dashboard)

                AccountsView()
                    .tabItem {
                        Label("Accounts", systemImage: "building.columns")
                    }
                    .tag(FinanceTab.accounts)

                SpendingView()
                    .tabItem {
                        Label("Spending", systemImage: "chart.pie")
                    }
                    .tag(FinanceTab.spending)

                IncomeView()
                    .tabItem {
                        Label("Income", systemImage: "arrow.down.left")
                    }
                    .tag(FinanceTab.income)
            }
            .navigationTitle(selectedTab.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isSettingsPresented = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }
            }
        }
        .tint(.indigo)
        .sheet(isPresented: $isSettingsPresented) {
            SettingsView()
        }
    }
}

private enum FinanceTab: Hashable {
    case dashboard
    case accounts
    case spending
    case income

    var title: String {
        switch self {
        case .dashboard: return "Dashboard"
        case .accounts: return "Accounts"
        case .spending: return "Spending"
        case .income: return "Income"
        }
    }
}

#Preview {
    HomeView()
}
