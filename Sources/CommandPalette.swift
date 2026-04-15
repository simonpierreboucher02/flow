import SwiftUI

struct CommandPaletteView: View {
    @ObservedObject var appState: AppState
    @State private var query: String = ""
    @State private var selectedIndex: Int = 0
    @FocusState private var isFocused: Bool

    private var filteredActions: [PaletteAction] {
        let actions = appState.paletteActions()
        guard !query.isEmpty else { return actions }
        let q = query.lowercased()
        return actions.filter {
            $0.title.lowercased().contains(q) ||
            ($0.subtitle?.lowercased().contains(q) ?? false)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search field
            HStack(spacing: DS.Spacing.md) {
                Image(systemName: "command")
                    .font(.body)
                    .foregroundStyle(.secondary)

                TextField("Type a command...", text: $query)
                    .textFieldStyle(.plain)
                    .font(.title3)
                    .focused($isFocused)
                    .onSubmit {
                        executeSelected()
                    }
                    .onExitCommand {
                        appState.showCommandPalette = false
                    }

                if !query.isEmpty {
                    Button(action: { query = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.tertiary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(DS.Spacing.lg)

            Divider()

            // Actions list
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: DS.Spacing.xxs) {
                        ForEach(Array(filteredActions.enumerated()), id: \.element.id) { index, action in
                            CommandRow(
                                action: action,
                                isSelected: index == selectedIndex
                            ) {
                                executeAction(action)
                            }
                            .id(index)
                        }

                        if filteredActions.isEmpty {
                            VStack(spacing: DS.Spacing.sm) {
                                Image(systemName: "magnifyingglass")
                                    .font(.title3)
                                    .foregroundStyle(.quaternary)
                                Text("No matching commands")
                                    .font(.subheadline)
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(.vertical, DS.Spacing.xxl)
                        }
                    }
                    .padding(DS.Spacing.sm)
                }
                .onChange(of: selectedIndex) { _, newValue in
                    proxy.scrollTo(newValue, anchor: .center)
                }
            }
        }
        .frame(width: DS.Size.commandPaletteWidth, height: 380)
        .glassStyle()
        .onAppear {
            isFocused = true
            selectedIndex = 0
        }
        .onChange(of: query) { _, _ in
            selectedIndex = 0
        }
        .onKeyPress(.upArrow) {
            selectedIndex = max(0, selectedIndex - 1)
            return .handled
        }
        .onKeyPress(.downArrow) {
            selectedIndex = min(filteredActions.count - 1, selectedIndex + 1)
            return .handled
        }
    }

    private func executeSelected() {
        guard selectedIndex < filteredActions.count else { return }
        executeAction(filteredActions[selectedIndex])
    }

    private func executeAction(_ action: PaletteAction) {
        appState.showCommandPalette = false
        query = ""
        action.action()
    }
}

// MARK: - Command Row

struct CommandRow: View {
    let action: PaletteAction
    let isSelected: Bool
    let onExecute: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: onExecute) {
            HStack(spacing: DS.Spacing.md) {
                Image(systemName: action.icon)
                    .font(.subheadline)
                    .foregroundStyle(isSelected ? .primary : .secondary)
                    .frame(width: 22)

                VStack(alignment: .leading, spacing: 0) {
                    Text(action.title)
                        .font(.subheadline)
                        .fontWeight(.medium)

                    if let subtitle = action.subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }

                Spacer()

                if let shortcut = action.shortcut {
                    Text(shortcut)
                        .font(.caption)
                        .foregroundStyle(.quaternary)
                        .padding(.horizontal, DS.Spacing.sm)
                        .padding(.vertical, DS.Spacing.xxs)
                        .background(
                            RoundedRectangle(cornerRadius: DS.Radius.sm)
                                .fill(Color.primary.opacity(0.05))
                        )
                }
            }
            .padding(.horizontal, DS.Spacing.md)
            .padding(.vertical, DS.Spacing.sm)
            .contentShape(Rectangle())
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.md)
                    .fill(isSelected ? Color.accentColor.opacity(0.15) : (isHovered ? Color.hoverHighlight : Color.clear))
            )
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}
