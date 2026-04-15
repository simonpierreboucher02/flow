import SwiftUI

struct BoardView: View {
    let board: Board
    @ObservedObject var appState: AppState

    @State private var showAddList = false
    @State private var newListTitle = ""
    @FocusState private var addListFocused: Bool

    var body: some View {
        ScrollView(.horizontal, showsIndicators: true) {
            HStack(alignment: .top, spacing: DS.Spacing.md) {
                ForEach(board.activeLists) { list in
                    if list.isCollapsed {
                        CollapsedListView(list: list, board: board, appState: appState)
                    } else {
                        ListColumnView(list: list, board: board, appState: appState)
                    }
                }

                addListSection
            }
            .padding(DS.Spacing.xl)
            .padding(.bottom, DS.Spacing.xxxl)
        }
        .background(boardBackground)
    }

    // MARK: - Add List

    private var addListSection: some View {
        VStack(spacing: DS.Spacing.sm) {
            if showAddList {
                VStack(spacing: DS.Spacing.md) {
                    TextField("List title...", text: $newListTitle)
                        .textFieldStyle(.plain)
                        .font(.headline)
                        .focused($addListFocused)
                        .onSubmit { submitNewList() }
                        .onExitCommand { cancelAddList() }

                    HStack(spacing: DS.Spacing.sm) {
                        Button("Add List") { submitNewList() }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        Button(action: cancelAddList) {
                            Image(systemName: "xmark").font(.caption).foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                }
                .padding(DS.Spacing.md)
                .frame(width: DS.Size.listWidth)
                .listContainerStyle()
                .onAppear { addListFocused = true }
            } else {
                Button(action: { showAddList = true }) {
                    HStack(spacing: DS.Spacing.sm) {
                        Image(systemName: "plus").font(.subheadline)
                        Text("Add List").font(.subheadline).fontWeight(.medium)
                    }
                    .foregroundStyle(.secondary)
                    .padding(DS.Spacing.md)
                    .frame(width: DS.Size.listWidth, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: DS.Radius.lg)
                            .fill(Color.primary.opacity(0.04))
                            .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1, antialiased: true)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private var boardBackground: some View {
        ZStack {
            board.color.color.opacity(0.06)
            LinearGradient(
                colors: [board.color.color.opacity(0.04), .clear],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }

    private func submitNewList() {
        let trimmed = newListTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        withAnimation(DS.Animation.smooth) {
            appState.addList(toBoardId: board.id, title: trimmed)
        }
        newListTitle = ""
        addListFocused = true
    }

    private func cancelAddList() {
        newListTitle = ""
        showAddList = false
    }
}

// MARK: - Board Empty State

struct BoardEmptyState: View {
    let board: Board
    @ObservedObject var appState: AppState

    var body: some View {
        EmptyStateView(
            icon: "rectangle.3.group",
            title: "No lists yet",
            subtitle: "Add your first list to start organizing cards on this board.",
            actionTitle: "Add a List"
        ) {
            appState.addList(toBoardId: board.id, title: "To Do")
        }
        .background(
            board.color.color.opacity(0.04).ignoresSafeArea()
        )
    }
}
