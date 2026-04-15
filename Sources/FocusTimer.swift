import SwiftUI

struct FocusTimerView: View {
    @ObservedObject var appState: AppState
    @State private var isExpanded = true

    private var cardTitle: String {
        guard let id = appState.focusCardId,
              let ctx = appState.findCardContext(id) else { return "Focus" }
        return ctx.card.title
    }

    private var timeString: String {
        let minutes = appState.focusTimeRemaining / 60
        let seconds = appState.focusTimeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private var progress: Double {
        let total = 25.0 * 60.0
        return 1.0 - (Double(appState.focusTimeRemaining) / total)
    }

    var body: some View {
        VStack(spacing: 0) {
            if isExpanded {
                expandedView
            } else {
                compactView
            }
        }
        .glassStyle()
        .transition(.scale(scale: 0.8).combined(with: .opacity))
    }

    // MARK: - Expanded

    private var expandedView: some View {
        VStack(spacing: DS.Spacing.lg) {
            // Header
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.orange)
                Text("Focus Mode")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)

                Spacer()

                Button(action: { withAnimation(DS.Animation.smooth) { isExpanded = false } }) {
                    Image(systemName: "chevron.down")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
            }

            // Timer ring
            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.08), lineWidth: 4)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        appState.focusTimeRemaining == 0 ? Color.green : Color.orange,
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(DS.Animation.standard, value: progress)

                VStack(spacing: DS.Spacing.xxs) {
                    Text(timeString)
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundStyle(appState.focusTimeRemaining == 0 ? .green : .primary)

                    if appState.focusTimeRemaining == 0 {
                        Text("Done!")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.green)
                    }
                }
            }
            .frame(width: 100, height: 100)

            // Card title
            Text(cardTitle)
                .font(.caption)
                .lineLimit(1)
                .foregroundStyle(.secondary)

            // Controls
            HStack(spacing: DS.Spacing.lg) {
                Button(action: { appState.stopFocusTimer() }) {
                    Image(systemName: "stop.fill")
                        .font(.caption)
                        .foregroundStyle(.red)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Color.red.opacity(0.1)))
                }
                .buttonStyle(.plain)
                .help("Stop")

                Button(action: {
                    if appState.focusTimerRunning {
                        appState.pauseFocusTimer()
                    } else {
                        appState.resumeFocusTimer()
                    }
                }) {
                    Image(systemName: appState.focusTimerRunning ? "pause.fill" : "play.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(Color.orange.opacity(0.12)))
                }
                .buttonStyle(.plain)
                .help(appState.focusTimerRunning ? "Pause" : "Resume")

                Button(action: {
                    appState.stopFocusTimer()
                    if let id = appState.focusCardId {
                        appState.startFocusTimer(cardId: id)
                    }
                }) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Color.primary.opacity(0.06)))
                }
                .buttonStyle(.plain)
                .help("Restart")
            }
        }
        .padding(DS.Spacing.xl)
        .frame(width: 200)
    }

    // MARK: - Compact

    private var compactView: some View {
        HStack(spacing: DS.Spacing.md) {
            Image(systemName: "flame.fill")
                .foregroundStyle(.orange)
                .font(.caption)

            Text(timeString)
                .font(.system(size: 14, weight: .semibold, design: .monospaced))

            Button(action: {
                if appState.focusTimerRunning {
                    appState.pauseFocusTimer()
                } else {
                    appState.resumeFocusTimer()
                }
            }) {
                Image(systemName: appState.focusTimerRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(.orange)
            }
            .buttonStyle(.plain)

            Button(action: { appState.stopFocusTimer() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)

            Button(action: { withAnimation(DS.Animation.smooth) { isExpanded = true } }) {
                Image(systemName: "chevron.up")
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, DS.Spacing.lg)
        .padding(.vertical, DS.Spacing.md)
    }
}
