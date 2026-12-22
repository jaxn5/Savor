import SwiftUI

struct DashboardView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Good morning")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                BalanceCard()

                HStack(spacing: 12) {
                    SummaryTile(
                        title: "Spent this month",
                        amount: "$0.00",
                        symbol: "chart.pie.fill"
                    )
                    SummaryTile(
                        title: "Income this month",
                        amount: "$0.00",
                        symbol: "arrow.down.left"
                    )
                }

                SectionHeading(title: "Recent transactions")
                EmptyStateCard(
                    symbol: "arrow.left.arrow.right",
                    title: "No transactions yet",
                    detail: "Transactions will appear here after an account is connected and synced."
                )
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }
}

private struct BalanceCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("TOTAL BALANCE")
                .font(.caption.weight(.semibold))
                .tracking(0.8)
                .foregroundStyle(.white.opacity(0.8))

            Text("$0.00")
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(.white)

            Text("Connect an account to see your balances.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(
            LinearGradient(
                colors: [.indigo, .blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 22)
        )
    }
}

private struct SummaryTile: View {
    let title: String
    let amount: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(.indigo)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(amount)
                .font(.title3.bold())
        }
        .frame(maxWidth: .infinity, minHeight: 100, alignment: .leading)
        .padding(16)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 18)
        )
    }
}
