import SwiftUI

struct ActivityView: View {
    let board: Board
    @ObservedObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    private var activities: [ActivityEntry] {
        board.activities ?? []
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: DS.Spacing.xxs) {
                    Text("Activity Log")
                        .font(.headline)
                    Text(board.title)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
            }
            .padding(DS.Spacing.xxl)

            Divider()

            if activities.isEmpty {
                EmptyStateView(
                    icon: "clock.arrow.circlepath",
                    title: "No activity yet",
                    subtitle: "Actions on this board will appear here."
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(activities) { entry in
                            activityRow(entry)
                        }
                    }
                }
            }
        }
        .frame(width: 460, height: 500)
    }

    private func activityRow(_ entry: ActivityEntry) -> some View {
        HStack(alignment: .top, spacing: DS.Spacing.md) {
            // Icon
            Image(systemName: entry.action.icon)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 20, height: 20)
                .background(Circle().fill(Color.primary.opacity(0.05)))

            // Content
            VStack(alignment: .leading, spacing: DS.Spacing.xxs) {
                Text(entry.detail)
                    .font(.subheadline)
                    .lineLimit(2)

                HStack(spacing: DS.Spacing.sm) {
                    if let list = entry.listTitle {
                        Text(list)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }

                    Text(relativeTime(entry.timestamp))
                        .font(.caption2)
                        .foregroundStyle(.quaternary)
                }
            }

            Spacer()
        }
        .padding(.horizontal, DS.Spacing.xxl)
        .padding(.vertical, DS.Spacing.md)
    }

    private func relativeTime(_ date: Date) -> String {
        let fmt = RelativeDateTimeFormatter()
        fmt.unitsStyle = .abbreviated
        return fmt.localizedString(for: date, relativeTo: Date())
    }
}
