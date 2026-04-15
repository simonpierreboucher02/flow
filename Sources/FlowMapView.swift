import SwiftUI

// MARK: - Flow Map Canvas

struct FlowMapView: View {
    let board: Board
    @ObservedObject var appState: AppState

    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    @State private var selectedNodeId: UUID?
    @State private var isConnecting: Bool = false
    @State private var connectFromId: UUID?
    @State private var connectEndPoint: CGPoint = .zero

    private let canvasSize: CGFloat = 4000

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background
                flowMapBackground
                    .frame(width: canvasSize, height: canvasSize)

                // Edges (dependency lines)
                edgesLayer
                    .frame(width: canvasSize, height: canvasSize)

                // Connection line being drawn
                if isConnecting, let fromId = connectFromId {
                    connectionPreview(fromId: fromId)
                        .frame(width: canvasSize, height: canvasSize)
                }

                // Nodes
                nodesLayer
                    .frame(width: canvasSize, height: canvasSize)

                // List legend
                listLegend
                    .position(x: canvasSize / 2, y: 60)
            }
            .scaleEffect(scale, anchor: .center)
            .offset(offset)
            .gesture(panGesture)
            .gesture(zoomGesture)
            .clipped()
            .overlay(alignment: .bottomTrailing) {
                flowMapControls
                    .padding(DS.Spacing.lg)
            }
            .overlay(alignment: .bottomLeading) {
                miniMap(size: geo.size)
                    .padding(DS.Spacing.lg)
            }
            .onAppear {
                appState.ensureFlowMapPositions(board.id)
                // Center the view
                let centerX = canvasSize / 2 - geo.size.width / 2
                let centerY = canvasSize / 2 - geo.size.height / 2
                offset = CGSize(width: -centerX, height: -centerY)
                lastOffset = offset
            }
        }
    }

    // MARK: - Background Grid

    private var flowMapBackground: some View {
        Canvas { context, size in
            let gridSize: CGFloat = 40

            // Dots
            for x in stride(from: 0, to: size.width, by: gridSize) {
                for y in stride(from: 0, to: size.height, by: gridSize) {
                    let rect = CGRect(x: x - 1.5, y: y - 1.5, width: 3, height: 3)
                    context.fill(Circle().path(in: rect), with: .color(.flowGridDot))
                }
            }
        }
        .background(Color(nsColor: NSColor.windowBackgroundColor))
    }

    // MARK: - Edges Layer

    private var edgesLayer: some View {
        Canvas { context, size in
            for list in board.activeLists {
                for card in list.activeCards {
                    guard let deps = card.dependsOn else { continue }
                    for depId in deps {
                        let fromPos = appState.nodePosition(boardId: board.id, cardId: depId)
                        let toPos = appState.nodePosition(boardId: board.id, cardId: card.id)
                        drawEdge(context: context, from: fromPos, to: toPos, listColor: list.color)
                    }
                }
            }
        }
    }

    private func drawEdge(context: GraphicsContext, from: CGPoint, to: CGPoint, listColor: LabelColor?) {
        var path = Path()
        path.move(to: from)

        let dx = to.x - from.x
        let dy = to.y - from.y
        let cp1 = CGPoint(x: from.x + dx * 0.4, y: from.y + dy * 0.1)
        let cp2 = CGPoint(x: to.x - dx * 0.4, y: to.y - dy * 0.1)
        path.addCurve(to: to, control1: cp1, control2: cp2)

        let color = listColor?.color ?? Color.flowEdge
        context.stroke(path, with: .color(color.opacity(0.45)),
                       style: StrokeStyle(lineWidth: 2.5, lineCap: .round))

        // Arrow head
        let angle = atan2(to.y - cp2.y, to.x - cp2.x)
        let arrowSize: CGFloat = 10
        var arrow = Path()
        arrow.move(to: to)
        arrow.addLine(to: CGPoint(
            x: to.x - arrowSize * cos(angle - .pi / 7),
            y: to.y - arrowSize * sin(angle - .pi / 7)
        ))
        arrow.move(to: to)
        arrow.addLine(to: CGPoint(
            x: to.x - arrowSize * cos(angle + .pi / 7),
            y: to.y - arrowSize * sin(angle + .pi / 7)
        ))
        context.stroke(arrow, with: .color(color.opacity(0.6)),
                       style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
    }

    // MARK: - Connection Preview

    private func connectionPreview(fromId: UUID) -> some View {
        Canvas { context, _ in
            let from = appState.nodePosition(boardId: board.id, cardId: fromId)
            var path = Path()
            path.move(to: from)
            path.addLine(to: connectEndPoint)
            context.stroke(path, with: .color(.accentColor.opacity(0.5)),
                           style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [6, 4]))
        }
    }

    // MARK: - Nodes Layer

    private var nodesLayer: some View {
        ForEach(board.activeLists) { list in
            ForEach(list.activeCards) { card in
                FlowMapNode(
                    card: card,
                    list: list,
                    board: board,
                    isSelected: selectedNodeId == card.id,
                    appState: appState,
                    onTap: { selectedNodeId = card.id },
                    onDoubleTap: { appState.openCard(card.id) },
                    onStartConnect: {
                        isConnecting = true
                        connectFromId = card.id
                    },
                    onEndConnect: { targetId in
                        if let fromId = connectFromId, fromId != targetId {
                            appState.addDependency(
                                boardId: board.id,
                                listId: list.id,
                                cardId: targetId,
                                dependsOnId: fromId
                            )
                        }
                        isConnecting = false
                        connectFromId = nil
                    }
                )
                .position(appState.nodePosition(boardId: board.id, cardId: card.id))
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            let currentPos = appState.nodePosition(boardId: board.id, cardId: card.id)
                            let newPos = CGPoint(
                                x: currentPos.x + value.translation.width / scale,
                                y: currentPos.y + value.translation.height / scale
                            )
                            appState.updateNodePosition(boardId: board.id, cardId: card.id, position: newPos)
                        }
                )
            }
        }
    }

    // MARK: - List Legend

    private var listLegend: some View {
        HStack(spacing: DS.Spacing.lg) {
            ForEach(board.activeLists) { list in
                HStack(spacing: DS.Spacing.xs) {
                    Circle()
                        .fill(listAccentColor(list))
                        .frame(width: 8, height: 8)
                    Text(list.title)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, DS.Spacing.lg)
        .padding(.vertical, DS.Spacing.sm)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
    }

    // MARK: - Controls

    private var flowMapControls: some View {
        VStack(spacing: DS.Spacing.sm) {
            Button(action: { withAnimation(DS.Animation.smooth) { scale = min(scale + 0.2, 3.0) } }) {
                Image(systemName: "plus.magnifyingglass")
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .glassStyle()

            Button(action: { withAnimation(DS.Animation.smooth) { scale = max(scale - 0.2, 0.3) } }) {
                Image(systemName: "minus.magnifyingglass")
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .glassStyle()

            Divider().frame(width: 20)

            Button(action: { withAnimation(DS.Animation.smooth) { scale = 1.0 } }) {
                Image(systemName: "1.magnifyingglass")
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .glassStyle()

            Button(action: { appState.autoLayoutFlowMap(board.id) }) {
                Image(systemName: "arrow.triangle.branch")
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .glassStyle()
            .help("Auto-layout")
        }
    }

    // MARK: - Mini Map

    private func miniMap(size: CGSize) -> some View {
        let mapSize: CGFloat = 140
        let mapScale = mapSize / canvasSize

        return ZStack {
            // Viewport rectangle
            Rectangle()
                .strokeBorder(.secondary.opacity(0.3), lineWidth: 1)
                .frame(
                    width: size.width * mapScale / scale,
                    height: size.height * mapScale / scale
                )
                .offset(
                    x: -offset.width * mapScale / scale,
                    y: -offset.height * mapScale / scale
                )

            // Nodes as dots
            ForEach(board.activeLists) { list in
                ForEach(list.activeCards) { card in
                    let pos = appState.nodePosition(boardId: board.id, cardId: card.id)
                    Circle()
                        .fill(listAccentColor(list))
                        .frame(width: 4, height: 4)
                        .position(
                            x: (pos.x - canvasSize / 2) * mapScale + mapSize / 2,
                            y: (pos.y - canvasSize / 2) * mapScale + mapSize / 2
                        )
                }
            }
        }
        .frame(width: mapSize, height: mapSize)
        .background(.ultraThinMaterial.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.md)
                .strokeBorder(.secondary.opacity(0.15), lineWidth: 0.5)
        )
    }

    // MARK: - Gestures

    private var panGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                offset = CGSize(
                    width: lastOffset.width + value.translation.width,
                    height: lastOffset.height + value.translation.height
                )
            }
            .onEnded { _ in
                lastOffset = offset
            }
    }

    private var zoomGesture: some Gesture {
        MagnificationGesture()
            .onChanged { value in
                let newScale = lastScale * value
                scale = min(max(newScale, 0.3), 3.0)
            }
            .onEnded { _ in
                lastScale = scale
            }
    }

    private func listAccentColor(_ list: BoardList) -> Color {
        if let c = list.color { return c.color }
        let idx = board.activeLists.firstIndex(where: { $0.id == list.id }) ?? 0
        let colors: [Color] = [.blue, .purple, .green, .orange, .pink, .teal, .red, .indigo]
        return colors[idx % colors.count]
    }
}

// MARK: - Flow Map Node

struct FlowMapNode: View {
    let card: Card
    let list: BoardList
    let board: Board
    let isSelected: Bool
    @ObservedObject var appState: AppState

    let onTap: () -> Void
    let onDoubleTap: () -> Void
    let onStartConnect: () -> Void
    let onEndConnect: (UUID) -> Void

    @State private var isHovered = false
    @Environment(\.colorScheme) var colorScheme

    private var listColor: Color {
        if let c = list.color { return c.color }
        let idx = board.activeLists.firstIndex(where: { $0.id == list.id }) ?? 0
        let colors: [Color] = [.blue, .purple, .green, .orange, .pink, .teal, .red, .indigo]
        return colors[idx % colors.count]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            // Top accent bar
            RoundedRectangle(cornerRadius: 2)
                .fill(listColor)
                .frame(height: 4)

            // Priority + Title
            HStack(spacing: DS.Spacing.xs) {
                if card.effectivePriority != .none {
                    Image(systemName: card.effectivePriority.icon)
                        .font(.caption2)
                        .foregroundStyle(card.effectivePriority.color)
                }

                Text(card.title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .lineLimit(2)
                    .foregroundStyle(.primary)
            }
            .padding(.horizontal, DS.Spacing.sm)

            // Metadata
            HStack(spacing: DS.Spacing.xs) {
                Text(list.title)
                    .font(.caption2)
                    .foregroundStyle(listColor)
                    .lineLimit(1)

                Spacer()

                if card.hasDependencies {
                    Image(systemName: "link")
                        .font(.system(size: 8))
                        .foregroundStyle(.secondary)
                }

                if card.totalChecklistCount > 0 {
                    Text("\(card.completedChecklistCount)/\(card.totalChecklistCount)")
                        .font(.system(size: 9))
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.horizontal, DS.Spacing.sm)
            .padding(.bottom, DS.Spacing.sm)

            // Labels row
            if !card.labelIds.isEmpty {
                HStack(spacing: 2) {
                    ForEach(board.labels.filter({ card.labelIds.contains($0.id) }).prefix(4)) { label in
                        Circle()
                            .fill(label.color.color)
                            .frame(width: 6, height: 6)
                    }
                }
                .padding(.horizontal, DS.Spacing.sm)
                .padding(.bottom, DS.Spacing.xs)
            }
        }
        .frame(width: DS.Size.flowNodeWidth)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.md)
                .fill(colorScheme == .dark ? Color(white: 0.18) : .white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.md)
                .strokeBorder(
                    isSelected ? Color.accentColor : (isHovered ? listColor.opacity(0.5) : Color.clear),
                    lineWidth: isSelected ? 2 : 1.5
                )
        )
        .shadow(color: isSelected ? listColor.opacity(0.25) : DS.Shadow.color,
                radius: isSelected ? 8 : DS.Shadow.radius,
                y: isSelected ? 3 : DS.Shadow.y)
        .scaleEffect(isHovered ? 1.03 : 1.0)
        .animation(DS.Animation.quick, value: isHovered)
        .animation(DS.Animation.quick, value: isSelected)
        .onHover { isHovered = $0 }
        .onTapGesture(count: 2) { onDoubleTap() }
        .onTapGesture { onTap() }
        .contextMenu {
            Button("Open Card") { onDoubleTap() }
            Button("Connect To...") { onStartConnect() }
            Divider()
            if let deps = card.dependsOn, !deps.isEmpty {
                Menu("Remove Dependency") {
                    ForEach(deps, id: \.self) { depId in
                        if let depCard = board.cardById(depId) {
                            Button(depCard.title) {
                                if let myList = board.listForCard(card.id) {
                                    appState.removeDependency(boardId: board.id, listId: myList.id,
                                                              cardId: card.id, dependsOnId: depId)
                                }
                            }
                        }
                    }
                }
            }
            Divider()
            Button("Archive") {
                appState.archiveCard(boardId: board.id, listId: list.id, cardId: card.id)
            }
        }
    }
}
