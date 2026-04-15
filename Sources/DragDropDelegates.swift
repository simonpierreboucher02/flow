import SwiftUI
import UniformTypeIdentifiers

// MARK: - Card Drop Delegate

struct CardDropDelegate: DropDelegate {
    let targetCardId: UUID
    let targetListId: UUID
    let boardId: UUID
    let appState: AppState

    func dropEntered(info: DropInfo) {
        guard let dragId = appState.draggingCardId, dragId != targetCardId else { return }
        guard let bIdx = appState.boards.firstIndex(where: { $0.id == boardId }) else { return }
        guard let targetLIdx = appState.boards[bIdx].lists.firstIndex(where: { $0.id == targetListId }) else { return }
        guard let targetCIdx = appState.boards[bIdx].lists[targetLIdx].cards.firstIndex(where: { $0.id == targetCardId }) else { return }

        // Find source card
        var sourceListIdx: Int?
        var sourceCardIdx: Int?
        for lIdx in appState.boards[bIdx].lists.indices {
            if let cIdx = appState.boards[bIdx].lists[lIdx].cards.firstIndex(where: { $0.id == dragId }) {
                sourceListIdx = lIdx
                sourceCardIdx = cIdx
                break
            }
        }

        guard let srcLIdx = sourceListIdx, let srcCIdx = sourceCardIdx else { return }

        withAnimation(DS.Animation.drag) {
            let card = appState.boards[bIdx].lists[srcLIdx].cards.remove(at: srcCIdx)

            // Recalculate target index after removal
            let adjustedTarget: Int
            if srcLIdx == targetLIdx && srcCIdx < targetCIdx {
                adjustedTarget = targetCIdx - 1
            } else {
                adjustedTarget = targetCIdx
            }

            let insertAt = min(adjustedTarget, appState.boards[bIdx].lists[targetLIdx].cards.count)
            appState.boards[bIdx].lists[targetLIdx].cards.insert(card, at: insertAt)
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        appState.draggingCardId = nil
        return true
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }
}

// MARK: - List End Drop Delegate (Drop at bottom of list)

struct ListEndDropDelegate: DropDelegate {
    let listId: UUID
    let boardId: UUID
    let appState: AppState

    func dropEntered(info: DropInfo) {
        guard let dragId = appState.draggingCardId else { return }
        guard let bIdx = appState.boards.firstIndex(where: { $0.id == boardId }) else { return }
        guard let targetLIdx = appState.boards[bIdx].lists.firstIndex(where: { $0.id == listId }) else { return }

        // Don't move if already last card in this list
        if appState.boards[bIdx].lists[targetLIdx].cards.last?.id == dragId { return }

        // Find and remove from source
        for lIdx in appState.boards[bIdx].lists.indices {
            if let cIdx = appState.boards[bIdx].lists[lIdx].cards.firstIndex(where: { $0.id == dragId }) {
                withAnimation(DS.Animation.drag) {
                    let card = appState.boards[bIdx].lists[lIdx].cards.remove(at: cIdx)
                    appState.boards[bIdx].lists[targetLIdx].cards.append(card)
                }
                break
            }
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        appState.draggingCardId = nil
        return true
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }
}

// MARK: - List Reorder Drop Delegate

struct ListReorderDropDelegate: DropDelegate {
    let targetListId: UUID
    let boardId: UUID
    let appState: AppState

    func dropEntered(info: DropInfo) {
        guard let dragId = appState.draggingListId, dragId != targetListId else { return }
        guard let bIdx = appState.boards.firstIndex(where: { $0.id == boardId }) else { return }

        guard let fromIdx = appState.boards[bIdx].lists.firstIndex(where: { $0.id == dragId }),
              let toIdx = appState.boards[bIdx].lists.firstIndex(where: { $0.id == targetListId }) else { return }

        withAnimation(DS.Animation.drag) {
            appState.boards[bIdx].lists.move(fromOffsets: IndexSet(integer: fromIdx), toOffset: toIdx > fromIdx ? toIdx + 1 : toIdx)
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        appState.draggingListId = nil
        return true
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }
}
