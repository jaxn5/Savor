import SwiftUI

struct SpendingView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                MonthlyTotalCard(
                    title: "Spending this month",
                    amount: "$0.00",
                    detail: "Your spending summary will update when transactions sync."
                )

                SectionHeading(title: "Spending by category")
                EmptyStateCard(
                    symbol: "chart.pie",
                    title: "No spending data yet",
                    detail: "Connect an account to see where your money goes."
                )

                SectionHeading(title: "Transactions")
                EmptyStateCard(
                    symbol: "list.bullet.rectangle",
                    title: "No transactions yet",
                    detail: "Your transactions will appear here after syncing."
                )
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }
}
