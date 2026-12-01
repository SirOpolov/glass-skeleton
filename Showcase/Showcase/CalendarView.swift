import SwiftUI
import GlassCalendar
import GlassUI

/// The month grid with sample events, a year overview and a month field.
struct CalendarView: View {
    @State private var year = parseMonthKey(monthKey(.now))?.year ?? 2026
    @State private var month = parseMonthKey(monthKey(.now))?.month ?? 1
    @State private var selected: Date?
    @State private var start = monthKey(.now)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    MonthHeader(year: $year, month: $month)
                    MonthGrid(year: year, month: month, selected: selected, fill: fill, onTap: { selected = $0 }) { day in
                        if hasEvent(day) {
                            Circle()
                                .fill(.tint)
                                .frame(width: 6, height: 6)
                        }
                    }
                    if let selected {
                        Text(verbatim: longDayName(selected))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    MonthField("Start", value: $start)
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                        .background(Color.card, in: .rect(cornerRadius: 12))
                    YearGrid(year: year, fill: fill) { number in
                        month = number
                    }
                }
                .padding()
            }
            .navigationTitle("Calendar")
        }
    }

    private func hasEvent(_ day: Date) -> Bool {
        isoCalendar().component(.day, from: day) % 4 == 0
    }

    private func fill(_ day: Date) -> Color? {
        isoCalendar().component(.day, from: day) % 9 == 0 ? Color.orange.opacity(0.35) : nil
    }
}
