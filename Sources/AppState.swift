import SwiftUI
import Combine

final class AppState: ObservableObject {
    // MARK: - Data
    @Published var boards: [Board] = []

    // MARK: - Navigation
    @Published var selectedBoardId: UUID?
    @Published var selectedCardId: UUID?
    @Published var showCardDetail: Bool = false

    // MARK: - Search
    @Published var searchQuery: String = ""
    @Published var isSearching: Bool = false

    // MARK: - Board Creation
    @Published var showNewBoard: Bool = false
    @Published var showTemplates: Bool = false

    // MARK: - Drag State
    @Published var draggingCardId: UUID?
    @Published var draggingListId: UUID?

    // MARK: - Sidebar
    @Published var showArchived: Bool = false

    // MARK: - Command Palette
    @Published var showCommandPalette: Bool = false

    // MARK: - Filters
    @Published var filterState: FilterState = FilterState()
    @Published var showFilterPanel: Bool = false

    // MARK: - Statistics
    @Published var showStatistics: Bool = false

    // MARK: - Activity
    @Published var showActivity: Bool = false

    // MARK: - Focus Timer
    @Published var focusCardId: UUID?
    @Published var focusTimeRemaining: Int = 25 * 60
    @Published var isFocusActive: Bool = false
    @Published var focusTimerRunning: Bool = false

    private let persistence = PersistenceManager.shared
    private var saveDebouncer: AnyCancellable?
    private var focusTimer: AnyCancellable?

    init() {
        let data = persistence.load()
        self.boards = data.boards

        saveDebouncer = $boards
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .sink { [weak self] boards in
                self?.persistence.save(AppData(boards: boards))
            }
    }

    // MARK: - Computed

    var selectedBoard: Board? {
        boards.first { $0.id == selectedBoardId }
    }

    var favoriteBoards: [Board] {
        boards.filter { $0.isFavorite && !$0.isArchived }
    }

    var activeBoards: [Board] {
        boards.filter { !$0.isArchived }
    }

    var archivedBoards: [Board] {
        boards.filter(\.isArchived)
    }

    var totalActiveCards: Int {
        activeBoards.reduce(0) { $0 + $1.totalActiveCards }
    }

    var totalOverdueCards: Int {
        activeBoards.reduce(0) { $0 + $1.overdueCards.count }
    }

    var searchResults: [SearchResult] {
        guard !searchQuery.isEmpty else { return [] }
        let query = searchQuery.lowercased()
        var results: [SearchResult] = []

        for board in activeBoards {
            if board.title.lowercased().contains(query) {
                results.append(SearchResult(type: .board, title: board.title, boardId: board.id, boardTitle: board.title))
            }
            for list in board.activeLists {
                for card in list.activeCards {
                    if card.title.lowercased().contains(query) ||
                       card.description.lowercased().contains(query) {
                        results.append(SearchResult(
                            type: .card,
                            title: card.title,
                            boardId: board.id,
                            boardTitle: board.title,
                            listTitle: list.title,
                            cardId: card.id
                        ))
                    }
                }
            }
        }
        return results
    }

    // MARK: - Filtered Cards

    func filteredCards(for list: BoardList) -> [Card] {
        let cards = list.activeCards
        guard filterState.isActive else { return cards }
        return cards.filter { filterState.matches($0) }
    }

    // MARK: - Board Operations

    func createBoard(title: String, color: BoardColor, icon: String) {
        let board = Board(title: title, icon: icon, color: color)
        boards.append(board)
        selectedBoardId = board.id
    }

    func createBoardFromTemplate(_ template: BoardTemplate) {
        var board = Board(title: template.name, icon: template.icon, color: template.color)

        for (index, listTitle) in template.lists.enumerated() {
            var list = BoardList(title: listTitle, position: index)
            if let cardTitles = template.sampleCards[listTitle] {
                for (cardIdx, cardTitle) in cardTitles.enumerated() {
                    list.cards.append(Card(title: cardTitle, position: cardIdx))
                }
            }
            board.lists.append(list)
        }

        boards.append(board)
        selectedBoardId = board.id
    }

    func updateBoard(_ boardId: UUID, title: String? = nil, color: BoardColor? = nil, icon: String? = nil, description: String? = nil) {
        guard let idx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        if let title = title { boards[idx].title = title }
        if let color = color { boards[idx].color = color }
        if let icon = icon { boards[idx].icon = icon }
        if let description = description { boards[idx].description = description }
        boards[idx].updatedAt = Date()
    }

