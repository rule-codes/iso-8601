import Testing

@testable import ISO_8601

enum `ISO.8601.1.DateTime.Formatter Tests` {}

extension `ISO.8601.1.DateTime.Formatter Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.8601.1.DateTime.Formatter Tests`.Test.Unit {
    @Test
    func `UTC format renders the true UTC instant, not the offset-shifted local wall clock`()
        throws
    {
        let utcAnchor = try ISO.`8601`.`1`.DateTime("2024-01-15T10:30:00Z")
        let displayedAtPlusTwo = try ISO.`8601`.`1`.DateTime(utcAnchor.instant, offset: .init(seconds: 7200))

        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            displayedAtPlusTwo,
            date: .calendar(extended: true),
            time: .time(extended: true),
            timezone: .utc
        )

        #expect(formatted == "2024-01-15T10:30:00Z")
    }

    @Test
    func `Offset format still renders local wall-clock components with the explicit suffix`()
        throws
    {
        let utcAnchor = try ISO.`8601`.`1`.DateTime("2024-01-15T10:30:00Z")
        let displayedAtPlusTwo = try ISO.`8601`.`1`.DateTime(utcAnchor.instant, offset: .init(seconds: 7200))

        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            displayedAtPlusTwo,
            date: .calendar(extended: true),
            time: .time(extended: true),
            timezone: .offset(extended: true)
        )

        #expect(formatted == "2024-01-15T12:30:00+02:00")
    }
}

extension `ISO.8601.1.DateTime.Formatter Tests`.Test.`Edge Case` {
    @Test
    func `UTC format rolls the date across the day boundary when the offset requires it`()
        throws
    {

        let utcAnchor = try ISO.`8601`.`1`.DateTime("2024-01-15T23:15:00Z")
        let displayedAtPlusThree = try ISO.`8601`.`1`.DateTime(utcAnchor.instant, offset: .init(seconds: 10800))

        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            displayedAtPlusThree,
            date: .calendar(extended: true),
            time: .time(extended: true),
            timezone: .utc
        )

        #expect(formatted == "2024-01-15T23:15:00Z")
    }

    @Test
    func `Offset format for the same instant still rolls forward to the local day`() throws {
        let utcAnchor = try ISO.`8601`.`1`.DateTime("2024-01-15T23:15:00Z")
        let displayedAtPlusThree = try ISO.`8601`.`1`.DateTime(utcAnchor.instant, offset: .init(seconds: 10800))

        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            displayedAtPlusThree,
            date: .calendar(extended: true),
            time: .time(extended: true),
            timezone: .offset(extended: true)
        )

        #expect(formatted == "2024-01-16T02:15:00+03:00")
    }

    @Test
    func `Zero-offset DateTime is unaffected by the UTC-rendering fix`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(
            year: 2024,
            month: 1,
            day: 15,
            hour: 12,
            minute: 30,
            second: 45
        )

        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .calendar(extended: true),
            time: .time(extended: true),
            timezone: .utc
        )

        #expect(formatted == "2024-01-15T12:30:45Z")
    }
}

extension `ISO.8601.1.DateTime.Formatter Tests`.Test.Unit {
    @Test
    func `A fixed fraction keeps its zeros and truncates`() throws {
        let whole = try ISO.`8601`.`1`.DateTime(year: 2026, month: 11, day: 17, hour: 12)
        let fine = try ISO.`8601`.`1`.DateTime(year: 2026, month: 11, day: 17, hour: 12, nanoseconds: 123_456_789)

        #expect(ISO.`8601`.`1`.DateTime.Formatter.format(whole, fraction: .digits(3)) == "2026-11-17T12:00:00.000Z")
        #expect(ISO.`8601`.`1`.DateTime.Formatter.format(fine, fraction: .digits(3)) == "2026-11-17T12:00:00.123Z")
        #expect(ISO.`8601`.`1`.DateTime.Formatter.format(fine, fraction: .digits(6)) == "2026-11-17T12:00:00.123456Z")
        #expect(ISO.`8601`.`1`.DateTime.Formatter.format(fine, fraction: .digits(0)) == "2026-11-17T12:00:00Z")
        #expect(ISO.`8601`.`1`.DateTime.Formatter.format(fine) == "2026-11-17T12:00:00.123456789Z")
    }

    @Test
    func `A fixed fraction in UTC sorts as text in instant order`() throws {
        let instants = try [0, 1_000, 999_999_000, 1].map {
            try ISO.`8601`.`1`.DateTime(year: 2026, month: 11, day: 17, nanoseconds: $0)
        }
        let texts = instants.map { ISO.`8601`.`1`.DateTime.Formatter.format($0, fraction: .digits(6)) }

        #expect(texts.sorted() == instants.sorted().map { ISO.`8601`.`1`.DateTime.Formatter.format($0, fraction: .digits(6)) })
    }

    @Test
    func `A fixed fraction parses back to the truncated instant`() throws {
        let fine = try ISO.`8601`.`1`.DateTime(year: 2026, month: 11, day: 17, nanoseconds: 123_456_789)
        let text = ISO.`8601`.`1`.DateTime.Formatter.format(fine, fraction: .digits(6))

        #expect(try ISO.`8601`.`1`.DateTime(text).nanoseconds == 123_456_000)
    }
}
