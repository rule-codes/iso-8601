import Testing
import Time

@testable import ISO_8601

enum `Calendar Date Zone Tests` {}

extension `Calendar Date Zone Tests` {

    static func instant(_ seconds: Int64, _ nanoseconds: Int32 = 0) throws(Time.Instant.Error) -> Time.Instant {
        try Time.Instant(secondsSinceUnixEpoch: seconds, nanosecondFraction: nanoseconds)
    }

    static func date(_ year: Int, _ month: Int, _ day: Int) throws(ISO.`8601`.`1`.CalendarDate.Error) -> ISO.`8601`.`1`.CalendarDate {
        try ISO.`8601`.`1`.CalendarDate(year: year, month: month, day: day)
    }

    static let midnight: Int64 = 1_709_251_200

    @Suite
    struct `Fixed offset` {

        @Test
        func `UTC at midnight is the new day`() throws {
            let date = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(midnight), in: Time.Zone.utc)
            #expect(date == (try `Calendar Date Zone Tests`.date(2024, 3, 1)))
        }

        @Test
        func `UTC one nanosecond before midnight is the old day`() throws {
            let date = try ISO.`8601`.`1`.CalendarDate(
                `Calendar Date Zone Tests`.instant(midnight - 1, 999_999_999),
                in: Time.Zone.utc
            )
            #expect(date == (try `Calendar Date Zone Tests`.date(2024, 2, 29)))
        }

        @Test
        func `positive offset moves past midnight earlier`() throws {
            let zone = try Time.Zone(hours: 1)
            let at = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(midnight - 3_600), in: zone)
            let before = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(midnight - 3_601), in: zone)
            #expect(at == (try `Calendar Date Zone Tests`.date(2024, 3, 1)))
            #expect(before == (try `Calendar Date Zone Tests`.date(2024, 2, 29)))
        }

        @Test
        func `negative offset moves past midnight later`() throws {
            let zone = try Time.Zone(hours: -5)
            let at = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(midnight + 18_000), in: zone)
            let before = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(midnight + 17_999), in: zone)
            #expect(at == (try `Calendar Date Zone Tests`.date(2024, 3, 1)))
            #expect(before == (try `Calendar Date Zone Tests`.date(2024, 2, 29)))
        }

        @Test
        func `half hour offset`() throws {
            let zone = try Time.Zone(hours: 5, minutes: 30)
            let at = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(midnight - 19_800), in: zone)
            let before = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(midnight - 19_801), in: zone)
            #expect(at == (try `Calendar Date Zone Tests`.date(2024, 3, 1)))
            #expect(before == (try `Calendar Date Zone Tests`.date(2024, 2, 29)))
        }

        @Test
        func `offset with seconds`() throws {
            let zone = Time.Zone(seconds: 1_172)
            let at = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(midnight - 1_172), in: zone)
            let before = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(midnight - 1_173), in: zone)
            #expect(at == (try `Calendar Date Zone Tests`.date(2024, 3, 1)))
            #expect(before == (try `Calendar Date Zone Tests`.date(2024, 2, 29)))
        }
    }

    @Suite
    struct `Date line` {

        @Test
        func `one instant is two dates across the date line`() throws {
            let instant = try `Calendar Date Zone Tests`.instant(1_735_646_400)
            let kiritimati = try ISO.`8601`.`1`.CalendarDate(instant, in: try Time.Zone(hours: 14))
            let baker = try ISO.`8601`.`1`.CalendarDate(instant, in: try Time.Zone(hours: -12))
            #expect(kiritimati == (try `Calendar Date Zone Tests`.date(2025, 1, 1)))
            #expect(baker == (try `Calendar Date Zone Tests`.date(2024, 12, 31)))
        }

        @Test
        func `plus fourteen hours at midnight`() throws {
            let zone = try Time.Zone(hours: 14)
            let at = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(1_735_639_200), in: zone)
            let before = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(1_735_639_199), in: zone)
            #expect(at == (try `Calendar Date Zone Tests`.date(2025, 1, 1)))
            #expect(before == (try `Calendar Date Zone Tests`.date(2024, 12, 31)))
        }

        @Test
        func `minus twelve hours at midnight`() throws {
            let zone = try Time.Zone(hours: -12)
            let at = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(1_735_732_800), in: zone)
            let before = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(1_735_732_799), in: zone)
            #expect(at == (try `Calendar Date Zone Tests`.date(2025, 1, 1)))
            #expect(before == (try `Calendar Date Zone Tests`.date(2024, 12, 31)))
        }

        @Test
        func `before the Unix epoch`() throws {
            let instant = try `Calendar Date Zone Tests`.instant(-3_600)
            let utc = try ISO.`8601`.`1`.CalendarDate(instant, in: Time.Zone.utc)
            let plusOne = try ISO.`8601`.`1`.CalendarDate(instant, in: try Time.Zone(hours: 1))
            #expect(utc == (try `Calendar Date Zone Tests`.date(1969, 12, 31)))
            #expect(plusOne == (try `Calendar Date Zone Tests`.date(1970, 1, 1)))
        }
    }

    @Suite
    struct Rule {

        @Test
        func `rule uses the offset in effect at the instant`() throws {
            let change: Int64 = 1_325_239_200
            let samoa = Time.Zone.Rule { instant in
                instant.seconds < change ? .seconds(-36_000) : .seconds(50_400)
            }
            let last = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(change - 1), in: samoa)
            let first = try ISO.`8601`.`1`.CalendarDate(`Calendar Date Zone Tests`.instant(change), in: samoa)
            #expect(last == (try `Calendar Date Zone Tests`.date(2011, 12, 29)))
            #expect(first == (try `Calendar Date Zone Tests`.date(2011, 12, 31)))
        }

        @Test
        func `a day starts at its local midnight under the rule in effect then`() throws {
            let amsterdam = Time.Zone.Rule { instant in
                instant.seconds < 1_711_846_800 ? .seconds(3_600) : .seconds(7_200)
            }
            let winter = try Time.Instant(`Calendar Date Zone Tests`.date(2024, 3, 1), in: amsterdam)
            let summer = try Time.Instant(`Calendar Date Zone Tests`.date(2024, 4, 1), in: amsterdam)
            #expect(winter == (try `Calendar Date Zone Tests`.instant(midnight - 3_600)))
            #expect(summer == (try `Calendar Date Zone Tests`.instant(1_711_929_600 - 7_200)))
            #expect(try ISO.`8601`.`1`.CalendarDate(summer, in: amsterdam) == (try `Calendar Date Zone Tests`.date(2024, 4, 1)))
        }

        @Test
        func `the day after a skipped day starts at the change`() throws {
            let change: Int64 = 1_325_239_200
            let samoa = Time.Zone.Rule { instant in
                instant.seconds < change ? .seconds(-36_000) : .seconds(50_400)
            }
            let start = try Time.Instant(`Calendar Date Zone Tests`.date(2011, 12, 31), in: samoa)
            #expect(try ISO.`8601`.`1`.CalendarDate(start, in: samoa) == (try `Calendar Date Zone Tests`.date(2011, 12, 31)))
            #expect(start.seconds == change)
        }

        @Test
        func `fixed rule matches the fixed offset`() throws {
            let zone = try Time.Zone(hours: -5)
            let rule = Time.Zone.Rule { _ in zone }
            let instant = try `Calendar Date Zone Tests`.instant(midnight + 17_999)
            #expect(
                try ISO.`8601`.`1`.CalendarDate(instant, in: rule) == ISO.`8601`.`1`.CalendarDate(instant, in: zone)
            )
        }
    }
}
