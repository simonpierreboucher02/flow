import Foundation
import SwiftUI

// MARK: - Board Color Theme

enum BoardColor: String, Codable, CaseIterable, Identifiable {
    case blue, indigo, purple, pink, red, orange, green, teal, gray

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .blue:   return Color(red: 0.20, green: 0.49, blue: 0.82)
        case .indigo: return Color(red: 0.35, green: 0.34, blue: 0.84)
        case .purple: return Color(red: 0.58, green: 0.33, blue: 0.78)
        case .pink:   return Color(red: 0.82, green: 0.35, blue: 0.52)
        case .red:    return Color(red: 0.82, green: 0.30, blue: 0.30)
        case .orange: return Color(red: 0.85, green: 0.55, blue: 0.25)
        case .green:  return Color(red: 0.30, green: 0.69, blue: 0.47)
        case .teal:   return Color(red: 0.24, green: 0.65, blue: 0.68)
        case .gray:   return Color(red: 0.55, green: 0.55, blue: 0.58)
        }
    }

    var gradient: LinearGradient {
        LinearGradient(
            colors: [color, color.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var displayName: String { rawValue.capitalized }
}

// MARK: - Label Color

enum LabelColor: String, Codable, CaseIterable, Identifiable {
    case red, orange, yellow, green, blue, purple, pink, teal

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .red:    return Color(red: 0.87, green: 0.32, blue: 0.32)
        case .orange: return Color(red: 0.90, green: 0.58, blue: 0.26)
        case .yellow: return Color(red: 0.90, green: 0.78, blue: 0.28)
        case .green:  return Color(red: 0.34, green: 0.75, blue: 0.44)
        case .blue:   return Color(red: 0.30, green: 0.55, blue: 0.87)
        case .purple: return Color(red: 0.62, green: 0.40, blue: 0.85)
        case .pink:   return Color(red: 0.87, green: 0.40, blue: 0.58)
        case .teal:   return Color(red: 0.28, green: 0.70, blue: 0.72)
        }
    }

    var displayName: String { rawValue.capitalized }
}

// MARK: - Card Priority

enum CardPriority: String, Codable, CaseIterable, Identifiable {
    case critical, high, medium, low, none

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .critical: return "Critical"
        case .high: return "High"
        case .medium: return "Medium"
        case .low: return "Low"
        case .none: return "None"
        }
    }

    var icon: String {
        switch self {
        case .critical: return "exclamationmark.octagon.fill"
        case .high: return "arrow.up.circle.fill"
        case .medium: return "minus.circle.fill"
        case .low: return "arrow.down.circle.fill"
        case .none: return "circle"
        }
    }

    var color: Color {
        switch self {
        case .critical: return Color(red: 0.90, green: 0.20, blue: 0.20)
        case .high: return Color(red: 0.92, green: 0.50, blue: 0.20)
        case .medium: return Color(red: 0.85, green: 0.75, blue: 0.20)
        case .low: return Color(red: 0.40, green: 0.70, blue: 0.90)
        case .none: return .gray
        }
    }

    var sortOrder: Int {
        switch self {
        case .critical: return 0
        case .high: return 1
        case .medium: return 2
        case .low: return 3
        case .none: return 4
        }
    }
}

// MARK: - Card Cover Color

enum CardCoverColor: String, Codable, CaseIterable, Identifiable {
    case red, orange, yellow, green, blue, purple, pink, teal, indigo, mint

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .red:    return Color(red: 0.92, green: 0.35, blue: 0.35)
        case .orange: return Color(red: 0.95, green: 0.60, blue: 0.28)
        case .yellow: return Color(red: 0.95, green: 0.82, blue: 0.30)
        case .green:  return Color(red: 0.35, green: 0.78, blue: 0.48)
        case .blue:   return Color(red: 0.32, green: 0.58, blue: 0.92)
        case .purple: return Color(red: 0.65, green: 0.42, blue: 0.88)
        case .pink:   return Color(red: 0.92, green: 0.45, blue: 0.60)
        case .teal:   return Color(red: 0.30, green: 0.72, blue: 0.75)
        case .indigo: return Color(red: 0.38, green: 0.38, blue: 0.88)
        case .mint:   return Color(red: 0.45, green: 0.82, blue: 0.72)
        }
    }

    var displayName: String { rawValue.capitalized }
}

// MARK: - Board View Mode

