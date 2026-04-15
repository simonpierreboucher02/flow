import SwiftUI

struct CalendarBoardView: View {
    let board: Board
    @ObservedObject var appState: AppState

    @State private var currentMonth: Date = Date()
    @State private var hoveredDay: DateComponents?

    private let calendar = Calendar.current
    private let weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        VStack(spacing: 0) {
            // Month navigation
            monthHeader

            Divider()

            // Weekday headers
            weekdayHeaders

            // Calendar grid
            calendarGrid
        }
        .background(Color(nsColor: NSColor.windowBackgroundColor))
    }

    // MARK: - Month Header

    private var monthHeader: some View {
        HStack {
            Button(action: previousMonth) {
                Image(systemName: "chevron.left")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .hoverable(cornerRadius: DS.Radius.sm)

            Spacer()

            Text(monthYearString)
                .font(.title3)
                .fontWeight(.semibold)

            Spacer()

            Button("Today") {
                withAnimation(DS.Animation.standard) {
                    currentMonth = Date()
                }
            }
            .buttonStyle(.plain)
            .font(.subheadline)
            .foregroundStyle(.secondary)

            Button(action: nextMonth) {
                Image(systemName: "chevron.right")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .hoverable(cornerRadius: DS.Radius.sm)
        }
        .padding(.horizontal, DS.Spacing.xl)
        .padding(.vertical, DS.Spacing.md)
    }

    // MARK: - Weekday Headers

    private var weekdayHeaders: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 0) {
            ForEach(weekdays, id: \.self) { day in
                Text(day)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DS.Spacing.sm)
            }
        }
        .padding(.horizontal, DS.Spacing.sm)
    }

    // MARK: - Calendar Grid

    private var calendarGrid: some View {
        let days = daysInMonth()

        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 1), count: 7), spacing: 1) {
            ForEach(days, id: \.self) { date in
                calendarDayCell(date: date)
            }
        }
        .padding(.horizontal, DS.Spacing.sm)
        .padding(.bottom, DS.Spacing.sm)
    }

    private func calendarDayCell(date: Date) -> some View {
        let comps = calendar.dateComponents([.day, .month, .year], from: date)
        let monthComps = calendar.dateComponents([.month], from: currentMonth)
        let isCurrentMonth = comps.month == monthComps.month
        let isToday = calendar.isDateInToday(date)
        let cardsOnDay = cardsForDate(date)

        return VStack(alignment: .leading, spacing: DS.Spacing.xxs) {
            // Day number
            HStack {
                Text("\(comps.day ?? 0)")
                    .font(.caption)
                    .fontWeight(isToday ? .bold : .regular)
                    .foregroundStyle(isCurrentMonth ? (isToday ? Color.white : Color.primary) : Color.gray.opacity(0.4))
                    .frame(width: 22, height: 22)
                    .background(
                        isToday ? Circle().fill(Color.accentColor) : nil
                    )

                Spacer()
            }

            // Cards
            VStack(spacing: 2) {
                ForEach(cardsOnDay.prefix(3)) { card in
                    calendarCardPill(card)
                }
                if cardsOnDay.count > 3 {
                    Text("+\(cardsOnDay.count - 3) more")
                        .font(.system(size: 9))
                        .foregroundStyle(.tertiary)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(DS.Spacing.xs)
        .frame(minHeight: 80)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.sm)
                .fill(isToday ? Color.accentColor.opacity(0.05) : Color.clear)
        )
    }

    private func calendarCardPill(_ card: Card) -> some View {
        let listColor = board.listForCard(card.id).flatMap(\.color)?.color ?? board.color.color

        return Button(action: { appState.openCard(card.id) }) {
            HStack(spacing: DS.Spacing.xxs) {
                Circle()
                    .fill(card.effectivePriority != .none ? card.effectivePriority.color : listColor)
                    .frame(width: 5, height: 5)

                Text(card.title)
                    .font(.system(size: 10))
                    .lineLimit(1)
                    .foregroundStyle(card.isOverdue ? Color.red : .primary)
            }
            .padding(.horizontal, DS.Spacing.xs)
            .padding(.vertical, 2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 3)
                    .fill(card.isOverdue ? Color.overdueBg : Color.primary.opacity(0.04))
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers

    private var monthYearString: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM yyyy"
        return fmt.string(from: currentMonth)
    }

    private func daysInMonth() -> [Date] {
        let comps = calendar.dateComponents([.year, .month], from: currentMonth)
        guard let firstOfMonth = calendar.date(from: comps),
              let range = calendar.range(of: .day, in: .month, for: firstOfMonth) else { return [] }

        // Find the weekday of the first day (Monday = 1 in ISO)
        var weekday = calendar.component(.weekday, from: firstOfMonth)
        // Adjust for Monday start (Sunday = 7)
        weekday = weekday == 1 ? 7 : weekday - 1
        let leadingDays = weekday - 1

        var dates: [Date] = []
        // Leading days from previous month
        for i in stride(from: leadingDays, to: 0, by: -1) {
            if let date = calendar.date(byAdding: .day, value: -i, to: firstOfMonth) {
                dates.append(date)
            }
        }
        // Days in current month
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstOfMonth) {
                dates.append(date)
            }
        }
        // Trailing days to fill grid (6 rows)
        while dates.count < 42 {
            if let last = dates.last, let next = calendar.date(byAdding: .day, value: 1, to: last) {
                dates.append(next)
            } else { break }
        }
        return dates
    }

    private func cardsForDate(_ date: Date) -> [Card] {
        board.allActiveCards.filter { card in
            guard let due = card.dueDate else { return false }
            return calendar.isDate(due, inSameDayAs: date)
        }.sorted { ($0.effectivePriority.sortOrder) < ($1.effectivePriority.sortOrder) }
    }

    private func previousMonth() {
        withAnimation(DS.Animation.standard) {
            currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
        }
    }

    private func nextMonth() {
        withAnimation(DS.Animation.standard) {
            currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
        }
    }
}
