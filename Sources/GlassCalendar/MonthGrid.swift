import SwiftUI
import GlassUI

/// A month from Monday to Sunday with week numbers, weekday names, today ringed in the accent and the selected day
/// ringed in the primary colour. `cell` adds content below the day number, `fill` colours a day instead of the card
/// colour and `fillText` colours the text of filled days, like black on light fills that stay light in dark mode.
/// Cells stretch to the height of their row, and to the height of the grid when it has room.
public struct MonthGrid<Cell: View>: View {
    private let year: Int
    private let month: Int
    private let showsWeekNumbers: Bool
    private let selected: Date?
    private let fill: (Date) -> Color?
    private let fillText: Color?
    private let onTap: ((Date) -> Void)?
    private let cell: (Date) -> Cell

    public init(year: Int, month: Int, showsWeekNumbers: Bool = true, selected: Date? = nil, fill: @escaping (Date) -> Color? = { _ in nil }, fillText: Color? = nil, onTap: ((Date) -> Void)? = nil, @ViewBuilder cell: @escaping (Date) -> Cell) {
        self.year = year
        self.month = month
        self.showsWeekNumbers = showsWeekNumbers
        self.selected = selected
        self.fill = fill
        self.fillText = fillText
        self.onTap = onTap
        self.cell = cell
    }

    public var body: some View {
        let symbols = weekdaySymbols()
        Grid(horizontalSpacing: 4, verticalSpacing: 4) {
            GridRow {
                if showsWeekNumbers {
                    Text(verbatim: glassText("CW"))
                        .foregroundStyle(.secondary)
                        .frame(width: 26)
                        .accessibilityHidden(true)
                }
                ForEach(0..<7, id: \.self) { index in
                    Text(verbatim: symbols[index])
                        .foregroundStyle(index >= 5 ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)
                }
            }
            .font(.caption.weight(.medium))
            ForEach(Array(weeks(year: year, month: month).enumerated()), id: \.offset) { _, week in
                GridRow {
                    if showsWeekNumbers {
                        Text(verbatim: weekNumber(week).map(String.init) ?? "")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.tint)
                            .frame(width: 26)
                            .accessibilityHidden(true)
                    }
                    ForEach(0..<7, id: \.self) { index in
                        if let day = week[index] {
                            DayCell(day: day, selected: selected.map { isSameDay($0, day) } ?? false, fill: fill(day), fillText: fillText) {
                                cell(day)
                            }
                            .onTapGesture {
                                onTap?(day)
                            }
                            .accessibilityAddTraits(onTap == nil ? [] : .isButton)
                        } else {
                            Color.clear
                                .frame(minHeight: 44)
                        }
                    }
                }
            }
        }
    }
}

extension MonthGrid where Cell == EmptyView {
    /// A month grid with only the day numbers.
    public init(year: Int, month: Int, showsWeekNumbers: Bool = true, selected: Date? = nil, fill: @escaping (Date) -> Color? = { _ in nil }, fillText: Color? = nil, onTap: ((Date) -> Void)? = nil) {
        self.init(year: year, month: month, showsWeekNumbers: showsWeekNumbers, selected: selected, fill: fill, fillText: fillText, onTap: onTap) { _ in
            EmptyView()
        }
    }
}

struct DayCell<Content: View>: View {
    let day: Date
    let selected: Bool
    let fill: Color?
    let fillText: Color?
    @ViewBuilder let content: Content

    var body: some View {
        let today = isSameDay(day, .now)
        let text = fill.flatMap { _ in fillText }.map { AnyShapeStyle($0) } ?? AnyShapeStyle(.primary)
        VStack(spacing: 2) {
            Text(verbatim: String(isoCalendar().component(.day, from: day)))
                .font(.subheadline.weight(today ? .heavy : .regular))
                .foregroundStyle(today && fill == nil ? AnyShapeStyle(.tint) : text)
                .accessibilityLabel(Text(verbatim: longDayName(day)))
            content
        }
        .foregroundStyle(text)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .padding(.vertical, 6)
        .padding(.horizontal, 1)
        .frame(maxWidth: .infinity, minHeight: 44, maxHeight: .infinity, alignment: .top)
        .background(fill ?? Color.card, in: .rect(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(selected ? AnyShapeStyle(.primary) : AnyShapeStyle(.tint), lineWidth: selected ? 3 : today ? 2 : 0)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// A small month for a year overview: one coloured square per day, the current month ringed in the accent.
public struct MiniMonth: View {
    private let year: Int
    private let month: Int
    private let fill: (Date) -> Color?

    public init(year: Int, month: Int, fill: @escaping (Date) -> Color? = { _ in nil }) {
        self.year = year
        self.month = month
        self.fill = fill
    }

    public var body: some View {
        let rows = weeks(year: year, month: month)
        let current = monthKey(.now) == monthKey(year: year, month: month)
        VStack(alignment: .leading, spacing: 3) {
            Text(verbatim: monthName(month))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(current ? AnyShapeStyle(.tint) : AnyShapeStyle(.primary))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.bottom, 2)
            ForEach(0..<6, id: \.self) { row in
                HStack(spacing: 3) {
                    ForEach(0..<7, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 3)
                            .fill(color(row < rows.count ? rows[row][index] : nil))
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
        .padding(10)
        .background(Color.card, in: .rect(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(.tint, lineWidth: current ? 1.5 : 0)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: monthTitle(year: year, month: month)))
    }

    private func color(_ day: Date?) -> Color {
        guard let day else { return .clear }
        return fill(day) ?? Color.primary.opacity(0.12)
    }
}

/// The twelve months of a year as `MiniMonth`s in three columns. Tapping a month calls `onSelect` with its number.
public struct YearGrid: View {
    private let year: Int
    private let fill: (Date) -> Color?
    private let onSelect: (Int) -> Void

    public init(year: Int, fill: @escaping (Date) -> Color? = { _ in nil }, onSelect: @escaping (Int) -> Void = { _ in }) {
        self.year = year
        self.fill = fill
        self.onSelect = onSelect
    }

    public var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
            ForEach(1...12, id: \.self) { month in
                Button {
                    onSelect(month)
                } label: {
                    MiniMonth(year: year, month: month, fill: fill)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
