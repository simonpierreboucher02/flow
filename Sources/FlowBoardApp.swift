import SwiftUI

@main
struct FlowBoardApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView(appState: appState)
                .frame(minWidth: 800, minHeight: 500)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: false))
        .defaultSize(width: 1200, height: 750)
        .commands {
            appCommands
        }
    }

    @CommandsBuilder
    private var appCommands: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Board") {
                appState.showNewBoard = true
            }
            .keyboardShortcut("n", modifiers: .command)

            Button("New Board from Template") {
                appState.showTemplates = true
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])
        }

        CommandGroup(after: .textEditing) {
            Button("Search") {
                appState.isSearching = true
            }
            .keyboardShortcut("f", modifiers: .command)

            Button("Command Palette") {
                appState.showCommandPalette = true
            }
            .keyboardShortcut("k", modifiers: .command)

            Button("Toggle Filters") {
                appState.showFilterPanel.toggle()
            }
            .keyboardShortcut("l", modifiers: .command)
        }

        CommandGroup(after: .sidebar) {
            if let board = appState.selectedBoard {
                Menu("View Mode") {
                    ForEach(BoardViewMode.allCases) { mode in
                        Button(mode.displayName) {
                            appState.setViewMode(board.id, mode: mode)
                        }
                    }
                }

                Button("Statistics") {
                    appState.showStatistics = true
                }
                .keyboardShortcut("i", modifiers: [.command, .shift])
            }
        }
    }
}
