import SwiftUI

struct NewBoardView: View {
    @ObservedObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var selectedColor: BoardColor = .blue
    @State private var selectedIcon = "rectangle.on.rectangle"
    @FocusState private var titleFocused: Bool

    private let iconOptions = [
        "rectangle.on.rectangle",
        "star",
        "heart",
        "bolt",
        "leaf",
        "flame",
        "drop",
        "moon",
        "sun.max",
        "cloud",
        "mountain.2",
        "airplane",
        "house",
        "building.2",
        "briefcase",
        "cart",
        "gift",
        "flag",
        "bell",
        "lightbulb",
        "book",
        "pencil",
        "paintbrush",
        "wrench.and.screwdriver",
        "gearshape",
        "music.note",
        "camera",
        "gamecontroller",
        "trophy",
        "target",
    ]

    var body: some View {
        VStack(spacing: DS.Spacing.xxl) {
            // Header
            VStack(spacing: DS.Spacing.sm) {
                Text("New Board")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("Create a new board to organize your work")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            // Preview
            boardPreview

            // Title
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                Text("Board Name")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)

                TextField("My Project", text: $title)
                    .textFieldStyle(.roundedBorder)
                    .focused($titleFocused)
                    .onSubmit {
                        createBoard()
                    }
            }

            // Color
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                Text("Color")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)

                BoardColorPicker(selectedColor: $selectedColor)
            }

            // Icons
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                Text("Icon")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)

                iconGrid
            }

            Spacer()

            // Actions
            HStack {
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Spacer()

                Button("Create Board") {
                    createBoard()
                }
                .buttonStyle(.borderedProminent)
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(DS.Spacing.xxl)
        .frame(width: 420, height: 560)
        .onAppear {
            titleFocused = true
        }
    }

    // MARK: - Board Preview

    private var boardPreview: some View {
        HStack(spacing: DS.Spacing.sm) {
            Image(systemName: selectedIcon)
                .font(.title3)
                .foregroundStyle(.white)

            Text(title.isEmpty ? "My Project" : title)
                .font(.headline)
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .padding(DS.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .fill(
                    LinearGradient(
                        colors: [selectedColor.color, selectedColor.color.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .animation(DS.Animation.quick, value: selectedColor)
    }

    // MARK: - Icon Grid

    private var iconGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 10), spacing: DS.Spacing.sm) {
            ForEach(iconOptions, id: \.self) { icon in
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .frame(width: 28, height: 28)
                    .foregroundStyle(selectedIcon == icon ? .white : .secondary)
                    .background(
                        RoundedRectangle(cornerRadius: DS.Radius.sm)
                            .fill(selectedIcon == icon ? selectedColor.color : Color.clear)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: DS.Radius.sm)
                            .strokeBorder(
                                selectedIcon == icon ? Color.clear : Color.secondary.opacity(0.2),
                                lineWidth: 1
                            )
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedIcon = icon
                    }
            }
        }
    }

    // MARK: - Actions

    private func createBoard() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        appState.createBoard(title: trimmed, color: selectedColor, icon: selectedIcon)
        dismiss()
    }
}
