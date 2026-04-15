import SwiftUI

struct SidebarView: View {
    @ObservedObject var appState: AppState

    var body: some View {
        List(selection: $appState.selectedBoardId) {
            // Quick Stats
            if !appState.activeBoards.isEmpty {
                Section {
                    HStack(spacing: DS.Spacing.lg) {
                        MiniStat(value: "\(appState.activeBoards.count)", label: "Boards", icon: "rectangle.on.rectangle")
                        MiniStat(value: "\(appState.totalActiveCards)", label: "Cards", icon: "rectangle.stack")
                        if appState.totalOverdueCards > 0 {
                            MiniStat(value: "\(appState.totalOverdueCards)", label: "Overdue", icon: "exclamationmark.triangle", color: .red)
                        }
                    }
                    .padding(.vertical, DS.Spacing.xs)
                }
            }

            // Favorites
            if !appState.favoriteBoards.isEmpty {
                Section("Favorites") {
                    ForEach(appState.favoriteBoards) { board in
                        SidebarBoardRow(board: board, appState: appState)
                            .tag(board.id)
                    }
                }
            }

            // All Boards
            Section("Boards") {
                ForEach(appState.activeBoards) { board in
                    SidebarBoardRow(board: board, appState: appState)
                        .tag(board.id)
                }
            }

            // Archived
            if !appState.archivedBoards.isEmpty {
                Section {
                    DisclosureGroup(isExpanded: $appState.showArchived) {
                        ForEach(appState.archivedBoards) { board in
                            SidebarBoardRow(board: board, appState: appState, isArchived: true)
                                .tag(board.id)
                        }
                    } label: {
                        Label("Archived", systemImage: "archivebox")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .frame(minWidth: 200, idealWidth: DS.Size.sidebarWidth)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            sidebarFooter
        }
    }

    private var sidebarFooter: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: DS.Spacing.md) {
                Button(action: { appState.showNewBoard = true }) {
                    Label("New Board", systemImage: "plus")
                        .font(.subheadline).fontWeight(.medium)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)

                Spacer()

                Button(action: { appState.showTemplates = true }) {
                    Image(systemName: "doc.on.doc")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .help("Board Templates")
            }
            .padding(DS.Spacing.md)
        }
    }
}

// MARK: - Mini Stat

struct MiniStat: View {
    let value: String
    let label: String
    let icon: String
    var color: Color = .secondary

    var body: some View {
        VStack(spacing: DS.Spacing.xxs) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(color)
            Text(value)
                .font(.caption)
                .fontWeight(.bold)
            Text(label)
                .font(.system(size: 9))
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Sidebar Board Row

struct SidebarBoardRow: View {
    let board: Board
    @ObservedObject var appState: AppState
    var isArchived: Bool = false

    @State private var isHovered = false

    var body: some View {
        HStack(spacing: DS.Spacing.sm) {
            RoundedRectangle(cornerRadius: 3)
                .fill(board.color.color)
                .frame(width: 6, height: 20)

            Image(systemName: board.icon)
                .font(.caption)
                .foregroundStyle(board.color.color)
                .frame(width: 18)

            Text(board.title)
                .font(.subheadline)
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer()

            if board.isFavorite && !isArchived {
                Image(systemName: "star.fill")
                    .font(.caption2)
                    .foregroundStyle(.orange)
            }

            // View mode indicator
            if !isArchived, let mode = board.viewMode, mode != .kanban {
                Image(systemName: mode.icon)
                    .font(.system(size: 9))
                    .foregroundStyle(.quaternary)
            }

            if !isArchived {
                Text("\(board.totalActiveCards)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, DS.Spacing.xxs)
        .onHover { isHovered = $0 }
        .contextMenu { boardContextMenu }
    }

    @ViewBuilder
    private var boardContextMenu: some View {
        if isArchived {
            Button("Restore") { appState.restoreBoard(board.id) }
            Divider()
            Button("Delete Permanently", role: .destructive) { appState.deleteBoard(board.id) }
        } else {
            Button(board.isFavorite ? "Remove from Favorites" : "Add to Favorites") {
                appState.toggleFavorite(board.id)
            }
            Button("Duplicate") { appState.duplicateBoard(board.id) }

            Divider()

            Menu("View As") {
                ForEach(BoardViewMode.allCases) { mode in
                    Button(action: { appState.setViewMode(board.id, mode: mode) }) {
                        HStack {
                            Image(systemName: mode.icon)
                            Text(mode.displayName)
                            if board.currentViewMode == mode {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            }

            Button("Statistics...") {
                appState.selectedBoardId = board.id
                appState.showStatistics = true
            }

            Button("Activity Log...") {
                appState.selectedBoardId = board.id
                appState.showActivity = true
            }

            Divider()

            Menu("Export") {
                Button("JSON") { appState.exportToFile(boardId: board.id, format: .json) }
                Button("Markdown") { appState.exportToFile(boardId: board.id, format: .markdown) }
                Button("CSV") { appState.exportToFile(boardId: board.id, format: .csv) }
            }

            Divider()

            Button("Archive") { appState.archiveBoard(board.id) }
            Button("Delete", role: .destructive) { appState.deleteBoard(board.id) }
        }
    }
}