    func setViewMode(_ boardId: UUID, mode: BoardViewMode) {
        guard let idx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        boards[idx].viewMode = mode
        if mode == .flowMap {
            ensureFlowMapPositions(boardId)
        }
    }

    func toggleFavorite(_ boardId: UUID) {
        guard let idx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        boards[idx].isFavorite.toggle()
    }

    func archiveBoard(_ boardId: UUID) {
        guard let idx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        boards[idx].isArchived = true
        boards[idx].updatedAt = Date()
        if selectedBoardId == boardId {
            selectedBoardId = activeBoards.first?.id
        }
    }

    func restoreBoard(_ boardId: UUID) {
        guard let idx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        boards[idx].isArchived = false
        boards[idx].updatedAt = Date()
    }

    func deleteBoard(_ boardId: UUID) {
        boards.removeAll { $0.id == boardId }
        if selectedBoardId == boardId {
            selectedBoardId = activeBoards.first?.id
        }
    }

    func duplicateBoard(_ boardId: UUID) {
        guard let board = boards.first(where: { $0.id == boardId }) else { return }
        var copy = board
        copy.id = UUID()
        copy.title = "\(board.title) (Copy)"
        copy.createdAt = Date()
        copy.updatedAt = Date()
        copy.lists = board.lists.map { list in
            var newList = list
            newList.id = UUID()
            newList.cards = list.cards.map { card in
                var newCard = card
                newCard.id = UUID()
                newCard.checklistItems = card.checklistItems.map { item in
                    var newItem = item
                    newItem.id = UUID()
                    return newItem
                }
                return newCard
            }
            return newList
        }
        copy.labels = board.labels.map { label in
            var newLabel = label
            newLabel.id = UUID()
            return newLabel
        }
        boards.append(copy)
        selectedBoardId = copy.id
    }

    // MARK: - List Operations

    func addList(toBoardId boardId: UUID, title: String, wipLimit: Int? = nil) {
        guard let idx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        let position = boards[idx].lists.count
        let list = BoardList(title: title, position: position, wipLimit: wipLimit)
        boards[idx].lists.append(list)
        boards[idx].updatedAt = Date()
        logActivity(boardId: boardId, action: .listCreated, detail: "Created list \"\(title)\"", listTitle: title)
    }