enum BoardViewMode: String, Codable, CaseIterable, Identifiable {
    case kanban, flowMap, calendar, table

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .kanban: return "Board"
        case .flowMap: return "Flow Map"
        case .calendar: return "Calendar"
        case .table: return "Table"
        }
    }

    var icon: String {
        switch self {
        case .kanban: return "rectangle.split.3x1"
        case .flowMap: return "point.3.connected.trianglepath.dotted"
        case .calendar: return "calendar"
        case .table: return "tablecells"
        }
    }
}

// MARK: - Flow Map Node Position

struct NodePosition: Codable, Equatable {
    var x: Double
    var y: Double

    var cgPoint: CGPoint {
        CGPoint(x: x, y: y)
    }

    init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    init(_ point: CGPoint) {
        self.x = point.x
        self.y = point.y
    }
}

// MARK: - Activity Entry

struct ActivityEntry: Codable, Identifiable, Equatable {
    var id: UUID
    var timestamp: Date
    var action: ActivityAction
    var detail: String
    var cardTitle: String?
    var listTitle: String?

    init(action: ActivityAction, detail: String, cardTitle: String? = nil, listTitle: String? = nil) {
        self.id = UUID()
        self.timestamp = Date()
        self.action = action
        self.detail = detail
        self.cardTitle = cardTitle
        self.listTitle = listTitle
    }
}

enum ActivityAction: String, Codable {
    case cardCreated, cardMoved, cardArchived, cardDeleted, cardUpdated
    case listCreated, listArchived, listDeleted
    case labelAdded, labelRemoved
    case checklistCompleted, dueDateSet
    case priorityChanged, dependencyAdded, dependencyRemoved

    var icon: String {
        switch self {
        case .cardCreated: return "plus.rectangle"
        case .cardMoved: return "arrow.right"
        case .cardArchived: return "archivebox"
        case .cardDeleted: return "trash"
        case .cardUpdated: return "pencil"
        case .listCreated: return "plus.rectangle.on.rectangle"
        case .listArchived: return "archivebox"
        case .listDeleted: return "trash"
        case .labelAdded: return "tag"
        case .labelRemoved: return "tag.slash"
        case .checklistCompleted: return "checkmark.circle"
        case .dueDateSet: return "calendar.badge.clock"
        case .priorityChanged: return "flag"
        case .dependencyAdded: return "link"
        case .dependencyRemoved: return "link.badge.plus"
        }
    }
}

// MARK: - Checklist Item

struct ChecklistItem: Codable, Identifiable, Equatable, Hashable {
    var id: UUID
    var title: String
    var isCompleted: Bool
    var position: Int

    init(id: UUID = UUID(), title: String, isCompleted: Bool = false, position: Int = 0) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.position = position
    }
}

// MARK: - Card Label

struct CardLabel: Codable, Identifiable, Equatable, Hashable {
    var id: UUID
    var name: String
    var color: LabelColor

    init(id: UUID = UUID(), name: String, color: LabelColor) {
        self.id = id
        self.name = name
        self.color = color
    }
}

// MARK: - Card

struct Card: Codable, Identifiable, Equatable, Hashable {
    var id: UUID
    var title: String
    var description: String
    var dueDate: Date?
    var labelIds: [UUID]
    var checklistItems: [ChecklistItem]
    var position: Int
    var isArchived: Bool
    var createdAt: Date
    var updatedAt: Date

    // V2 fields (optional for backwards compat)
    var priority: CardPriority?
    var coverColor: CardCoverColor?
    var dependsOn: [UUID]?
    var timeSpentMinutes: Int?
    var notes: String?

    init(
        id: UUID = UUID(),
        title: String,
        description: String = "",
        dueDate: Date? = nil,
        labelIds: [UUID] = [],
        checklistItems: [ChecklistItem] = [],
        position: Int = 0,
        isArchived: Bool = false,
        priority: CardPriority? = nil,
        coverColor: CardCoverColor? = nil,
        dependsOn: [UUID]? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.dueDate = dueDate
        self.labelIds = labelIds
        self.checklistItems = checklistItems
        self.position = position
        self.isArchived = isArchived
        self.createdAt = Date()
        self.updatedAt = Date()
        self.priority = priority
        self.coverColor = coverColor
        self.dependsOn = dependsOn
        self.timeSpentMinutes = 0
        self.notes = nil
    }

    var completedChecklistCount: Int {
        checklistItems.filter(\.isCompleted).count
    }

    var totalChecklistCount: Int {
        checklistItems.count
    }

    var isOverdue: Bool {
        guard let due = dueDate else { return false }
        return due < Date() && !isArchived
    }

    var isDueSoon: Bool {
        guard let due = dueDate else { return false }
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        return due <= tomorrow && due >= Date()
    }

