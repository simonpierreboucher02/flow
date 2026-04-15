import SwiftUI

struct StatisticsView: View {
    let board: Board
    @ObservedObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: DS.Spacing.xxs) {
                    Text("Board Statistics")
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

            ScrollView {
                VStack(spacing: DS.Spacing.xxl) {
                    // Overview cards
                    overviewGrid

                    // Cards per list chart
                    cardsPerListChart

                    // Priority distribution
                    priorityDistribution

                    // Due date overview
                    dueDateOverview

                    // Recent activity summary
                    if let activities = board.activities, !activities.isEmpty {
                        activitySummary(activities)
                    }
                }
                .padding(DS.Spacing.xxl)
            }
        }
        .frame(width: 560, height: 640)
    }

    // MARK: - Overview Grid

    private var overviewGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: DS.Spacing.md), count: 4), spacing: DS.Spacing.md) {
            StatCard(title: "Total Cards", value: "\(board.totalActiveCards)", icon: "rectangle.stack", color: .blue)
            StatCard(title: "Lists", value: "\(board.activeLists.count)", icon: "rectangle.3.group", color: .purple)
            StatCard(title: "Overdue", value: "\(board.overdueCards.count)", icon: "exclamationmark.triangle", color: board.overdueCards.isEmpty ? .gray : .red)
            StatCard(title: "Completion", value: "\(Int(board.completionRate * 100))%", icon: "checkmark.circle", color: .green)
        }
    }

    // MARK: - Cards Per List

    private var cardsPerListChart: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Cards per List")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            VStack(spacing: DS.Spacing.sm) {
                ForEach(board.activeLists) { list in
                    HStack(spacing: DS.Spacing.md) {
                        Text(list.title)
                            .font(.caption)
                            .frame(width: 80, alignment: .trailing)
                            .lineLimit(1)

                        GeometryReader { geo in
                            let maxCards = max(board.activeLists.map(\.activeCards.count).max() ?? 1, 1)
                            let width = geo.size.width * CGFloat(list.activeCards.count) / CGFloat(maxCards)
                            let barColor = listColor(for: list)

                            RoundedRectangle(cornerRadius: 3)
                                .fill(barColor.gradient)
                                .frame(width: max(width, 2), height: 20)
                                .animation(DS.Animation.smooth, value: list.activeCards.count)
                        }
                        .frame(height: 20)

                        Text("\(list.activeCards.count)")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                            .frame(width: 24, alignment: .leading)
                    }
                }
            }
        }
        .padding(DS.Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .fill(Color.primary.opacity(0.03))
        )
    }

    // MARK: - Priority Distribution

    private var priorityDistribution: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Priority Distribution")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            let distribution = board.cardsByPriority
            let total = max(board.totalActiveCards, 1)

            HStack(spacing: DS.Spacing.xxs) {
                ForEach(CardPriority.allCases) { priority in
                    let count = distribution[priority] ?? 0
                    if count > 0 {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(priority.color)
                            .frame(height: 8)
                            .layoutPriority(Double(count))
                    }
                }
            }

            HStack(spacing: DS.Spacing.lg) {
                ForEach(CardPriority.allCases) { priority in
                    let count = distribution[priority] ?? 0
                    if count > 0 {
                        HStack(spacing: DS.Spacing.xs) {
                            Circle()
                                .fill(priority.color)
                                .frame(width: 8, height: 8)
                            Text("\(priority.displayName): \(count)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .padding(DS.Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .fill(Color.primary.opacity(0.03))
        )
    }

    // MARK: - Due Date Overview

    private var dueDateOverview: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Due Dates")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            let overdue = board.overdueCards
            let dueSoon = board.dueSoonCards
            let withDue = board.allActiveCards.filter { $0.dueDate != nil }
            let noDue = board.allActiveCards.filter { $0.dueDate == nil }

            VStack(spacing: DS.Spacing.sm) {
                DueStatRow(label: "Overdue", count: overdue.count, color: .red, icon: "exclamationmark.circle.fill")
                DueStatRow(label: "Due Soon", count: dueSoon.count, color: .orange, icon: "clock.fill")
                DueStatRow(label: "With Due Date", count: withDue.count, color: .blue, icon: "calendar")
                DueStatRow(label: "No Due Date", count: noDue.count, color: .gray, icon: "calendar.badge.minus")
            }
        }
        .padding(DS.Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .fill(Color.primary.opacity(0.03))
        )
    }

    // MARK: - Activity Summary

    private func activitySummary(_ activities: [ActivityEntry]) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Recent Activity")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            ForEach(activities.prefix(8)) { entry in
                HStack(spacing: DS.Spacing.md) {
                    Image(systemName: entry.action.icon)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(width: 16)

                    Text(entry.detail)
                        .font(.caption)
                        .lineLimit(1)

                    Spacer()

                    Text(relativeTime(entry.timestamp))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(DS.Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .fill(Color.primary.opacity(0.03))
        )
    }

    // MARK: - Helpers

    private func listColor(for list: BoardList) -> Color {
        if let c = list.color { return c.color }
        return board.color.color
    }

    private func relativeTime(_ date: Date) -> String {
        let fmt = RelativeDateTimeFormatter()
        fmt.unitsStyle = .abbreviated
        return fmt.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: DS.Spacing.sm) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)

            Text(value)
                .font(.title2)
                .fontWeight(.bold)

            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(DS.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .fill(color.opacity(0.08))
        )
    }
}

// MARK: - Due Stat Row

struct DueStatRow: View {
    let label: String
    let count: Int
    let color: Color
    let icon: String

    var body: some View {
        HStack(spacing: DS.Spacing.md) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
                .frame(width: 16)

            Text(label)
                .font(.caption)

            Spacer()

            Text("\(count)")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(count > 0 ? color : Color.gray)
        }
    }
}
