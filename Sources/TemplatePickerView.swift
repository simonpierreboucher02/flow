import SwiftUI

struct TemplatePickerView: View {
    @ObservedObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: DS.Spacing.xxs) {
                    Text("Board Templates")
                        .font(.title3)
                        .fontWeight(.semibold)
                    Text("Start with a proven structure")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
            }
            .padding(DS.Spacing.xxl)

            Divider()

            // Templates grid
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DS.Spacing.lg) {
                    ForEach(BoardTemplate.templates) { template in
                        TemplateCard(template: template) {
                            appState.createBoardFromTemplate(template)
                            dismiss()
                        }
                    }
                }
                .padding(DS.Spacing.xxl)
            }
        }
        .frame(width: 560, height: 480)
    }
}

// MARK: - Template Card

struct TemplateCard: View {
    let template: BoardTemplate
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: DS.Spacing.md) {
                // Icon + Title
                HStack(spacing: DS.Spacing.md) {
                    Image(systemName: template.icon)
                        .font(.title3)
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(
                            RoundedRectangle(cornerRadius: DS.Radius.md)
                                .fill(template.color.gradient)
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(template.name)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)

                        Text(template.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }

                // Lists preview
                if !template.lists.isEmpty {
                    HStack(spacing: DS.Spacing.xs) {
                        ForEach(template.lists.prefix(4), id: \.self) { list in
                            Text(list)
                                .font(.system(size: 9))
                                .foregroundStyle(.tertiary)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 2)
                                .background(
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(Color.primary.opacity(0.05))
                                )
                        }
                        if template.lists.count > 4 {
                            Text("+\(template.lists.count - 4)")
                                .font(.system(size: 9))
                                .foregroundStyle(.quaternary)
                        }
                    }
                }
            }
            .padding(DS.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.lg)
                    .fill(Color.primary.opacity(isHovered ? 0.05 : 0.02))
            )
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.lg)
                    .strokeBorder(Color.primary.opacity(isHovered ? 0.12 : 0.06), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}
