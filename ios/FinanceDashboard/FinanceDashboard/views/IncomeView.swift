import SwiftUI

struct IncomeView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                MonthlyTotalCard(
                    title: "Income this month",
                    amount: "$0.00",
                    detail: "Income totals will update when transactions sync."
                )

                SectionHeading(title: "Income sources")
                EmptyStateCard(
                    symbol: "arrow.down.left",
                    title: "No income recorded yet",
                    detail: "Eligible deposits will appear here after an account is connected."
                )
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }
}
