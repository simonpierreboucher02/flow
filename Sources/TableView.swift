import SwiftUI

struct TableBoardView: View {
    let board: Board
    @ObservedObject var appState: AppState

    @State private var sortKey: SortKey = .list
    @State private var sortAscending: Bool = true
    @State private var selectedCardIds: Set<UUID> = []

    enum SortKey: String, CaseIterable {
        case list = "List"
        case title = "Title"
        case priority = "Priority"
        case dueDate = "Due Date"
        case checklist = "Progress"
    }

    private var sortedCards: [(card: Card, list: BoardList)] {
        var items: [(card: Card, list: BoardList)] = []
        for list in board.activeLists {
            for card in appState.filteredCards(for: list) {
                items.append((card, list))
            }
        }

        items.sort { a, b in
            let result: Bool
            switch sortKey {
            case .list:
                result = a.list.position < b.list.position
            case .title:
                result = a.card.title.localizedCompare(b.card.title) == .orderedAscending
            case .priority:
                result = a.card.effectivePriority.sortOrder < b.card.effectivePriority.sortOrder
            case .dueDate:
                let dateA = a.card.dueDate ?? Date.distantFuture
                let dateB = b.card.dueDate ?? Date.distantFuture
                result = dateA < dateB
            case .checklist:
                let progA = a.card.totalChecklistCount > 0 ? Double(a.card.completedChecklistCount) / Double(a.card.totalChecklistCount) : 0
                let progB = b.card.totalChecklistCount > 0 ? Double(b.card.completedChecklistCount) / Double(b.card.totalChecklistCount) : 0
                result = progA > progB
            }
            return sortAscending ? result : !result
        }

        return items
    }

    var body: some View {
        VStack(spacing: 0) {
            // Table header
            tableHeader

            Divider()

            // Table body
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(sortedCards.enumerated()), id: \.element.card.id) { index, item in
                        tableRow(card: item.card, list: item.list, index: index)
                    }
                }
            }
        }
        .background(Color(nsColor: NSColor.windowBackgroundColor))
    }

    // MARK: - Table Header

    private var tableHeader: some View {
        HStack(spacing: 0) {
            sortableHeader("Title", key: .title, flex: 3)
            sortableHeader("List", key: .list, flex: 1)
            sortableHeader("Priority", key: .priority, flex: 1)
            sortableHeader("Due Date", key: .dueDate, flex: 1)
            sortableHeader("Labels", key: .list, flex: 1, sortable: false)
            sortableHeader("Progress", key: .checklist, flex: 1)
        }
        .padding(.horizontal, DS.Spacing.md)
        .padding(.vertical, DS.Spacing.sm)
        .background(Color.primary.opacity(0.03))
    }

    private func sortableHeader(_ title: String, key: SortKey, flex: Int, sortable: Bool = true) -> some View {
        Button(action: {
            if sortable {
                if sortKey == key {
                    sortAscending.toggle()
                } else {
                    sortKey = key
                    sortAscending = true
                }
            }
        }) {
            HStack(spacing: DS.Spacing.xs) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)

                if sortable && sortKey == key {
                    Image(systemName: sortAscending ? "chevron.up" : "chevron.down")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .layoutPriority(Double(flex))
    }

    // MARK: - Table Row

    private func tableRow(card: Card, list: BoardList, index: Int) -> some View {
        HStack(spacing: 0) {
            // Title
            Button(action: { appState.openCard(card.id) }) {
                HStack(spacing: DS.Spacing.sm) {
                    if let cover = card.coverColor {
                        Circle()
                            .fill(cover.color)
                            .frame(width: 8, height: 8)
                    }
                    Text(card.title)
                        .font(.subheadline)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .buttonStyle(.plain)
            .layoutPriority(3)

            // List
            Text(list.title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)

            // Priority
            HStack(spacing: DS.Spacing.xs) {
                if card.effectivePriority != .none {
                    Image(systemName: card.effectivePriority.icon)
                        .font(.caption2)
                        .foregroundStyle(card.effectivePriority.color)
                    Text(card.effectivePriority.displayName)
                        .font(.caption)
                        .foregroundStyle(card.effectivePriority.color)
                } else {
                    Text("-")
                        .font(.caption)
                        .foregroundStyle(.quaternary)
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .layoutPriority(1)

            // Due Date
            HStack {
                if let due = card.dueDate {
                    Text(formatDate(due))
                        .font(.caption)
                        .foregroundStyle(card.isOverdue ? .red : (card.isDueSoon ? .orange : .secondary))
                } else {
                    Text("-")
                        .font(.caption)
                        .foregroundStyle(.quaternary)
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .layoutPriority(1)

            // Labels
            HStack(spacing: 2) {
                ForEach(board.labels.filter({ card.labelIds.contains($0.id) }).prefix(3)) { label in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(label.color.color)
                        .frame(width: 16, height: 8)
                        .help(label.name)
                }
                if card.labelIds.count > 3 {
                    Text("+\(card.labelIds.count - 3)")
                        .font(.system(size: 9))
                        .foregroundStyle(.tertiary)
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .layoutPriority(1)

            // Checklist
            HStack {
                if card.totalChecklistCount > 0 {
                    let progress = Double(card.completedChecklistCount) / Double(card.totalChecklistCount)
                    HStack(spacing: DS.Spacing.xs) {
                        ProgressView(value: progress)
                            .progressViewStyle(.linear)
                            .frame(width: 40)
                            .tint(progress >= 1.0 ? .green : .accentColor)
                        Text("\(card.completedChecklistCount)/\(card.totalChecklistCount)")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("-")
                        .font(.caption)
                        .foregroundStyle(.quaternary)
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .layoutPriority(1)
        }
        .padding(.horizontal, DS.Spacing.md)
        .padding(.vertical, DS.Spacing.sm)
        .background(index % 2 == 0 ? Color.clear : Color.primary.opacity(0.02))
        .contentShape(Rectangle())
        .contextMenu {
            Button("Open") { appState.openCard(card.id) }
            Divider()
            Menu("Set Priority") {
                ForEach(CardPriority.allCases) { priority in
                    Button(priority.displayName) {
                        if let listId = board.listForCard(card.id)?.id {
                            appState.updateCard(boardId: board.id, listId: listId, cardId: card.id) {
                                $0.priority = priority
                            }
                        }
                    }
                }
            }
            Divider()
            Button("Archive") {
                if let listId = board.listForCard(card.id)?.id {
                    appState.archiveCard(boardId: board.id, listId: listId, cardId: card.id)
                }
            }
        }
    }

    // MARK: - Helpers

    private func formatDate(_ date: Date) -> String {
        let fmt = DateFormatter()
        let cal = Calendar.current
        if cal.isDateInToday(date) { return "Today" }
        if cal.isDateInTomorrow(date) { return "Tomorrow" }
        if cal.isDateInYesterday(date) { return "Yesterday" }
        fmt.dateFormat = "MMM d"
        return fmt.string(from: date)
    }
}
