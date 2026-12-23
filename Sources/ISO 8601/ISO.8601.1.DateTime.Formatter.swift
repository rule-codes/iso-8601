extension ISO.`8601`.`1`.DateTime {

    public enum Formatter {}
}

extension ISO.`8601`.`1`.DateTime.Formatter {

    public static func format(
        _ value: ISO.`8601`.`1`.DateTime,
        date: Date = .calendar(extended: true),
        time: Time = .time(extended: true),
        timezone: Timezone = .utc,
        fraction: Fraction = .trimmed
    ) -> String {
        let seconds =
            switch (time, timezone) {
            case (.time, .utc):
                value.date.daysSinceUnixEpoch * 86_400 + value.secondOfDay - value.offset.seconds

            case (.none, _), (.time, .none), (.time, .offset):
                value.date.daysSinceUnixEpoch * 86_400 + value.secondOfDay
            }
        let secondOfDay = (seconds % 86_400 + 86_400) % 86_400
        let days = (seconds - secondOfDay) / 86_400
        return switch time {
        case .none:
            formatDate(days: days, format: date)

        case .time(let extended):
            formatDate(days: days, format: date)
                + "T"
                + formatTime(secondOfDay: secondOfDay, nanoseconds: value.nanoseconds, extended: extended, fraction: fraction)
                + formatTimezone(value.offset, format: timezone)
        }
    }
}

extension ISO.`8601`.`1`.DateTime.Formatter {

    private static func formatDate(days: Int, format: Date) -> String {
        let date = ISO.`8601`.`1`.CalendarDate(unchecked: ISO.`8601`.`1`.CalendarDate.civil(daysSinceUnixEpoch: days))
        let weekDate = ISO.`8601`.`1`.WeekDate(date)
        return switch format {
        case .calendar(let extended):
            [
                ISO.`8601`.`1`.Numeral.padded(date.year, width: 4),
                ISO.`8601`.`1`.Numeral.padded(date.month, width: 2),
                ISO.`8601`.`1`.Numeral.padded(date.day, width: 2),
            ].joined(separator: extended ? "-" : "")

        case .week(let extended):
            [
                ISO.`8601`.`1`.Numeral.padded(weekDate.weekYear, width: 4),
                "W" + ISO.`8601`.`1`.Numeral.padded(weekDate.week, width: 2),
                String(weekDate.weekday),
            ].joined(separator: extended ? "-" : "")

        case .ordinal(let extended):
            [
                ISO.`8601`.`1`.Numeral.padded(date.year, width: 4),
                ISO.`8601`.`1`.Numeral.padded(date.ordinalDay, width: 3),
            ].joined(separator: extended ? "-" : "")
        }
    }

    private static func formatTime(secondOfDay: Int, nanoseconds: Int, extended: Bool, fraction: Fraction) -> String {
        [
            ISO.`8601`.`1`.Numeral.padded(secondOfDay / 3_600, width: 2),
            ISO.`8601`.`1`.Numeral.padded(secondOfDay % 3_600 / 60, width: 2),
            ISO.`8601`.`1`.Numeral.padded(secondOfDay % 60, width: 2),
        ].joined(separator: extended ? ":" : "")
            + ISO.`8601`.`1`.Numeral.fraction(nanoseconds: nanoseconds, format: fraction)
    }

    private static func formatTimezone(_ offset: ISO.`8601`.`1`.Timezone.Offset, format: Timezone) -> String {
        switch format {
        case .none: ""
        case .utc: "Z"
        case .offset(let extended): offset.formatted(extended: extended)
        }
    }
}
