import SwiftUI

struct SearchOverlay: View {
    @ObservedObject var appState: AppState
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Search field
            HStack(spacing: DS.Spacing.md) {
                Image(systemName: "magnifyingglass")
                    .font(.body)
                    .foregroundStyle(.secondary)

                TextField("Search boards, cards...", text: $appState.searchQuery)
                    .textFieldStyle(.plain)
                    .font(.body)
                    .focused($isFocused)
                    .onExitCommand {
                        closeSearch()
                    }

                if !appState.searchQuery.isEmpty {
                    Button(action: { appState.searchQuery = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .buttonStyle(.plain)
                }

                Button("Done") {
                    closeSearch()
                }
                .buttonStyle(.plain)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            .padding(DS.Spacing.lg)

            Divider()

            // Results
            if appState.searchQuery.isEmpty {
                VStack(spacing: DS.Spacing.lg) {
                    Spacer()
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 32, weight: .light))
                        .foregroundStyle(.quaternary)
                    Text("Type to search")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                    Spacer()
                }
            } else if appState.searchResults.isEmpty {
                VStack(spacing: DS.Spacing.lg) {
                    Spacer()
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 32, weight: .light))
                        .foregroundStyle(.quaternary)
                    Text("No results found")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: DS.Spacing.xxs) {
                        ForEach(appState.searchResults) { result in
                            SearchResultRow(result: result) {
                                selectResult(result)
                            }
                        }
                    }
                    .padding(DS.Spacing.sm)
                }
            }
        }
        .frame(width: 420, height: 360)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.xl))
        .shadow(color: Color.black.opacity(0.15), radius: 20, y: 8)
        .onAppear {
            isFocused = true
        }
    }

    private func closeSearch() {
        appState.searchQuery = ""
        appState.isSearching = false
    }

    private func selectResult(_ result: SearchResult) {
        appState.selectedBoardId = result.boardId
        if let cardId = result.cardId {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                appState.openCard(cardId)
            }
        }
        closeSearch()
    }
}

// MARK: - Search Result Row

struct SearchResultRow: View {
    let result: SearchResult
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: DS.Spacing.md) {
                Image(systemName: result.type == .board ? "rectangle.on.rectangle" : "doc.text")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(width: 20)

                VStack(alignment: .leading, spacing: DS.Spacing.xxs) {
                    Text(result.title)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    HStack(spacing: DS.Spacing.xs) {
                        Text(result.boardTitle)
                            .font(.caption)
                            .foregroundStyle(.tertiary)

                        if let listTitle = result.listTitle {
                            Text("·")
                                .font(.caption)
                                .foregroundStyle(.quaternary)
                            Text(listTitle)
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }

                Spacer()
            }
            .padding(.horizontal, DS.Spacing.md)
            .padding(.vertical, DS.Spacing.sm)
            .contentShape(Rectangle())
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.md)
                    .fill(isHovered ? Color.hoverHighlight : Color.clear)
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}
