import SwiftUI

struct CardDetailView: View {
    let cardId: UUID
    let boardId: UUID
    let listId: UUID
    @ObservedObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var description: String = ""
    @State private var dueDate: Date = Date()
    @State private var hasDueDate: Bool = false
    @State private var newChecklistItem: String = ""
    @State private var showLabelPicker: Bool = false
    @State private var showDependencyPicker: Bool = false
    @State private var notes: String = ""
    @FocusState private var checklistFocused: Bool

    private var card: Card? {
        guard let bIdx = appState.boards.firstIndex(where: { $0.id == boardId }),
              let lIdx = appState.boards[bIdx].lists.firstIndex(where: { $0.id == listId }),
              let cIdx = appState.boards[bIdx].lists[lIdx].cards.firstIndex(where: { $0.id == cardId })
        else { return nil }
        return appState.boards[bIdx].lists[lIdx].cards[cIdx]
    }

    private var board: Board? {
        appState.boards.first { $0.id == boardId }
    }

    private var listTitle: String {
        board?.lists.first { $0.id == listId }?.title ?? ""
    }

    var body: some View {
        VStack(spacing: 0) {
            detailHeader
            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.xxl) {
                    titleSection
                    locationBadge
                    prioritySection
                    coverColorSection
                    labelsSection
                    dueDateSection
                    descriptionSection
                    dependenciesSection
                    checklistSection
                    notesSection
                    timeSection
                    Spacer(minLength: DS.Spacing.xxxl)
                }
                .padding(DS.Spacing.xxl)
            }
        }
        .frame(minWidth: 500, idealWidth: 560, minHeight: 520, idealHeight: 660)
        .onAppear { loadCardData() }
    }

    // MARK: - Header

    private var detailHeader: some View {
        HStack {
            if let cover = card?.coverColor {
                Circle().fill(cover.color).frame(width: 10, height: 10)
            }

            Text("Card Details")
                .font(.headline)
                .foregroundStyle(.secondary)

            Spacer()

            if !appState.isFocusActive {
                Button(action: { appState.startFocusTimer(cardId: cardId) }) {
                    HStack(spacing: DS.Spacing.xs) {
                        Image(systemName: "flame")
                            .font(.caption)
                        Text("Focus")
                            .font(.caption)
                    }
                    .foregroundStyle(.orange)
                }
                .buttonStyle(.plain)
                .hoverable(cornerRadius: DS.Radius.sm)
            }

            Menu {
                Button("Archive Card") {
                    appState.archiveCard(boardId: boardId, listId: listId, cardId: cardId)
                    dismiss()
                }
                Divider()
                Button("Delete Card", role: .destructive) {
                    appState.deleteCard(boardId: boardId, listId: listId, cardId: cardId)
                    dismiss()
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 16))
                    .foregroundStyle(.secondary)
            }
            .menuStyle(.borderlessButton)
            .frame(width: 28)

            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(.tertiary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, DS.Spacing.xxl)
        .padding(.vertical, DS.Spacing.lg)
    }

    // MARK: - Title

    private var titleSection: some View {
        TextField("Card title", text: $title)
            .font(.title2)
            .fontWeight(.semibold)
            .textFieldStyle(.plain)
            .onChange(of: title) { _, newValue in
                let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    appState.updateCard(boardId: boardId, listId: listId, cardId: cardId) {
                        $0.title = trimmed
                    }
                }
            }
    }

    // MARK: - Location

    private var locationBadge: some View {
        HStack(spacing: DS.Spacing.sm) {
            Image(systemName: "list.bullet")
                .font(.caption)
                .foregroundStyle(.tertiary)
            Text("in \(listTitle)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Priority

    private var prioritySection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Priority")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            HStack(spacing: DS.Spacing.sm) {
                ForEach(CardPriority.allCases) { priority in
                    Button(action: {
                        appState.updateCard(boardId: boardId, listId: listId, cardId: cardId) {
                            $0.priority = priority
                        }
                    }) {
                        HStack(spacing: DS.Spacing.xs) {
                            Image(systemName: priority.icon)
                                .font(.caption2)
                            Text(priority.displayName)
                                .font(.caption2)
                                .fontWeight(.medium)
                        }
                        .padding(.horizontal, DS.Spacing.sm)
                        .padding(.vertical, DS.Spacing.xs)
                        .background(
                            RoundedRectangle(cornerRadius: DS.Radius.sm)
                                .fill(card?.effectivePriority == priority ? priority.color.opacity(0.15) : Color.clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: DS.Radius.sm)
                                .strokeBorder(
                                    card?.effectivePriority == priority ? priority.color.opacity(0.4) : Color.clear,
                                    lineWidth: 1
                                )
                        )
                        .foregroundStyle(card?.effectivePriority == priority ? priority.color : .secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Cover Color

    private var coverColorSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Cover Color")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            HStack(spacing: DS.Spacing.sm) {
                // No cover option
                Button(action: {
                    appState.updateCard(boardId: boardId, listId: listId, cardId: cardId) {
                        $0.coverColor = nil
                    }
                }) {
                    Circle()
                        .strokeBorder(Color.secondary.opacity(0.3), lineWidth: 1)
                        .frame(width: 20, height: 20)
                        .overlay(
                            Image(systemName: "xmark")
                                .font(.system(size: 8))
                                .foregroundStyle(.tertiary)
                        )
                }
                .buttonStyle(.plain)

                ForEach(CardCoverColor.allCases) { color in
                    Button(action: {
                        appState.updateCard(boardId: boardId, listId: listId, cardId: cardId) {
                            $0.coverColor = color
                        }
                    }) {
                        Circle()
                            .fill(color.color)
                            .frame(width: 20, height: 20)
                            .overlay(
                                Circle()
                                    .strokeBorder(.white, lineWidth: card?.coverColor == color ? 2 : 0)
                            )
                            .scaleEffect(card?.coverColor == color ? 1.15 : 1.0)
                    }
                    .buttonStyle(.plain)
                    .animation(DS.Animation.quick, value: card?.coverColor)
                }
            }
        }
    }

    // MARK: - Labels

    private var labelsSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HStack {
                Text("Labels")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                Spacer()
                Button(action: { showLabelPicker.toggle() }) {
                    Image(systemName: "plus")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }

            if let card = card, let board = board {
                let labels = board.labels.filter { card.labelIds.contains($0.id) }
                if labels.isEmpty {
                    Text("No labels")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                } else {
                    FlowLayout(spacing: DS.Spacing.sm) {
                        ForEach(labels) { label in
                            LabelPill(label: label, compact: false)
                                .onTapGesture { removeLabel(label.id) }
                        }
                    }
                }
            }

            if showLabelPicker, let board = board {
                VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                    Divider()
                    ForEach(board.labels) { label in
                        let isSelected = card?.labelIds.contains(label.id) ?? false
                        Button(action: { toggleLabel(label.id) }) {
                            HStack(spacing: DS.Spacing.sm) {
                                RoundedRectangle(cornerRadius: DS.Radius.sm)
                                    .fill(label.color.color)
                                    .frame(width: 16, height: 16)
                                Text(label.name).font(.subheadline)
                                Spacer()
                                if isSelected {
                                    Image(systemName: "checkmark").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.vertical, DS.Spacing.xs)
                    }
                }
            }
        }
    }

    // MARK: - Due Date

    private var dueDateSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HStack {
                Text("Due Date")
                    .font(.subheadline).fontWeight(.semibold).foregroundStyle(.secondary)
                Spacer()
                if hasDueDate {
                    Button(action: removeDueDate) {
                        Image(systemName: "xmark").font(.caption).foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }

            if hasDueDate {
                DatePicker("Due", selection: $dueDate, displayedComponents: [.date])
                    .labelsHidden()
                    .datePickerStyle(.field)
                    .onChange(of: dueDate) { _, newValue in
                        appState.updateCard(boardId: boardId, listId: listId, cardId: cardId) {
                            $0.dueDate = newValue
                        }
                    }
            } else {
                Button("Add due date") {
                    hasDueDate = true
                    dueDate = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
                    appState.updateCard(boardId: boardId, listId: listId, cardId: cardId) {
                        $0.dueDate = dueDate
                    }
                }
                .buttonStyle(.plain).foregroundStyle(.secondary).font(.subheadline)
            }
        }
    }

    // MARK: - Description

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Description")
                .font(.subheadline).fontWeight(.semibold).foregroundStyle(.secondary)

            TextEditor(text: $description)
                .font(.body)
                .frame(minHeight: 80, maxHeight: 200)
                .padding(DS.Spacing.sm)
                .background(RoundedRectangle(cornerRadius: DS.Radius.md).fill(Color.primary.opacity(0.04)))
                .overlay(RoundedRectangle(cornerRadius: DS.Radius.md).strokeBorder(Color.separatorLine, lineWidth: 0.5))
                .onChange(of: description) { _, newValue in
                    appState.updateCard(boardId: boardId, listId: listId, cardId: cardId) {
                        $0.description = newValue
                    }
                }
        }
    }

    // MARK: - Dependencies

    private var dependenciesSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HStack {
                Text("Dependencies")
                    .font(.subheadline).fontWeight(.semibold).foregroundStyle(.secondary)
                Spacer()
                Button(action: { showDependencyPicker.toggle() }) {
                    Image(systemName: "plus").font(.caption).foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }

            if let deps = card?.dependsOn, !deps.isEmpty {
                ForEach(deps, id: \.self) { depId in
                    if let depCard = board?.cardById(depId) {
                        HStack(spacing: DS.Spacing.sm) {
                            Image(systemName: "arrow.right.circle")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("Depends on: ")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                            Text(depCard.title)
                                .font(.caption)
                                .fontWeight(.medium)
                            Spacer()
                            Button(action: {
                                appState.removeDependency(boardId: boardId, listId: listId, cardId: cardId, dependsOnId: depId)
                            }) {
                                Image(systemName: "xmark").font(.caption2).foregroundStyle(.tertiary)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.vertical, DS.Spacing.xxs)
                    }
                }
            } else if !showDependencyPicker {
                Text("No dependencies")
                    .font(.caption).foregroundStyle(.tertiary)
            }

            if showDependencyPicker, let board = board {
                VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                    Divider()
                    Text("Select card to depend on:").font(.caption).foregroundStyle(.tertiary)
                    ForEach(dependencyPickerItems, id: \.card.id) { item in
                        Button(action: {
                            if item.isLinked {
                                appState.removeDependency(boardId: boardId, listId: listId, cardId: cardId, dependsOnId: item.card.id)
                            } else {
                                appState.addDependency(boardId: boardId, listId: listId, cardId: cardId, dependsOnId: item.card.id)
                            }
                        }) {
                            HStack(spacing: DS.Spacing.sm) {
                                Image(systemName: item.isLinked ? "checkmark.circle.fill" : "circle")
                                    .font(.caption).foregroundStyle(item.isLinked ? Color.accentColor : Color.gray)
                                Text(item.card.title).font(.caption).lineLimit(1)
                                Spacer()
                                Text(item.listTitle).font(.caption2).foregroundStyle(.secondary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.vertical, 2)
                    }
                }
            }
        }
    }

    // MARK: - Checklist

    private var checklistSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HStack {
                Text("Checklist")
                    .font(.subheadline).fontWeight(.semibold).foregroundStyle(.secondary)
                if let card = card, card.totalChecklistCount > 0 {
                    ChecklistProgress(completed: card.completedChecklistCount, total: card.totalChecklistCount)
                }
                Spacer()
            }

            // Progress bar
            if let card = card, card.totalChecklistCount > 0 {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2).fill(Color.primary.opacity(0.08)).frame(height: 4)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(card.completedChecklistCount == card.totalChecklistCount ? Color.green : Color.accentColor)
                            .frame(width: geo.size.width * progress, height: 4)
                            .animation(DS.Animation.standard, value: card.completedChecklistCount)
                    }
                }
                .frame(height: 4)
            }

            if let card = card {
                ForEach(card.checklistItems.sorted(by: { $0.position < $1.position })) { item in
                    checklistItemRow(item)
                }
            }

            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: "plus").font(.caption).foregroundStyle(.tertiary)
                TextField("Add item...", text: $newChecklistItem)
                    .textFieldStyle(.plain).font(.subheadline)
                    .focused($checklistFocused)
                    .onSubmit { addChecklistItem() }
            }
            .padding(.vertical, DS.Spacing.xs)
        }
    }

    private func checklistItemRow(_ item: ChecklistItem) -> some View {
        HStack(spacing: DS.Spacing.sm) {
            Button(action: {
                appState.toggleChecklistItem(boardId: boardId, listId: listId, cardId: cardId, itemId: item.id)
            }) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.body)
                    .foregroundStyle(item.isCompleted ? Color.green : Color.gray)
            }
            .buttonStyle(.plain)

            Text(item.title)
                .font(.subheadline)
                .strikethrough(item.isCompleted)
                .foregroundStyle(item.isCompleted ? .secondary : .primary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: {
                appState.deleteChecklistItem(boardId: boardId, listId: listId, cardId: cardId, itemId: item.id)
            }) {
                Image(systemName: "xmark").font(.caption2).foregroundStyle(.tertiary)
            }
            .buttonStyle(.plain)
            .opacity(0.5)
        }
        .padding(.vertical, DS.Spacing.xxs)
        .hoverable(cornerRadius: DS.Radius.sm)
    }

    // MARK: - Notes

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Notes")
                .font(.subheadline).fontWeight(.semibold).foregroundStyle(.secondary)

            TextField("Quick notes...", text: $notes, axis: .vertical)
                .font(.caption)
                .lineLimit(3...6)
                .textFieldStyle(.plain)
                .padding(DS.Spacing.sm)
                .background(RoundedRectangle(cornerRadius: DS.Radius.md).fill(Color.primary.opacity(0.03)))
                .onChange(of: notes) { _, newValue in
                    appState.updateCard(boardId: boardId, listId: listId, cardId: cardId) {
                        $0.notes = newValue
                    }
                }
        }
    }

    // MARK: - Time Tracking

    private var timeSection: some View {
        Group {
            if let time = card?.timeSpentMinutes, time > 0 {
                VStack(alignment: .leading, spacing: DS.Spacing.md) {
                    Text("Time Tracked")
                        .font(.subheadline).fontWeight(.semibold).foregroundStyle(.secondary)

                    HStack(spacing: DS.Spacing.sm) {
                        Image(systemName: "flame.fill")
                            .foregroundStyle(.orange)
                        Text(formatMinutes(time))
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
            }
        }
    }

    // MARK: - Dependency Picker Data

    private struct DepPickerItem {
        let card: Card
        let listTitle: String
        let isLinked: Bool
    }

    private var dependencyPickerItems: [DepPickerItem] {
        guard let board = board, let card = card else { return [] }
        var items: [DepPickerItem] = []
        for list in board.activeLists {
            for c in list.activeCards where c.id != cardId {
                let linked = card.dependsOn?.contains(c.id) ?? false
                items.append(DepPickerItem(card: c, listTitle: list.title, isLinked: linked))
            }
        }
        return items
    }

    // MARK: - Helpers

    private var progress: CGFloat {
        guard let card = card, card.totalChecklistCount > 0 else { return 0 }
        return CGFloat(card.completedChecklistCount) / CGFloat(card.totalChecklistCount)
    }

    private func loadCardData() {
        guard let card = card else { return }
        title = card.title
        description = card.description
        hasDueDate = card.dueDate != nil
        dueDate = card.dueDate ?? Date()
        notes = card.notes ?? ""
    }

    private func toggleLabel(_ labelId: UUID) {
        appState.updateCard(boardId: boardId, listId: listId, cardId: cardId) { card in
            if card.labelIds.contains(labelId) {
                card.labelIds.removeAll { $0 == labelId }
            } else {
                card.labelIds.append(labelId)
            }
        }
    }

    private func removeLabel(_ labelId: UUID) {
        appState.updateCard(boardId: boardId, listId: listId, cardId: cardId) { card in
            card.labelIds.removeAll { $0 == labelId }
        }
    }

    private func removeDueDate() {
        hasDueDate = false
        appState.updateCard(boardId: boardId, listId: listId, cardId: cardId) { $0.dueDate = nil }
    }

    private func addChecklistItem() {
        let trimmed = newChecklistItem.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        appState.addChecklistItem(boardId: boardId, listId: listId, cardId: cardId, title: trimmed)
        newChecklistItem = ""
        checklistFocused = true
    }

    private func formatMinutes(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) minutes" }
        let h = minutes / 60
        let m = minutes % 60
        return m > 0 ? "\(h)h \(m)m" : "\(h) hours"
    }
}
