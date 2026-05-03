import SwiftUI

struct StatusBadge: View {
    let status: String

    private var color: Color {
        switch status {
        case "Draft": return .gray
        case "Sent", "Estimate Sent", "Invoice Sent": return .blue
        case "Approved", "Paid", "Completed": return .green
        case "In Progress": return .orange
        case "Overdue", "Declined": return .red
        case "Viewed": return .purple
        case "Expired", "Cancelled": return .gray
        default: return .gray
        }
    }

    var body: some View {
        Text(status)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}
