import SwiftUI

struct FilterPanelView: View {
    @ObservedObject var appState: AppState
    let board: Board

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Filters")
                    .font(.headline)
                    .fontWeight(.semibold)

                Spacer()

                if appState.filterState.isActive {
                    Button("Clear All") {
                        withAnimation(DS.Animation.standard) {
                            appState.filterState = FilterState()
                        }
                    }
                    .buttonStyle(.plain)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Button(action: { appState.showFilterPanel = false }) {
                    Image(systemName: "xmark")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(DS.Spacing.lg)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.xl) {
                    // Priority filter
                    prioritySection

                    Divider()

                    // Label filter
                    labelSection

                    Divider()

                    // Date filters
                    dateSection
                }
                .padding(DS.Spacing.lg)
            }
        }
        .frame(width: DS.Size.filterPanelWidth)
        .background(Color(nsColor: NSColor.windowBackgroundColor))
    }

    // MARK: - Priority

    private var prioritySection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Priority")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            ForEach(CardPriority.allCases.filter { $0 != .none }) { priority in
                FilterToggle(
                    isOn: appState.filterState.priorities.contains(priority),
                    label: priority.displayName,
                    icon: priority.icon,
                    iconColor: priority.color
                ) {
                    togglePriority(priority)
                }
            }
        }
    }

    // MARK: - Labels

    private var labelSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Labels")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            ForEach(board.labels) { label in
                FilterToggle(
                    isOn: appState.filterState.labelIds.contains(label.id),
                    label: label.name,
                    dotColor: label.color.color
                ) {
                    toggleLabel(label.id)
                }
            }
        }
    }

    // MARK: - Dates

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Due Date")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            FilterToggle(
                isOn: appState.filterState.showOverdueOnly,
                label: "Overdue Only",
                icon: "exclamationmark.circle",
                iconColor: .red
            ) {
                appState.filterState.showOverdueOnly.toggle()
                if appState.filterState.showOverdueOnly {
                    appState.filterState.showDueSoonOnly = false
                }
            }

            FilterToggle(
                isOn: appState.filterState.showDueSoonOnly,
                label: "Due Soon",
                icon: "clock",
                iconColor: .orange
            ) {
                appState.filterState.showDueSoonOnly.toggle()
                if appState.filterState.showDueSoonOnly {
                    appState.filterState.showOverdueOnly = false
                }
            }
        }
    }

    // MARK: - Helpers

    private func togglePriority(_ priority: CardPriority) {
        withAnimation(DS.Animation.quick) {
            if appState.filterState.priorities.contains(priority) {
                appState.filterState.priorities.remove(priority)
            } else {
                appState.filterState.priorities.insert(priority)
            }
        }
    }

    private func toggleLabel(_ id: UUID) {
        withAnimation(DS.Animation.quick) {
            if appState.filterState.labelIds.contains(id) {
                appState.filterState.labelIds.remove(id)
            } else {
                appState.filterState.labelIds.insert(id)
            }
        }
    }
}

// MARK: - Filter Toggle Row

struct FilterToggle: View {
    let isOn: Bool
    let label: String
    var icon: String? = nil
    var iconColor: Color? = nil
    var dotColor: Color? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.subheadline)
                    .foregroundStyle(isOn ? Color.accentColor : Color.gray.opacity(0.4))

                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption)
                        .foregroundStyle(iconColor ?? .secondary)
                        .frame(width: 16)
                }

                if let dotColor = dotColor {
                    Circle()
                        .fill(dotColor)
                        .frame(width: 10, height: 10)
                }

                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(.primary)

                Spacer()
            }
            .contentShape(Rectangle())
            .padding(.vertical, DS.Spacing.xxs)
        }
        .buttonStyle(.plain)
    }
}
