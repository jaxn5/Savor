import SwiftUI

struct AccountsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("See your connected accounts grouped by type.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                AccountCategoryCard(
                    title: "Bank accounts",
                    detail: "Checking and savings",
                    symbol: "building.columns"
                )
                AccountCategoryCard(
                    title: "Investments",
                    detail: "Brokerage and retirement",
                    symbol: "chart.line.uptrend.xyaxis"
                )
                AccountCategoryCard(
                    title: "Credit cards",
                    detail: "Balances and card activity",
                    symbol: "creditcard"
                )
                AccountCategoryCard(
                    title: "Loans",
                    detail: "Loan balances and details",
                    symbol: "house"
                )
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }
}

private struct AccountCategoryCard: View {
    let title: String
    let detail: String
    let symbol: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(.indigo)
                .frame(width: 42, height: 42)
                .background(.indigo.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("0 linked")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 18)
        )
    }
}