    func updateListTitle(boardId: UUID, listId: UUID, title: String) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }),
              let lIdx = boards[bIdx].lists.firstIndex(where: { $0.id == listId }) else { return }
        boards[bIdx].lists[lIdx].title = title
        boards[bIdx].lists[lIdx].updatedAt = Date()
        boards[bIdx].updatedAt = Date()
    }

    func updateListWipLimit(boardId: UUID, listId: UUID, limit: Int?) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }),
              let lIdx = boards[bIdx].lists.firstIndex(where: { $0.id == listId }) else { return }
        boards[bIdx].lists[lIdx].wipLimit = limit
    }

    func toggleListCollapsed(boardId: UUID, listId: UUID) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }),
              let lIdx = boards[bIdx].lists.firstIndex(where: { $0.id == listId }) else { return }
        boards[bIdx].lists[lIdx].isCollapsed.toggle()
    }

    func archiveList(boardId: UUID, listId: UUID) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }),
              let lIdx = boards[bIdx].lists.firstIndex(where: { $0.id == listId }) else { return }
        let title = boards[bIdx].lists[lIdx].title
        boards[bIdx].lists[lIdx].isArchived = true
        boards[bIdx].lists[lIdx].updatedAt = Date()
        boards[bIdx].updatedAt = Date()
        logActivity(boardId: boardId, action: .listArchived, detail: "Archived list \"\(title)\"", listTitle: title)
    }

    func restoreList(boardId: UUID, listId: UUID) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }),
              let lIdx = boards[bIdx].lists.firstIndex(where: { $0.id == listId }) else { return }
        boards[bIdx].lists[lIdx].isArchived = false
    }

    func deleteList(boardId: UUID, listId: UUID) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        boards[bIdx].lists.removeAll { $0.id == listId }
        reindexLists(boardId: boardId)
        boards[bIdx].updatedAt = Date()
    }

    func moveList(boardId: UUID, fromIndex: Int, toIndex: Int) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        let activeLists = boards[bIdx].activeLists
        guard fromIndex >= 0, fromIndex < activeLists.count,
              toIndex >= 0, toIndex < activeLists.count,
              fromIndex != toIndex else { return }

        let movingList = activeLists[fromIndex]
        guard let actualFrom = boards[bIdx].lists.firstIndex(where: { $0.id == movingList.id }) else { return }
        let removed = boards[bIdx].lists.remove(at: actualFrom)

        let targetList = activeLists[toIndex]
        if let actualTo = boards[bIdx].lists.firstIndex(where: { $0.id == targetList.id }) {
            boards[bIdx].lists.insert(removed, at: actualTo)
        } else {
            boards[bIdx].lists.append(removed)
        }
        reindexLists(boardId: boardId)
    }

    private func reindexLists(boardId: UUID) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        for i in boards[bIdx].lists.indices {
            boards[bIdx].lists[i].position = i
        }
    }

    // MARK: - Card Operations

    func addCard(boardId: UUID, listId: UUID, title: String, priority: CardPriority? = nil) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }),
              let lIdx = boards[bIdx].lists.firstIndex(where: { $0.id == listId }) else { return }
        let position = boards[bIdx].lists[lIdx].cards.count
        let card = Card(title: title, position: position, priority: priority)
        boards[bIdx].lists[lIdx].cards.append(card)
        boards[bIdx].lists[lIdx].updatedAt = Date()
        boards[bIdx].updatedAt = Date()
        logActivity(boardId: boardId, action: .cardCreated, detail: "Created card \"\(title)\"",
                    cardTitle: title, listTitle: boards[bIdx].lists[lIdx].title)
    }

    func updateCard(boardId: UUID, listId: UUID, cardId: UUID, updater: (inout Card) -> Void) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }),
              let lIdx = boards[bIdx].lists.firstIndex(where: { $0.id == listId }),
              let cIdx = boards[bIdx].lists[lIdx].cards.firstIndex(where: { $0.id == cardId }) else { return }
        updater(&boards[bIdx].lists[lIdx].cards[cIdx])
        boards[bIdx].lists[lIdx].cards[cIdx].updatedAt = Date()
        boards[bIdx].updatedAt = Date()
    }

    func archiveCard(boardId: UUID, listId: UUID, cardId: UUID) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }),
              let lIdx = boards[bIdx].lists.firstIndex(where: { $0.id == listId }),
              let cIdx = boards[bIdx].lists[lIdx].cards.firstIndex(where: { $0.id == cardId }) else { return }
        let title = boards[bIdx].lists[lIdx].cards[cIdx].title
        boards[bIdx].lists[lIdx].cards[cIdx].isArchived = true
        logActivity(boardId: boardId, action: .cardArchived, detail: "Archived card \"\(title)\"",
                    cardTitle: title, listTitle: boards[bIdx].lists[lIdx].title)
    }

    func restoreCard(boardId: UUID, listId: UUID, cardId: UUID) {
        updateCard(boardId: boardId, listId: listId, cardId: cardId) { $0.isArchived = false }
    }

    func deleteCard(boardId: UUID, listId: UUID, cardId: UUID) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }),
              let lIdx = boards[bIdx].lists.firstIndex(where: { $0.id == listId }) else { return }
        boards[bIdx].lists[lIdx].cards.removeAll { $0.id == cardId }
        reindexCards(boardId: boardId, listId: listId)
        boards[bIdx].updatedAt = Date()
    }

    func moveCard(_ cardId: UUID, inBoard boardId: UUID, toListId: UUID, atIndex: Int) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }) else { return }

        var movingCard: Card?
        var sourceListTitle: String?
        for lIdx in boards[bIdx].lists.indices {
            if let cIdx = boards[bIdx].lists[lIdx].cards.firstIndex(where: { $0.id == cardId }) {
                movingCard = boards[bIdx].lists[lIdx].cards.remove(at: cIdx)
                sourceListTitle = boards[bIdx].lists[lIdx].title
                reindexCards(boardId: boardId, listId: boards[bIdx].lists[lIdx].id)
                break
            }
        }

        guard var card = movingCard,
              let targetLIdx = boards[bIdx].lists.firstIndex(where: { $0.id == toListId }) else { return }

        let insertAt = min(atIndex, boards[bIdx].lists[targetLIdx].cards.count)
        card.position = insertAt
        card.updatedAt = Date()
        boards[bIdx].lists[targetLIdx].cards.insert(card, at: insertAt)
        reindexCards(boardId: boardId, listId: toListId)
        boards[bIdx].updatedAt = Date()

        let targetTitle = boards[bIdx].lists[targetLIdx].title
        if sourceListTitle != targetTitle {
            logActivity(boardId: boardId, action: .cardMoved,
                        detail: "Moved \"\(card.title)\" from \(sourceListTitle ?? "?") to \(targetTitle)",
                        cardTitle: card.title, listTitle: targetTitle)
        }
    }

    private func reindexCards(boardId: UUID, listId: UUID) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }),
              let lIdx = boards[bIdx].lists.firstIndex(where: { $0.id == listId }) else { return }
        for i in boards[bIdx].lists[lIdx].cards.indices {
            boards[bIdx].lists[lIdx].cards[i].position = i
        }
    }

    // MARK: - Label Operations

    func addLabel(boardId: UUID, name: String, color: LabelColor) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        let label = CardLabel(name: name, color: color)
        boards[bIdx].labels.append(label)
    }

    func updateLabel(boardId: UUID, labelId: UUID, name: String? = nil, color: LabelColor? = nil) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }),
              let lIdx = boards[bIdx].labels.firstIndex(where: { $0.id == labelId }) else { return }
        if let name = name { boards[bIdx].labels[lIdx].name = name }
        if let color = color { boards[bIdx].labels[lIdx].color = color }
    }

    func deleteLabel(boardId: UUID, labelId: UUID) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        boards[bIdx].labels.removeAll { $0.id == labelId }
        for lIdx in boards[bIdx].lists.indices {
            for cIdx in boards[bIdx].lists[lIdx].cards.indices {
                boards[bIdx].lists[lIdx].cards[cIdx].labelIds.removeAll { $0 == labelId }
            }
        }
    }

    // MARK: - Checklist Operations

    func addChecklistItem(boardId: UUID, listId: UUID, cardId: UUID, title: String) {
        updateCard(boardId: boardId, listId: listId, cardId: cardId) { card in
            let position = card.checklistItems.count
            card.checklistItems.append(ChecklistItem(title: title, position: position))
        }
    }

    func toggleChecklistItem(boardId: UUID, listId: UUID, cardId: UUID, itemId: UUID) {
        updateCard(boardId: boardId, listId: listId, cardId: cardId) { card in
            if let idx = card.checklistItems.firstIndex(where: { $0.id == itemId }) {
                card.checklistItems[idx].isCompleted.toggle()
            }
        }
    }

    func deleteChecklistItem(boardId: UUID, listId: UUID, cardId: UUID, itemId: UUID) {
        updateCard(boardId: boardId, listId: listId, cardId: cardId) { card in
            card.checklistItems.removeAll { $0.id == itemId }
            for i in card.checklistItems.indices {
                card.checklistItems[i].position = i
            }
        }
    }

    func updateChecklistItemTitle(boardId: UUID, listId: UUID, cardId: UUID, itemId: UUID, title: String) {
        updateCard(boardId: boardId, listId: listId, cardId: cardId) { card in
            if let idx = card.checklistItems.firstIndex(where: { $0.id == itemId }) {
                card.checklistItems[idx].title = title
            }
        }
    }

    // MARK: - Dependency Operations

    func addDependency(boardId: UUID, listId: UUID, cardId: UUID, dependsOnId: UUID) {
        updateCard(boardId: boardId, listId: listId, cardId: cardId) { card in
            if card.dependsOn == nil { card.dependsOn = [] }
            if !card.dependsOn!.contains(dependsOnId) {
                card.dependsOn!.append(dependsOnId)
            }
        }
        logActivity(boardId: boardId, action: .dependencyAdded, detail: "Added dependency")
    }

    func removeDependency(boardId: UUID, listId: UUID, cardId: UUID, dependsOnId: UUID) {
        updateCard(boardId: boardId, listId: listId, cardId: cardId) { card in
            card.dependsOn?.removeAll { $0 == dependsOnId }
        }
    }

    // MARK: - Flow Map

    func ensureFlowMapPositions(_ boardId: UUID) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        if boards[bIdx].flowMapPositions == nil || boards[bIdx].flowMapPositions!.isEmpty {
            autoLayoutFlowMap(boardId)
        }
    }

    func autoLayoutFlowMap(_ boardId: UUID) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        var positions: [String: NodePosition] = [:]

        let lists = boards[bIdx].activeLists
        let columnSpacing: Double = 300
        let cardSpacing: Double = 130

        for (listIdx, list) in lists.enumerated() {
            let x = Double(listIdx) * columnSpacing + 250
            for (cardIdx, card) in list.activeCards.enumerated() {
                let y = Double(cardIdx) * cardSpacing + 200
                positions[card.id.uuidString] = NodePosition(x: x, y: y)
            }
        }

        withAnimation(DS.Animation.smooth) {
            boards[bIdx].flowMapPositions = positions
        }
    }

    func updateNodePosition(boardId: UUID, cardId: UUID, position: CGPoint) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        if boards[bIdx].flowMapPositions == nil {
            boards[bIdx].flowMapPositions = [:]
        }
        boards[bIdx].flowMapPositions?[cardId.uuidString] = NodePosition(position)
    }

    func nodePosition(boardId: UUID, cardId: UUID) -> CGPoint {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }),
              let pos = boards[bIdx].flowMapPositions?[cardId.uuidString] else {
            return CGPoint(x: 400, y: 300)
        }
        return pos.cgPoint
    }

    // MARK: - Activity Log

    func logActivity(boardId: UUID, action: ActivityAction, detail: String, cardTitle: String? = nil, listTitle: String? = nil) {
        guard let bIdx = boards.firstIndex(where: { $0.id == boardId }) else { return }
        if boards[bIdx].activities == nil { boards[bIdx].activities = [] }
        let entry = ActivityEntry(action: action, detail: detail, cardTitle: cardTitle, listTitle: listTitle)
        boards[bIdx].activities?.insert(entry, at: 0)
        // Keep max 200 entries
        if let count = boards[bIdx].activities?.count, count > 200 {
            boards[bIdx].activities?.removeLast(count - 200)
        }
    }

    // MARK: - Focus Timer

    func startFocusTimer(cardId: UUID, minutes: Int = 25) {
        focusCardId = cardId
        focusTimeRemaining = minutes * 60
        isFocusActive = true
        focusTimerRunning = true

        focusTimer?.cancel()
        focusTimer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, self.focusTimerRunning else { return }
                if self.focusTimeRemaining > 0 {
                    self.focusTimeRemaining -= 1
                } else {
                    self.completeFocusTimer()
                }
            }
    }

    func pauseFocusTimer() {
        focusTimerRunning = false
    }

    func resumeFocusTimer() {
        focusTimerRunning = true
    }

    func stopFocusTimer() {
        focusTimer?.cancel()
        focusTimer = nil
        isFocusActive = false
        focusTimerRunning = false
        focusCardId = nil
    }

    private func completeFocusTimer() {
        focusTimerRunning = false
        // Add time to card
        if let cardId = focusCardId, let context = findCardContext(cardId) {
            updateCard(boardId: context.board.id, listId: context.list.id, cardId: cardId) { card in
                card.timeSpentMinutes = (card.timeSpentMinutes ?? 0) + 25
            }
        }
        NSSound.beep()
    }

    // MARK: - Drag Support

    func clearDragState() {
        draggingCardId = nil
        draggingListId = nil
    }

    // MARK: - Navigation Helpers

    func openCard(_ cardId: UUID) {
        selectedCardId = cardId
        showCardDetail = true
    }

    func closeCardDetail() {
        showCardDetail = false
        selectedCardId = nil
    }

    func findCardContext(_ cardId: UUID) -> (board: Board, list: BoardList, card: Card)? {
        for board in boards {
            for list in board.lists {
                if let card = list.cards.first(where: { $0.id == cardId }) {
                    return (board, list, card)
                }
            }
        }
        return nil
    }

    // MARK: - Export

    func exportBoardAsJSON(_ boardId: UUID) -> String? {
        guard let board = boards.first(where: { $0.id == boardId }) else { return nil }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(board) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    func exportBoardAsMarkdown(_ boardId: UUID) -> String {
        guard let board = boards.first(where: { $0.id == boardId }) else { return "" }
        var md = "# \(board.title)\n\n"
        if let desc = board.description, !desc.isEmpty {
            md += "\(desc)\n\n"
        }
        md += "---\n\n"

        for list in board.activeLists {
            md += "## \(list.title)"
            if let wip = list.wipStatus { md += " [\(wip)]" }
            md += "\n\n"

            for card in list.activeCards {
                let priority = card.effectivePriority != .none ? " [\(card.effectivePriority.displayName)]" : ""
                md += "- **\(card.title)**\(priority)\n"
                if !card.description.isEmpty {
                    md += "  \(card.description)\n"
                }
                if let due = card.dueDate {
                    let fmt = DateFormatter()
                    fmt.dateStyle = .medium
                    md += "  Due: \(fmt.string(from: due))\(card.isOverdue ? " (OVERDUE)" : "")\n"
                }
                for item in card.checklistItems {
                    md += "  - [\(item.isCompleted ? "x" : " ")] \(item.title)\n"
                }
                md += "\n"
            }
        }
        return md
    }

    func exportBoardAsCSV(_ boardId: UUID) -> String {
        guard let board = boards.first(where: { $0.id == boardId }) else { return "" }
        var csv = "List,Title,Priority,Due Date,Labels,Checklist Progress,Description\n"

        for list in board.activeLists {
            for card in list.activeCards {
                let labels = board.labels
                    .filter { card.labelIds.contains($0.id) }
                    .map(\.name)
                    .joined(separator: "; ")
                let due = card.dueDate.map { ISO8601DateFormatter().string(from: $0) } ?? ""
                let progress = card.totalChecklistCount > 0 ? "\(card.completedChecklistCount)/\(card.totalChecklistCount)" : ""
                let desc = card.description.replacingOccurrences(of: "\"", with: "\"\"")
                csv += "\"\(list.title)\",\"\(card.title)\",\"\(card.effectivePriority.displayName)\",\"\(due)\",\"\(labels)\",\"\(progress)\",\"\(desc)\"\n"
            }
        }
        return csv
    }

    // MARK: - Command Palette Actions

    func paletteActions() -> [PaletteAction] {
        var actions: [PaletteAction] = []

        actions.append(PaletteAction("New Board", icon: "plus.rectangle", shortcut: "⌘N") {
            self.showNewBoard = true
        })
        actions.append(PaletteAction("New Board from Template", icon: "doc.on.doc") {
            self.showTemplates = true
        })
        actions.append(PaletteAction("Search", icon: "magnifyingglass", shortcut: "⌘F") {
            self.isSearching = true
        })
        actions.append(PaletteAction("Toggle Filters", icon: "line.3.horizontal.decrease.circle") {
            self.showFilterPanel.toggle()
        })

        if let board = selectedBoard {
            actions.append(PaletteAction("Board Statistics", icon: "chart.bar", subtitle: board.title) {
                self.showStatistics = true
            })
            actions.append(PaletteAction("Activity Log", icon: "clock.arrow.circlepath", subtitle: board.title) {
                self.showActivity = true
            })

            for mode in BoardViewMode.allCases {
                if mode != board.currentViewMode {
                    actions.append(PaletteAction("Switch to \(mode.displayName)", icon: mode.icon, subtitle: board.title) {
                        self.setViewMode(board.id, mode: mode)
                    })
                }
            }

            actions.append(PaletteAction("Export as JSON", icon: "doc.text", subtitle: board.title) {
                self.exportToFile(boardId: board.id, format: .json)
            })
            actions.append(PaletteAction("Export as Markdown", icon: "doc.richtext", subtitle: board.title) {
                self.exportToFile(boardId: board.id, format: .markdown)
            })
            actions.append(PaletteAction("Export as CSV", icon: "tablecells", subtitle: board.title) {
                self.exportToFile(boardId: board.id, format: .csv)
            })

            if board.currentViewMode == .flowMap {
                actions.append(PaletteAction("Auto-Layout Flow Map", icon: "arrow.triangle.branch") {
                    self.autoLayoutFlowMap(board.id)
                })
            }

            actions.append(PaletteAction("Add List", icon: "plus.rectangle.on.rectangle", subtitle: board.title) {
                // handled by board view
            })
        }

        for board in activeBoards where board.id != selectedBoardId {
            actions.append(PaletteAction("Go to \(board.title)", icon: board.icon, subtitle: "Board") {
                self.selectedBoardId = board.id
            })
        }

        return actions
    }

    enum ExportFormat { case json, markdown, csv }

    func exportToFile(boardId: UUID, format: ExportFormat) {
        guard let board = boards.first(where: { $0.id == boardId }) else { return }

        let content: String
        let ext: String
        switch format {
        case .json:
            content = exportBoardAsJSON(boardId) ?? "{}"
            ext = "json"
        case .markdown:
            content = exportBoardAsMarkdown(boardId)
            ext = "md"
        case .csv:
            content = exportBoardAsCSV(boardId)
            ext = "csv"
        }

        let panel = NSSavePanel()
        panel.nameFieldStringValue = "\(board.title).\(ext)"
        panel.allowedContentTypes = [.plainText]
        panel.begin { response in
            if response == .OK, let url = panel.url {
                try? content.write(to: url, atomically: true, encoding: .utf8)
            }
        }
    }

    // MARK: - Force Save

    func forceSave() {
        persistence.save(AppData(boards: boards))
    }
}
