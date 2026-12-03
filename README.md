# iso-8601

Use this package when you need to read or write ISO 8601 text: dates and times, durations, intervals and repeating intervals. Start from `` ISO.`8601`.DateTime `` for a point in time, `` ISO.`8601`.Duration `` for an amount of time, and `` ISO.`8601`.Interval `` or `` ISO.`8601`.RecurringInterval `` for spans. For calendar arithmetic, use `` ISO.`8601`.DateTime.adding(_:) ``; for the calendar date of an instant in a time zone, `` ISO.`8601`.CalendarDate(_:in:) `` with a `Time.Zone` or a `Time.Zone.Rule`. For the internet timestamp profile only, use ietf-rfc-3339, which also converts to and from this package's date-time.

## Laws

- Years run from 0000 to 9999 and are written with exactly four digits. A date outside that range is refused, including the local date of an instant shown at an offset.
- `` ISO.`8601`.DateTime.init(_:) `` reads calendar, week and ordinal dates, in basic or extended form. A date containing W is a week date. A date with one hyphen, or seven characters and no hyphen, is an ordinal date. Anything else is a calendar date.
- `` ISO.`8601`.CalendarDate(extended:) `` reads `YYYY-MM-DD` and `` ISO.`8601`.CalendarDate(basic:) `` reads `YYYYMMDD`, each with ASCII digits only and on a day the calendar has; anything else gives `nil`.
- A date with no time means midnight. A date-time with no zone designator is taken as UTC.
- The hour 24 is accepted only as 24:00:00 and becomes midnight of the next day.
- `` ISO.`8601`.DateTime `` refuses second 60, so a leap second can't be parsed into one. `` ISO.`8601`.Time `` keeps second 60.
- A decimal fraction of a second may follow a period or a comma. Digits past the ninth are dropped, not rounded.
- Two `` ISO.`8601`.DateTime `` values are equal, hash the same and order by the instant they denote. 12:30+02:00 equals 10:30Z, and each keeps its own offset.
- `` ISO.`8601`.DateTime.Formatter.format(_:date:time:timezone:) `` defaults to the extended calendar form in UTC. With the UTC zone it writes the instant converted to UTC with Z. With an offset it writes the local wall clock and the offset. With no zone it writes the local wall clock bare. Its fraction is trimmed by default; `fraction: .digits(n)` writes exactly n digits, zeros kept and the rest truncated, so UTC text with a fixed width sorts in instant order.
- `` ISO.`8601`.DateTime.description `` uses Z when the offset is zero and the extended offset otherwise. A fraction is written without trailing zeros, and is left out when zero.
- An offset is at most 23:59 either way and a whole number of minutes. An offset of zero, however written, is the same as Z, and descriptions print it as Z.
- `` ISO.`8601`.Time `` keeps the precision it was given, so an hour alone or an hour and minute print back the same way. A missing offset means local time, which is different from Z. Two times are equal only when every field, including the offset, is equal.
- `` ISO.`8601`.Duration `` is never normalized. 90 minutes stays 90 minutes and is not equal to 1 hour 30 minutes. A zero duration prints as `PT0S`.
- `` ISO.`8601`.Interval.description `` writes its date-times in UTC with Z, so a start or end given with an offset prints converted.
- In an `` ISO.`8601`.RecurringInterval ``, R with no count means unlimited repetitions. A count of zero is allowed.
- `` ISO.`8601`.Weekday `` numbers Monday as 1 and Sunday as 7 in `` ISO.`8601`.Weekday.isoNumber ``, but encodes as its raw value, which counts from Sunday as 0.
- A week year has 53 weeks when January 1 is a Thursday, or a Wednesday in a leap year. Otherwise it has 52. Week 1 is the week that contains January 4.
- `` ISO.`8601`.DateTime ``, `` ISO.`8601`.Time ``, `` ISO.`8601`.Duration ``, `` ISO.`8601`.Interval `` and `` ISO.`8601`.RecurringInterval `` encode as their description string and decode by parsing it.
- `` ISO.`8601`.DateTime.adding(_:) `` and `` ISO.`8601`.DateTime.subtracting(_:) `` apply years and months first, on the calendar, and keep the day of the month unless the new month is shorter, in which case the day becomes its last day. January 31 plus one month is February 29 in 2024. Days, hours, minutes and seconds are then applied to the instant, with a day as exactly 86,400 seconds. The result keeps the original offset, and a result past year 9999 throws.
- `` ISO.`8601`.Duration.swiftDuration `` is nil when the duration has any years or months, since those have no fixed length, and when the total number of seconds overflows `Int`. Days count as 86,400 seconds. A duration made from a `Swift.Duration` holds hours, minutes, seconds and nanoseconds only, never days, and drops anything finer than a nanosecond.
- `` ISO.`8601`.CalendarDate(_:in:) `` adds the offset to the instant and takes the day that holds the result. A day starts at local midnight, inclusive. With a `Time.Zone.Rule`, the offset is the one in effect at that instant. The offset may have any number of seconds.
