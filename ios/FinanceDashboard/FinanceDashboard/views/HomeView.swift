import SwiftUI

struct HomeView: View {
    @State private var selectedTab: FinanceTab = .dashboard
    @State private var isSettingsPresented = false

    var body: some View {
        NavigationStack {
            TabView(selection: $selectedTab) {
                DashboardView()
                    .tabItem {
                        Image(systemName: "square.grid.2x2.fill")
                        Text("Dashboard")
                    }
                    .tag(FinanceTab.dashboard)

                AccountsView()
                    .tabItem {
                        Image(systemName: "building.columns")
                        Text("Accounts")
                    }
                    .tag(FinanceTab.accounts)

                SpendingView()
                    .tabItem {
                        Image(systemName: "chart.pie.fill")
                        Text("Spending")
                    }
                    .tag(FinanceTab.spending)

                IncomeView()
                    .tabItem {
                        Image(systemName: "arrow.down.left.circle.fill")
                        Text("Income")
                    }
                    .tag(FinanceTab.income)
            }
            .tint(.white)
            .toolbar(.visible, for: .tabBar)
            .toolbarBackground(.indigo, for: .tabBar)
            .toolbarBackground(.visible, for: .tabBar)
            .toolbarColorScheme(.dark, for: .tabBar)
            .navigationTitle(selectedTab.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isSettingsPresented = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .tint(.indigo)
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
