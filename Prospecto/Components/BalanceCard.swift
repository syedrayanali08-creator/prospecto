import SwiftUI

struct BalanceCard: View {
    let totalCost: Double
    let osapLoan: Double
    let remainingBalance: Double

    private var currencyFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "CAD"
        return formatter
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Funding Overview")
                .font(Typography.sectionTitle)

            VStack(spacing: 12) {
                row(
                    title: "Total Cost",
                    amount: totalCost,
                    color: .primary
                )

                row(
                    title: "OSAP Loan",
                    amount: osapLoan,
                    color: .green
                )

                row(
                    title: "Remaining Balance",
                    amount: remainingBalance,
                    color: .red
                )
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 18, x: 0, y: 10)
        )
    }

    private func row(title: String, amount: Double, color: Color) -> some View {
        HStack {
            Text(title)
                .font(Typography.bodyText)
                .foregroundColor(.secondary)

            Spacer()

            Text(currencyFormatter.string(from: NSNumber(value: amount)) ?? "$0")
                .font(Typography.headline)
                .foregroundColor(color)
        }
    }
}

#Preview {
    BalanceCard(
        totalCost: 24000,
        osapLoan: 15000,
        remainingBalance: 9000
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