    var effectivePriority: CardPriority {
        priority ?? .none
    }

    var hasDependencies: Bool {
        !(dependsOn ?? []).isEmpty
    }
}

// MARK: - Board List (Column)

struct BoardList: Codable, Identifiable, Equatable, Hashable {
    var id: UUID
    var title: String
    var cards: [Card]
    var position: Int
    var isCollapsed: Bool
    var isArchived: Bool
    var createdAt: Date
    var updatedAt: Date

    // V2 fields
    var wipLimit: Int?
    var color: LabelColor?

    init(
        id: UUID = UUID(),
        title: String,
        cards: [Card] = [],
        position: Int = 0,
        isCollapsed: Bool = false,
        isArchived: Bool = false,
        wipLimit: Int? = nil,
        color: LabelColor? = nil
    ) {
        self.id = id
        self.title = title
        self.cards = cards
        self.position = position
        self.isCollapsed = isCollapsed
        self.isArchived = isArchived
        self.createdAt = Date()
        self.updatedAt = Date()
        self.wipLimit = wipLimit
        self.color = color
    }

    var activeCards: [Card] {
        cards.filter { !$0.isArchived }.sorted { $0.position < $1.position }
    }

    var archivedCards: [Card] {
        cards.filter(\.isArchived)
    }

    var isOverWipLimit: Bool {
        guard let limit = wipLimit, limit > 0 else { return false }
        return activeCards.count > limit
    }

    var wipStatus: String? {
        guard let limit = wipLimit, limit > 0 else { return nil }
        return "\(activeCards.count)/\(limit)"
    }
}

// MARK: - Board

struct Board: Codable, Identifiable, Equatable {
    var id: UUID
    var title: String
    var icon: String
    var color: BoardColor
    var labels: [CardLabel]
    var lists: [BoardList]
    var isFavorite: Bool
    var isArchived: Bool
    var createdAt: Date
    var updatedAt: Date

    // V2 fields
    var viewMode: BoardViewMode?
    var flowMapPositions: [String: NodePosition]?
    var activities: [ActivityEntry]?
    var description: String?

    init(
        id: UUID = UUID(),
        title: String,
        icon: String = "rectangle.on.rectangle",
        color: BoardColor = .blue,
        labels: [CardLabel] = CardLabel.defaults,
        lists: [BoardList] = [],
        isFavorite: Bool = false,
        isArchived: Bool = false,
        description: String? = nil
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.color = color
        self.labels = labels
        self.lists = lists
        self.isFavorite = isFavorite
        self.isArchived = isArchived
        self.createdAt = Date()
        self.updatedAt = Date()
        self.viewMode = .kanban
        self.flowMapPositions = [:]
        self.activities = []
        self.description = description
    }

    var activeLists: [BoardList] {
        lists.filter { !$0.isArchived }.sorted { $0.position < $1.position }
    }

    var archivedLists: [BoardList] {
        lists.filter(\.isArchived)
    }

    var totalActiveCards: Int {
        activeLists.reduce(0) { $0 + $1.activeCards.count }
    }

    var allActiveCards: [Card] {
        activeLists.flatMap(\.activeCards)
    }

    var overdueCards: [Card] {
        allActiveCards.filter(\.isOverdue)
    }

    var dueSoonCards: [Card] {
        allActiveCards.filter(\.isDueSoon)
    }

    var currentViewMode: BoardViewMode {
        viewMode ?? .kanban
    }

    func listForCard(_ cardId: UUID) -> BoardList? {
        lists.first { list in list.cards.contains { $0.id == cardId } }
    }

    func cardById(_ cardId: UUID) -> Card? {
        allActiveCards.first { $0.id == cardId }
    }

    // Stats
    var cardsByPriority: [CardPriority: Int] {
        var counts: [CardPriority: Int] = [:]
        for card in allActiveCards {
            let p = card.effectivePriority
            counts[p, default: 0] += 1
        }
        return counts
    }

    var completionRate: Double {
        let total = allActiveCards.flatMap(\.checklistItems)
        guard !total.isEmpty else { return 0 }
        let done = total.filter(\.isCompleted).count
        return Double(done) / Double(total.count)
    }
}

// MARK: - Default Labels

extension CardLabel {
    static let defaults: [CardLabel] = [
        CardLabel(name: "Bug", color: .red),
        CardLabel(name: "Feature", color: .blue),
        CardLabel(name: "Improvement", color: .green),
        CardLabel(name: "Urgent", color: .orange),
        CardLabel(name: "Design", color: .purple),
        CardLabel(name: "Documentation", color: .yellow),
    ]
}

