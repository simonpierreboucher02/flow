import SwiftUI
import UniformTypeIdentifiers

struct CardTileView: View {
    let card: Card
    let list: BoardList
    let board: Board
    @ObservedObject var appState: AppState

    @State private var isHovered = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Card cover color strip
            if let coverColor = card.coverColor {
                coverColor.color
                    .frame(height: DS.Size.coverHeight)
                    .clipShape(
                        UnevenRoundedRectangle(topLeadingRadius: DS.Radius.md, topTrailingRadius: DS.Radius.md)
                    )
            }

            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                // Labels row
                if !cardLabels.isEmpty {
                    HStack(spacing: DS.Spacing.xs) {
                        ForEach(cardLabels) { label in
                            LabelPill(label: label)
                        }
                    }
                }

                // Priority + Title
                HStack(alignment: .top, spacing: DS.Spacing.xs) {
                    if card.effectivePriority != .none {
                        PriorityBadge(priority: card.effectivePriority)
                            .padding(.top, 2)
                    }

                    Text(card.title)
                        .font(.subheadline)
                        .fontWeight(.regular)
                        .foregroundStyle(.primary)
                        .lineLimit(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Metadata row
                if hasMetadata {
                    HStack(spacing: DS.Spacing.md) {
                        if let dueDate = card.dueDate {
                            DueDateBadge(
                                date: dueDate,
                                isOverdue: card.isOverdue,
                                isDueSoon: card.isDueSoon
                            )
                        }

                        if card.totalChecklistCount > 0 {
                            ChecklistProgress(
                                completed: card.completedChecklistCount,
                                total: card.totalChecklistCount
                            )
                        }

                        if !card.description.isEmpty {
                            Image(systemName: "text.alignleft")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }

                        if card.hasDependencies {
                            Image(systemName: "link")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }

                        if let time = card.timeSpentMinutes, time > 0 {
                            HStack(spacing: 2) {
                                Image(systemName: "flame")
                                    .font(.system(size: 8))
                                Text("\(time)m")
                                    .font(.system(size: 10))
                            }
                            .foregroundStyle(.orange.opacity(0.7))
                        }

                        Spacer()
                    }
                }
            }
            .padding(DS.Spacing.md)
        }
        .cardStyle()
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.md)
                .strokeBorder(
                    isHovered ? Color.accentColor.opacity(0.3) : Color.clear,
                    lineWidth: 1.5
                )
        )
        .opacity(appState.draggingCardId == card.id ? 0.4 : 1.0)
        .onHover { hovering in
            withAnimation(DS.Animation.quick) {
                isHovered = hovering
            }
        }
        .onTapGesture {
            appState.openCard(card.id)
        }
        .onDrag {
            appState.draggingCardId = card.id
            return NSItemProvider(object: card.id.uuidString as NSString)
        }
        .onDrop(
            of: [UTType.text],
            delegate: CardDropDelegate(
                targetCardId: card.id,
                targetListId: list.id,
                boardId: board.id,
                appState: appState
            )
        )
        .contextMenu {
            cardContextMenu
        }
    }

    private var cardLabels: [CardLabel] {
        board.labels.filter { card.labelIds.contains($0.id) }
    }

    private var hasMetadata: Bool {
        card.dueDate != nil || card.totalChecklistCount > 0 || !card.description.isEmpty ||
        card.hasDependencies || (card.timeSpentMinutes ?? 0) > 0
    }

    @ViewBuilder
    private var cardContextMenu: some View {
        Button("Open Card") {
            appState.openCard(card.id)
        }

        Divider()

        Menu("Priority") {
            ForEach(CardPriority.allCases) { priority in
                Button(action: {
                    appState.updateCard(boardId: board.id, listId: list.id, cardId: card.id) {
                        $0.priority = priority
                    }
                }) {
                    HStack {
                        Image(systemName: priority.icon)
                        Text(priority.displayName)
                        if card.effectivePriority == priority {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        }

        Menu("Cover Color") {
            Button("None") {
                appState.updateCard(boardId: board.id, listId: list.id, cardId: card.id) {
                    $0.coverColor = nil
                }
            }
            Divider()
            ForEach(CardCoverColor.allCases) { color in
                Button(color.displayName) {
                    appState.updateCard(boardId: board.id, listId: list.id, cardId: card.id) {
                        $0.coverColor = color
                    }
                }
            }
        }

        if !appState.isFocusActive {
            Button("Start Focus Timer") {
                appState.startFocusTimer(cardId: card.id)
            }
        }

        Divider()

        Button("Archive") {
            withAnimation(DS.Animation.standard) {
                appState.archiveCard(boardId: board.id, listId: list.id, cardId: card.id)
            }
        }

        Button("Delete", role: .destructive) {
            withAnimation(DS.Animation.standard) {
                appState.deleteCard(boardId: board.id, listId: list.id, cardId: card.id)
            }
        }
    }
}
