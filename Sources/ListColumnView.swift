import SwiftUI
import UniformTypeIdentifiers

struct ListColumnView: View {
    let list: BoardList
    let board: Board
    @ObservedObject var appState: AppState

    @State private var isHovered = false
    @State private var showAddCard = false
    @State private var newCardTitle = ""
    @State private var showWipEditor = false
    @State private var wipLimitText = ""
    @FocusState private var addCardFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            listHeader

            if !list.isCollapsed {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: DS.Spacing.sm) {
                        ForEach(appState.filteredCards(for: list)) { card in
                            CardTileView(card: card, list: list, board: board, appState: appState)
                        }

                        Color.clear
                            .frame(height: DS.Spacing.xl)
                            .onDrop(
                                of: [UTType.text],
                                delegate: ListEndDropDelegate(listId: list.id, boardId: board.id, appState: appState)
                            )
                    }
                    .padding(.horizontal, DS.Spacing.sm)
                    .padding(.bottom, DS.Spacing.sm)
                }

                addCardSection
            }
        }
        .frame(width: DS.Size.listWidth)
        .listContainerStyle()
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .strokeBorder(list.isOverWipLimit ? Color.red.opacity(0.4) : Color.clear, lineWidth: 1.5)
        )
        .onDrop(
            of: [UTType.text],
            delegate: ListEndDropDelegate(listId: list.id, boardId: board.id, appState: appState)
        )
        .onHover { hovering in
            withAnimation(DS.Animation.quick) { isHovered = hovering }
        }
    }

    // MARK: - Header

    private var listHeader: some View {
        HStack(spacing: DS.Spacing.sm) {
            // List color indicator
            if let color = list.color {
                RoundedRectangle(cornerRadius: 2)
                    .fill(color.color)
                    .frame(width: 4, height: 16)
            }

            InlineEditableText(
                list.title,
                placeholder: "List title",
                font: .headline,
                fontWeight: .semibold
            ) { newTitle in
                appState.updateListTitle(boardId: board.id, listId: list.id, title: newTitle)
            }

            // Card count / WIP limit
            if let wip = list.wipStatus {
                WipLimitBadge(current: list.activeCards.count, limit: list.wipLimit!)
            } else {
                Text("\(list.activeCards.count)")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(Color.secondary.opacity(0.1)))
            }

            Menu {
                Button(list.isCollapsed ? "Expand" : "Collapse") {
                    withAnimation(DS.Animation.standard) {
                        appState.toggleListCollapsed(boardId: board.id, listId: list.id)
                    }
                }

                Button("Set WIP Limit...") {
                    wipLimitText = list.wipLimit.map(String.init) ?? ""
                    showWipEditor = true
                }

                if list.wipLimit != nil {
                    Button("Remove WIP Limit") {
                        appState.updateListWipLimit(boardId: board.id, listId: list.id, limit: nil)
                    }
                }

                Divider()

                Menu("Set Color") {
                    Button("None") {
                        guard let bIdx = appState.boards.firstIndex(where: { $0.id == board.id }),
                              let lIdx = appState.boards[bIdx].lists.firstIndex(where: { $0.id == list.id }) else { return }
                        appState.boards[bIdx].lists[lIdx].color = nil
                    }
                    ForEach(LabelColor.allCases) { c in
                        Button(c.displayName) {
                            guard let bIdx = appState.boards.firstIndex(where: { $0.id == board.id }),
                                  let lIdx = appState.boards[bIdx].lists.firstIndex(where: { $0.id == list.id }) else { return }
                            appState.boards[bIdx].lists[lIdx].color = c
                        }
                    }
                }

                Divider()

                Button("Archive List") {
                    withAnimation(DS.Animation.standard) {
                        appState.archiveList(boardId: board.id, listId: list.id)
                    }
                }
                Button("Delete List", role: .destructive) {
                    withAnimation(DS.Animation.standard) {
                        appState.deleteList(boardId: board.id, listId: list.id)
                    }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .frame(width: 24, height: 24)
                    .contentShape(Rectangle())
            }
            .menuStyle(.borderlessButton)
            .frame(width: 24)
            .opacity(isHovered ? 1 : 0)
        }
        .padding(.horizontal, DS.Spacing.md)
        .padding(.vertical, DS.Spacing.md)
        .contentShape(Rectangle())
        .onDrag {
            appState.draggingListId = list.id
            return NSItemProvider(object: list.id.uuidString as NSString)
        }
        .onDrop(
            of: [UTType.text],
            delegate: ListReorderDropDelegate(targetListId: list.id, boardId: board.id, appState: appState)
        )
        .onTapGesture {
            if list.isCollapsed {
                withAnimation(DS.Animation.standard) {
                    appState.toggleListCollapsed(boardId: board.id, listId: list.id)
                }
            }
        }
        .popover(isPresented: $showWipEditor) {
            VStack(spacing: DS.Spacing.md) {
                Text("WIP Limit")
                    .font(.headline)
                TextField("e.g. 5", text: $wipLimitText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 120)
                HStack {
                    Button("Cancel") { showWipEditor = false }
                    Button("Set") {
                        if let limit = Int(wipLimitText), limit > 0 {
                            appState.updateListWipLimit(boardId: board.id, listId: list.id, limit: limit)
                        }
                        showWipEditor = false
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(DS.Spacing.lg)
        }
    }

    // MARK: - Add Card

    private var addCardSection: some View {
        VStack(spacing: 0) {
            if showAddCard {
                VStack(spacing: DS.Spacing.sm) {
                    TextField("Card title...", text: $newCardTitle, axis: .vertical)
                        .textFieldStyle(.plain)
                        .font(.subheadline)
                        .lineLimit(1...3)
                        .focused($addCardFocused)
                        .onSubmit { submitNewCard() }
                        .onExitCommand { cancelAddCard() }
                        .padding(DS.Spacing.md)
                        .cardStyle()
                        .padding(.horizontal, DS.Spacing.sm)

                    HStack(spacing: DS.Spacing.sm) {
                        Button("Add Card") { submitNewCard() }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        Button(action: cancelAddCard) {
                            Image(systemName: "xmark").font(.caption).foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                    .padding(.horizontal, DS.Spacing.md)
                }
                .padding(.bottom, DS.Spacing.md)
                .onAppear { addCardFocused = true }
            } else {
                Button(action: { showAddCard = true }) {
                    HStack(spacing: DS.Spacing.sm) {
                        Image(systemName: "plus").font(.caption)
                        Text("Add a card").font(.subheadline)
                    }
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, DS.Spacing.md)
                    .padding(.vertical, DS.Spacing.sm)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .hoverable(cornerRadius: 0)
            }
        }
    }

    private func submitNewCard() {
        let trimmed = newCardTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        withAnimation(DS.Animation.smooth) {
            appState.addCard(boardId: board.id, listId: list.id, title: trimmed)
        }
        newCardTitle = ""
        addCardFocused = true
    }

    private func cancelAddCard() {
        newCardTitle = ""
        showAddCard = false
    }
}

// MARK: - Collapsed List View

struct CollapsedListView: View {
    let list: BoardList
    let board: Board
    @ObservedObject var appState: AppState

    var body: some View {
        VStack(spacing: DS.Spacing.sm) {
            if let color = list.color {
                Circle().fill(color.color).frame(width: 8, height: 8)
            }

            Text(list.title)
                .font(.headline).fontWeight(.semibold)
                .rotationEffect(.degrees(-90))
                .fixedSize()
                .frame(width: 36)

            Text("\(list.activeCards.count)")
                .font(.caption).foregroundStyle(.tertiary)
        }
        .frame(width: 44)
        .padding(.vertical, DS.Spacing.lg)
        .listContainerStyle()
        .onTapGesture {
            withAnimation(DS.Animation.standard) {
                appState.toggleListCollapsed(boardId: board.id, listId: list.id)
            }
        }
    }
}
