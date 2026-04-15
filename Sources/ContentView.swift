import SwiftUI

struct ContentView: View {
    @ObservedObject var appState: AppState

    var body: some View {
        NavigationSplitView {
            SidebarView(appState: appState)
        } detail: {
            ZStack {
                detailContent

                // Filter panel overlay
                if appState.showFilterPanel, let board = appState.selectedBoard {
                    HStack(spacing: 0) {
                        Spacer()
                        FilterPanelView(appState: appState, board: board)
                            .transition(.move(edge: .trailing))
                    }
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
        .toolbar {
            toolbarContent
        }
        // Sheets
        .sheet(isPresented: $appState.showNewBoard) {
            NewBoardView(appState: appState)
        }
        .sheet(isPresented: $appState.showCardDetail) {
            cardDetailSheet
        }
        .sheet(isPresented: $appState.showStatistics) {
            if let board = appState.selectedBoard {
                StatisticsView(board: board, appState: appState)
            }
        }
        .sheet(isPresented: $appState.showActivity) {
            if let board = appState.selectedBoard {
                ActivityView(board: board, appState: appState)
            }
        }
        .sheet(isPresented: $appState.showTemplates) {
            TemplatePickerView(appState: appState)
        }
        // Search overlay
        .overlay {
            if appState.isSearching {
                searchOverlay
            }
        }
        // Command palette overlay
        .overlay {
            if appState.showCommandPalette {
                commandPaletteOverlay
            }
        }
        // Focus timer
        .overlay(alignment: .bottomTrailing) {
            if appState.isFocusActive {
                FocusTimerView(appState: appState)
                    .padding(DS.Spacing.xl)
                    .transition(.scale(scale: 0.8).combined(with: .opacity))
            }
        }
        .animation(DS.Animation.standard, value: appState.isSearching)
        .animation(DS.Animation.smooth, value: appState.showCommandPalette)
        .animation(DS.Animation.smooth, value: appState.isFocusActive)
        .animation(DS.Animation.standard, value: appState.showFilterPanel)
    }

    // MARK: - Detail Content

    @ViewBuilder
    private var detailContent: some View {
        if let board = appState.selectedBoard {
            if board.activeLists.isEmpty && board.currentViewMode == .kanban {
                BoardEmptyState(board: board, appState: appState)
            } else {
                switch board.currentViewMode {
                case .kanban:
                    BoardView(board: board, appState: appState)
                case .flowMap:
                    FlowMapView(board: board, appState: appState)
                case .calendar:
                    CalendarBoardView(board: board, appState: appState)
                case .table:
                    TableBoardView(board: board, appState: appState)
                }
            }
        } else {
            EmptyStateView(
                icon: "square.on.square.dashed",
                title: "Welcome to FlowBoard",
                subtitle: "Create a board to get started, or pick a template.",
                actionTitle: "Create a Board"
            ) {
                appState.showNewBoard = true
            }
        }
    }

    // MARK: - Search Overlay

    private var searchOverlay: some View {
        ZStack {
            Color.black.opacity(0.2)
                .ignoresSafeArea()
                .onTapGesture {
                    appState.isSearching = false
                    appState.searchQuery = ""
                }

            SearchOverlay(appState: appState)
        }
        .transition(.opacity)
    }

    // MARK: - Command Palette Overlay

    private var commandPaletteOverlay: some View {
        ZStack {
            Color.black.opacity(0.25)
                .ignoresSafeArea()
                .onTapGesture {
                    appState.showCommandPalette = false
                }

            CommandPaletteView(appState: appState)
                .transition(.scale(scale: 0.95).combined(with: .opacity))
        }
    }

    // MARK: - Card Detail Sheet

    @ViewBuilder
    private var cardDetailSheet: some View {
        if let cardId = appState.selectedCardId,
           let context = appState.findCardContext(cardId) {
            CardDetailView(
                cardId: cardId,
                boardId: context.board.id,
                listId: context.list.id,
                appState: appState
            )
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .automatic) {
            if let board = appState.selectedBoard {
                Circle()
                    .fill(board.color.color)
                    .frame(width: 10, height: 10)

                Text(board.title)
                    .font(.headline)
                    .fontWeight(.semibold)

                // View mode picker
                ViewModePicker(currentMode: board.currentViewMode) { mode in
                    withAnimation(DS.Animation.standard) {
                        appState.setViewMode(board.id, mode: mode)
                    }
                }
            }

            Spacer()

            // Filter indicator
            if appState.filterState.isActive {
                Button(action: {
                    withAnimation { appState.filterState = FilterState() }
                }) {
                    HStack(spacing: DS.Spacing.xs) {
                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
                        Text("Filtered")
                            .font(.caption)
                    }
                    .foregroundStyle(.orange)
                }
                .help("Clear filters")
            }

            // Filter toggle
            Button(action: {
                withAnimation(DS.Animation.standard) {
                    appState.showFilterPanel.toggle()
                }
            }) {
                Image(systemName: "line.3.horizontal.decrease.circle")
            }
            .help("Toggle Filters")

            // Statistics
            if appState.selectedBoard != nil {
                Button(action: { appState.showStatistics = true }) {
                    Image(systemName: "chart.bar")
                }
                .help("Board Statistics")
            }

            // Search
            Button(action: { appState.isSearching.toggle() }) {
                Image(systemName: "magnifyingglass")
            }
            .help("Search (⌘F)")
            .keyboardShortcut("f", modifiers: .command)

            // Command palette
            Button(action: { appState.showCommandPalette.toggle() }) {
                Image(systemName: "command")
            }
            .help("Command Palette (⌘K)")
            .keyboardShortcut("k", modifiers: .command)

            // New board
            Button(action: { appState.showNewBoard = true }) {
                Image(systemName: "plus")
            }
            .help("New Board (⌘N)")
            .keyboardShortcut("n", modifiers: .command)
        }
    }
}
