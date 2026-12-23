import Time

extension ISO.`8601`.`1`.DateTime {

    public func adding(_ duration: ISO.`8601`.`1`.Duration) throws(ISO.`8601`.`1`.DateTime.Error) -> ISO.`8601`.`1`.DateTime {
        try shifted(
            months: Int128(duration.years) * 12 + Int128(duration.months),
            seconds: Int128(duration.days) * 86_400
                + Int128(duration.hours) * 3_600
                + Int128(duration.minutes) * 60
                + Int128(duration.seconds),
            nanoseconds: Int128(duration.nanoseconds)
        )
    }

    public func subtracting(_ duration: ISO.`8601`.`1`.Duration) throws(ISO.`8601`.`1`.DateTime.Error) -> ISO.`8601`.`1`.DateTime {
        try shifted(
            months: -(Int128(duration.years) * 12 + Int128(duration.months)),
            seconds:
                -(Int128(duration.days) * 86_400
                + Int128(duration.hours) * 3_600
                + Int128(duration.minutes) * 60
                + Int128(duration.seconds)),
            nanoseconds: -Int128(duration.nanoseconds)
        )
    }

    private func shifted(
        months: Int128,
        seconds: Int128,
        nanoseconds: Int128
    ) throws(ISO.`8601`.`1`.DateTime.Error) -> ISO.`8601`.`1`.DateTime {
        let monthIndex = Int128(date.year) * 12 + Int128(date.month - 1) + months
        let shiftedYear = monthIndex >= 0 ? monthIndex / 12 : (monthIndex - 11) / 12
        guard let year = Int(exactly: shiftedYear) else {
            throw .date(.yearOutOfRange(Int(clamping: shiftedYear)))
        }
        let month = Int(monthIndex - shiftedYear * 12) + 1
        let day = min(date.day, Int(bitPattern: ISO.`8601`.`1`.CalendarDate.numberOfDays(inMonth: month, year: year)))

        let anchor = try ISO.`8601`.`1`.DateTime(
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute,
            second: second,
            nanoseconds: self.nanoseconds,
            offset: offset
        )

        let perSecond: Int128 = 1_000_000_000
        let total =
            Int128(anchor.instant.seconds) * perSecond
            + Int128(anchor.instant.nanoseconds)
            + seconds * perSecond
            + nanoseconds
        let fraction = (total % perSecond + perSecond) % perSecond
        let wholeSeconds = (total - fraction) / perSecond
        guard let secondsSinceUnixEpoch = Int64(exactly: wholeSeconds) else {
            throw .date(.daysSinceUnixEpochOutOfRange(Int(clamping: wholeSeconds / 86_400)))
        }
        let instant = Time::Time.Instant(
            _unchecked: (),
            secondsSinceUnixEpoch: secondsSinceUnixEpoch,
            nanosecondFraction: Int32(fraction)
        )

        return try ISO.`8601`.`1`.DateTime(instant, offset: offset)
    }
}

extension ISO.`8601`.`1`.DateTime {

    public static func + (
        lhs: ISO.`8601`.`1`.DateTime,
        rhs: ISO.`8601`.`1`.Duration
    ) throws(ISO.`8601`.`1`.DateTime.Error) -> ISO.`8601`.`1`.DateTime {
        try lhs.adding(rhs)
    }

    public static func - (
        lhs: ISO.`8601`.`1`.DateTime,
        rhs: ISO.`8601`.`1`.Duration
    ) throws(ISO.`8601`.`1`.DateTime.Error) -> ISO.`8601`.`1`.DateTime {
        try lhs.subtracting(rhs)
    }
}
