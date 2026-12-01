import SwiftUI
import GlassUI

/// Month and year with buttons for the month before and after, and Today while another month is shown.
public struct MonthHeader: View {
    @Binding private var year: Int
    @Binding private var month: Int

    public init(year: Binding<Int>, month: Binding<Int>) {
        _year = year
        _month = month
    }

    public var body: some View {
        let key = monthKey(year: year, month: month)
        HStack {
            Button(glassText("Previous Month"), systemImage: "chevron.left") {
                show(addMonths(key, -1))
            }
            .labelStyle(.iconOnly)
            .frame(minWidth: 44, minHeight: 44)
            Spacer()
            VStack(spacing: 2) {
                Text(verbatim: monthTitle(year: year, month: month))
                    .font(.headline)
                if key != monthKey(.now) {
                    Button(glassText("Today")) {
                        show(monthKey(.now))
                    }
                    .font(.caption)
                }
            }
            Spacer()
            Button(glassText("Next Month"), systemImage: "chevron.right") {
                show(addMonths(key, 1))
            }
            .labelStyle(.iconOnly)
            .frame(minWidth: 44, minHeight: 44)
        }
        .sensoryFeedback(.selection, trigger: key)
    }

    private func show(_ key: String) {
        guard let parts = parseMonthKey(key) else { return }
        withAnimation {
            year = parts.year
            month = parts.month
        }
    }
}

/// A form row for a "YYYY-MM" month, chosen with a month menu and a year menu.
public struct MonthField: View {
    private let title: LocalizedStringKey
    @Binding private var value: String

    public init(_ title: LocalizedStringKey, value: Binding<String>) {
        self.title = title
        _value = value
    }

    private var parts: (year: Int, month: Int) {
        parseMonthKey(value) ?? parseMonthKey(monthKey(.now)) ?? (2026, 1)
    }

    private var years: [Int] {
        let now = parseMonthKey(monthKey(.now))?.year ?? 2026
        return Array(min(parts.year, now - 10)...max(parts.year, now + 10))
    }

    public var body: some View {
        LabeledContent(title) {
            HStack(spacing: 4) {
                Picker(title, selection: Binding(get: { parts.month }, set: { value = monthKey(year: parts.year, month: $0) })) {
                    ForEach(1...12, id: \.self) { number in
                        Text(verbatim: shortMonthName(number)).tag(number)
                    }
                }
                Picker(title, selection: Binding(get: { parts.year }, set: { value = monthKey(year: $0, month: parts.month) })) {
                    ForEach(years, id: \.self) { number in
                        Text(verbatim: String(number)).tag(number)
                    }
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
        }
    }
}