// MARK: - App Data (Root Container)

struct AppData: Codable {
    var boards: [Board]

    init(boards: [Board] = []) {
        self.boards = boards
    }
}

// MARK: - Filter State

struct FilterState: Equatable {
    var priorities: Set<CardPriority> = []
    var labelIds: Set<UUID> = []
    var showOverdueOnly: Bool = false
    var showDueSoonOnly: Bool = false
    var hideCompleted: Bool = false

    var isActive: Bool {
        !priorities.isEmpty || !labelIds.isEmpty || showOverdueOnly || showDueSoonOnly || hideCompleted
    }

    func matches(_ card: Card) -> Bool {
        if !priorities.isEmpty && !priorities.contains(card.effectivePriority) { return false }
        if !labelIds.isEmpty && card.labelIds.filter({ labelIds.contains($0) }).isEmpty { return false }
        if showOverdueOnly && !card.isOverdue { return false }
        if showDueSoonOnly && !card.isDueSoon && !card.isOverdue { return false }
        return true
    }
}

// MARK: - Command Palette Action

struct PaletteAction: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String?
    let icon: String
    let shortcut: String?
    let action: () -> Void

    init(_ title: String, icon: String, subtitle: String? = nil, shortcut: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.subtitle = subtitle
        self.shortcut = shortcut
        self.action = action
    }
}

// MARK: - Board Template

struct BoardTemplate: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let icon: String
    let color: BoardColor
    let lists: [String]
    let sampleCards: [String: [String]] // list title -> card titles

    static let templates: [BoardTemplate] = [
        BoardTemplate(
            name: "Project Management",
            description: "Track tasks from backlog to done",
            icon: "briefcase",
            color: .blue,
            lists: ["Backlog", "To Do", "In Progress", "Review", "Done"],
            sampleCards: [
                "Backlog": ["Research competitors", "Define user personas"],
                "To Do": ["Set up project structure", "Design wireframes"],
                "In Progress": ["Build landing page"],
            ]
        ),
        BoardTemplate(
            name: "Software Sprint",
            description: "Agile sprint board with swimlanes",
            icon: "bolt",
            color: .purple,
            lists: ["Sprint Backlog", "In Development", "Code Review", "QA Testing", "Done"],
            sampleCards: [
                "Sprint Backlog": ["User authentication", "API rate limiting"],
                "In Development": ["Dashboard redesign"],
            ]
        ),
        BoardTemplate(
            name: "Content Calendar",
            description: "Plan and track content creation",
            icon: "pencil",
            color: .orange,
            lists: ["Ideas", "Drafting", "Editing", "Ready to Publish", "Published"],
            sampleCards: [
                "Ideas": ["Blog post: 2025 trends", "Video tutorial"],
                "Drafting": ["Newsletter #42"],
            ]
        ),
        BoardTemplate(
            name: "Product Roadmap",
            description: "Long-term product planning",
            icon: "map",
            color: .teal,
            lists: ["Now", "Next", "Later", "Exploring"],
            sampleCards: [
                "Now": ["Mobile app v2", "Performance optimization"],
                "Next": ["AI assistant integration"],
                "Later": ["International expansion"],
            ]
        ),
        BoardTemplate(
            name: "Bug Tracking",
            description: "Track and resolve issues",
            icon: "ladybug",
            color: .red,
            lists: ["Reported", "Confirmed", "In Progress", "Fixed", "Verified"],
            sampleCards: [
                "Reported": ["Login timeout on slow connections"],
                "Confirmed": ["Search results pagination broken"],
            ]
        ),
        BoardTemplate(
            name: "Personal Goals",
            description: "Track personal milestones",
            icon: "star",
            color: .green,
            lists: ["Goals", "Working On", "Completed", "Reflections"],
            sampleCards: [
                "Goals": ["Read 24 books this year", "Run a half marathon"],
                "Working On": ["Learn SwiftUI"],
            ]
        ),
        BoardTemplate(
            name: "Empty Board",
            description: "Start from scratch",
            icon: "rectangle.on.rectangle",
            color: .gray,
            lists: [],
            sampleCards: [:]
        ),
    ]
}

// MARK: - Search Result

struct SearchResult: Identifiable {
    let id = UUID()
    let type: ResultType
    let title: String
    let boardId: UUID
    let boardTitle: String
    var listTitle: String?
    var cardId: UUID?

    enum ResultType {
        case board, card
    }
}

// MARK: - Statistics Data Point

struct StatDataPoint: Identifiable {
    let id = UUID()
    let label: String
    let value: Double
    let color: Color
}
