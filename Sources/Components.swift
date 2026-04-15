import SwiftUI

// MARK: - Inline Editable Text

struct InlineEditableText: View {
    let text: String
    let placeholder: String
    let font: Font
    let fontWeight: Font.Weight
    let onCommit: (String) -> Void

    @State private var isEditing = false
    @State private var editText = ""

    init(
        _ text: String,
        placeholder: String = "Untitled",
        font: Font = .body,
        fontWeight: Font.Weight = .regular,
        onCommit: @escaping (String) -> Void
    ) {
        self.text = text
        self.placeholder = placeholder
        self.font = font
        self.fontWeight = fontWeight
        self.onCommit = onCommit
    }

    var body: some View {
        if isEditing {
            TextField(placeholder, text: $editText, onCommit: {
                commitEdit()
            })
            .font(font)
            .fontWeight(fontWeight)
            .textFieldStyle(.plain)
            .onExitCommand {
                isEditing = false
            }
            .onAppear {
                editText = text
            }
        } else {
            Text(text.isEmpty ? placeholder : text)
                .font(font)
                .fontWeight(fontWeight)
                .foregroundStyle(text.isEmpty ? .secondary : .primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture(count: 2) {
                    editText = text
                    isEditing = true
                }
        }
    }

    private func commitEdit() {
        let trimmed = editText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            onCommit(trimmed)
        }
        isEditing = false
    }
}

// MARK: - Label Pill

struct LabelPill: View {
    let label: CardLabel
    var compact: Bool = true

    var body: some View {
        if compact {
            RoundedRectangle(cornerRadius: DS.Radius.sm)
                .fill(label.color.color)
                .frame(width: DS.Size.labelPillWidth, height: DS.Size.labelPillHeight)
                .help(label.name)
        } else {
            Text(label.name)
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundStyle(.white)
                .padding(.horizontal, DS.Spacing.sm)
                .padding(.vertical, DS.Spacing.xxs)
                .background(
                    RoundedRectangle(cornerRadius: DS.Radius.sm)
                        .fill(label.color.color)
                )
        }
    }
}

// MARK: - Priority Badge

struct PriorityBadge: View {
    let priority: CardPriority
    var compact: Bool = true

    var body: some View {
        if compact {
            Image(systemName: priority.icon)
                .font(.caption2)
                .foregroundStyle(priority.color)
                .help(priority.displayName)
        } else {
            HStack(spacing: DS.Spacing.xs) {
                Image(systemName: priority.icon)
                    .font(.caption2)
                Text(priority.displayName)
                    .font(.caption2)
                    .fontWeight(.medium)
            }
            .foregroundStyle(priority.color)
        }
    }
}

// MARK: - Due Date Badge

struct DueDateBadge: View {
    let date: Date
    let isOverdue: Bool
    let isDueSoon: Bool

    var body: some View {
        HStack(spacing: DS.Spacing.xs) {
            Image(systemName: "clock")
                .font(.caption2)
            Text(formattedDate)
                .font(.caption2)
                .fontWeight(.medium)
        }
        .padding(.horizontal, DS.Spacing.sm)
        .padding(.vertical, DS.Spacing.xxs + 1)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.sm)
                .fill(backgroundColor)
        )
        .foregroundStyle(foregroundColor)
    }

    private var backgroundColor: Color {
        if isOverdue { return Color.overdueBg }
        if isDueSoon { return Color.dueSoonBg }
        return Color.secondary.opacity(0.1)
    }

    private var foregroundColor: Color {
        if isOverdue { return Color(red: 0.85, green: 0.25, blue: 0.25) }
        if isDueSoon { return Color(red: 0.75, green: 0.55, blue: 0.10) }
        return .secondary
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "Today" }
        if calendar.isDateInTomorrow(date) { return "Tomorrow" }
        if calendar.isDateInYesterday(date) { return "Yesterday" }
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
}

// MARK: - Checklist Progress

struct ChecklistProgress: View {
    let completed: Int
    let total: Int

    var body: some View {
        HStack(spacing: DS.Spacing.xs) {
            Image(systemName: completed == total ? "checkmark.square" : "square.grid.2x2")
                .font(.caption2)
            Text("\(completed)/\(total)")
                .font(.caption2)
                .fontWeight(.medium)
        }
        .foregroundStyle(completed == total ? Color.green : .secondary)
    }
}

// MARK: - Empty State View

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: DS.Spacing.lg) {
            Image(systemName: icon)
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(.quaternary)

            VStack(spacing: DS.Spacing.sm) {
                Text(title)
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)

                Text(subtitle)
                    .font(.body)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
            }

            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .fontWeight(.medium)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Color Picker Grid

struct BoardColorPicker: View {
    @Binding var selectedColor: BoardColor

    var body: some View {
        HStack(spacing: DS.Spacing.sm) {
            ForEach(BoardColor.allCases) { color in
                Circle()
                    .fill(color.color)
                    .frame(width: 24, height: 24)
                    .overlay(
                        Circle()
                            .strokeBorder(.white, lineWidth: 2)
                            .opacity(selectedColor == color ? 1 : 0)
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(color.color.opacity(0.3), lineWidth: 1)
                            .opacity(selectedColor == color ? 0 : 1)
                    )
                    .scaleEffect(selectedColor == color ? 1.1 : 1.0)
                    .animation(DS.Animation.quick, value: selectedColor)
                    .onTapGesture {
                        selectedColor = color
                    }
                    .help(color.displayName)
            }
        }
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    var count: Int?

    var body: some View {
        HStack {
            Text(title.uppercased())
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            if let count = count {
                Text("\(count)")
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .background(Capsule().fill(Color.secondary.opacity(0.12)))
            }

            Spacer()
        }
        .padding(.horizontal, DS.Spacing.sm)
        .padding(.top, DS.Spacing.sm)
        .padding(.bottom, DS.Spacing.xs)
    }
}

// MARK: - View Mode Picker

struct ViewModePicker: View {
    let currentMode: BoardViewMode
    let onChange: (BoardViewMode) -> Void

    var body: some View {
        HStack(spacing: DS.Spacing.xxs) {
            ForEach(BoardViewMode.allCases) { mode in
                Button(action: { onChange(mode) }) {
                    Image(systemName: mode.icon)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(mode == currentMode ? .primary : .tertiary)
                        .frame(width: 28, height: 24)
                        .background(
                            RoundedRectangle(cornerRadius: DS.Radius.sm)
                                .fill(mode == currentMode ? Color.primary.opacity(0.08) : Color.clear)
                        )
                }
                .buttonStyle(.plain)
                .help(mode.displayName)
            }
        }
        .padding(DS.Spacing.xxs)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.md)
                .fill(Color.primary.opacity(0.04))
        )
    }
}

// MARK: - WIP Limit Badge

struct WipLimitBadge: View {
    let current: Int
    let limit: Int

    var isOver: Bool { current > limit }

    var body: some View {
        Text("\(current)/\(limit)")
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(isOver ? .white : .secondary)
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .background(
                Capsule()
                    .fill(isOver ? Color.red : Color.secondary.opacity(0.12))
            )
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x)
        }

        return (CGSize(width: maxX, height: y + rowHeight), positions)
    }
}
