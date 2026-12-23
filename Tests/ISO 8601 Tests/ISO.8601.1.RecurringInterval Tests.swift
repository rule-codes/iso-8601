import Foundation
import Testing

@testable import ISO_8601

@Suite
struct `ISO.8601.1.RecurringInterval Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}
}

extension `ISO.8601.1.RecurringInterval Tests`.Unit {

    @Test
    func `Create recurring interval with count`() throws {
        let start = try ISO.`8601`.`1`.DateTime(year: 2019, month: 1, day: 1)
        let duration = try ISO.`8601`.`1`.Duration(days: 1)
        let interval = ISO.`8601`.`1`.Interval.startDuration(start: start, duration: duration)
        let recurring = ISO.`8601`.`1`.RecurringInterval(repetitions: 5, interval: interval)

        #expect(recurring.repetitions == 5)
        #expect(recurring.isUnlimited == false)
        #expect(recurring.interval == interval)
    }

    @Test
    func `Create unlimited recurring interval`() throws {
        let duration = try ISO.`8601`.`1`.Duration(days: 7)
        let interval = ISO.`8601`.`1`.Interval.duration(duration)
        let recurring = ISO.`8601`.`1`.RecurringInterval(repetitions: nil, interval: interval)

        #expect(recurring.repetitions == nil)
        #expect(recurring.isUnlimited == true)
    }

    @Test
    func `Format recurring interval with count`() throws {
        let start = try ISO.`8601`.`1`.DateTime(year: 2019, month: 1, day: 1)
        let duration = try ISO.`8601`.`1`.Duration(days: 1)
        let interval = ISO.`8601`.`1`.Interval.startDuration(start: start, duration: duration)
        let recurring = ISO.`8601`.`1`.RecurringInterval(repetitions: 5, interval: interval)
        let formatted = recurring.description

        #expect(formatted.hasPrefix("R5/"))
        #expect(formatted.contains("2019-01-01"))
        #expect(formatted.contains("P1D"))
    }

    @Test
    func `Format unlimited recurring interval`() throws {
        let start = try ISO.`8601`.`1`.DateTime(year: 2019, month: 1, day: 1)
        let duration = try ISO.`8601`.`1`.Duration(days: 7)
        let interval = ISO.`8601`.`1`.Interval.startDuration(start: start, duration: duration)
        let recurring = ISO.`8601`.`1`.RecurringInterval(repetitions: nil, interval: interval)
        let formatted = recurring.description

        #expect(formatted.hasPrefix("R/"))
        #expect(!formatted.hasPrefix("R0/"))
    }

    @Test
    func `Format recurring with duration only`() throws {
        let duration = try ISO.`8601`.`1`.Duration(months: 1)
        let interval = ISO.`8601`.`1`.Interval.duration(duration)
        let recurring = ISO.`8601`.`1`.RecurringInterval(repetitions: 12, interval: interval)
        let formatted = recurring.description

        #expect(formatted == "R12/P1M")
    }

    @Test
    func `Parse recurring interval with count`() throws {
        let recurring = try ISO.`8601`.`1`.RecurringInterval("R5/2019-01-01T00:00:00Z/P1D")

        #expect(recurring.repetitions == 5)
        #expect(recurring.isUnlimited == false)

        guard case .startDuration(let start, let dur) = recurring.interval else {
            Issue.record("Expected startDuration interval")
            return
        }

        #expect(start.date.year == 2019)
        #expect(start.date.month == 1)
        #expect(start.date.day == 1)
        #expect(dur.days == 1)
    }

    @Test
    func `Parse unlimited recurring interval`() throws {
        let recurring = try ISO.`8601`.`1`.RecurringInterval("R/2019-01-01T00:00:00Z/P7D")

        #expect(recurring.repetitions == nil)
        #expect(recurring.isUnlimited == true)

        guard case .startDuration(_, let dur) = recurring.interval else {
            Issue.record("Expected startDuration interval")
            return
        }

        #expect(dur.days == 7)
    }

    @Test
    func `Parse recurring with duration only`() throws {
        let recurring = try ISO.`8601`.`1`.RecurringInterval("R12/P1M")

        #expect(recurring.repetitions == 12)

        guard case .duration(let dur) = recurring.interval else {
            Issue.record("Expected duration interval")
            return
        }

        #expect(dur.months == 1)
    }

    @Test
    func `Parse recurring with end date`() throws {
        let recurring = try ISO.`8601`.`1`.RecurringInterval(
            "R3/P1Y2M10DT2H30M/2019-12-31T23:59:59Z"
        )

        #expect(recurring.repetitions == 3)

        guard case .durationEnd(let dur, let end) = recurring.interval else {
            Issue.record("Expected durationEnd interval")
            return
        }

        #expect(dur.years == 1)
        #expect(dur.months == 2)
        #expect(dur.days == 10)
        #expect(dur.hours == 2)
        #expect(dur.minutes == 30)

        #expect(end.date.year == 2019)
        #expect(end.date.month == 12)
        #expect(end.date.day == 31)
    }

    @Test
    func `Parse recurring with start and end`() throws {
        let recurring = try ISO.`8601`.`1`.RecurringInterval(
            "R7/2019-01-01T00:00:00Z/2019-01-08T00:00:00Z"
        )

        #expect(recurring.repetitions == 7)

        guard case .startEnd(let start, let end) = recurring.interval else {
            Issue.record("Expected startEnd interval")
            return
        }

        #expect(start.date.day == 1)
        #expect(end.date.day == 8)
    }

    @Test
    func `Recurring intervals with same values are equal`() throws {
        let duration = try ISO.`8601`.`1`.Duration(days: 1)
        let interval = ISO.`8601`.`1`.Interval.duration(duration)
        let r1 = ISO.`8601`.`1`.RecurringInterval(repetitions: 5, interval: interval)
        let r2 = ISO.`8601`.`1`.RecurringInterval(repetitions: 5, interval: interval)

        #expect(r1 == r2)
    }

    @Test
    func `Recurring intervals with different repetitions are not equal`() throws {
        let duration = try ISO.`8601`.`1`.Duration(days: 1)
        let interval = ISO.`8601`.`1`.Interval.duration(duration)
        let r1 = ISO.`8601`.`1`.RecurringInterval(repetitions: 5, interval: interval)
        let r2 = ISO.`8601`.`1`.RecurringInterval(repetitions: 10, interval: interval)

        #expect(r1 != r2)
    }

    @Test
    func `Unlimited and limited recurring intervals are not equal`() throws {
        let duration = try ISO.`8601`.`1`.Duration(days: 1)
        let interval = ISO.`8601`.`1`.Interval.duration(duration)
        let r1 = ISO.`8601`.`1`.RecurringInterval(repetitions: nil, interval: interval)
        let r2 = ISO.`8601`.`1`.RecurringInterval(repetitions: 5, interval: interval)

        #expect(r1 != r2)
    }
}

extension `ISO.8601.1.RecurringInterval Tests`.`Edge Case` {

    @Test
    func `Reject negative repetitions`() throws {
        #expect(throws: __RecurringIntervalParserError.self) {
            _ = try ISO.`8601`.`1`.RecurringInterval("R-1/P1D")
        }
    }

    @Test
    func `Accept zero repetitions`() throws {
        let duration = try ISO.`8601`.`1`.Duration(days: 1)
        let interval = ISO.`8601`.`1`.Interval.duration(duration)
        let recurring = ISO.`8601`.`1`.RecurringInterval(repetitions: 0, interval: interval)

        #expect(recurring.repetitions == 0)
    }

    @Test
    func `Reject recurring without R prefix`() throws {
        #expect(throws: __RecurringIntervalParserError.self) {
            _ = try ISO.`8601`.`1`.RecurringInterval("5/2019-01-01T00:00:00Z/P1D")
        }
    }

    @Test
    func `Reject recurring without slash`() throws {
        #expect(throws: __RecurringIntervalParserError.self) {
            _ = try ISO.`8601`.`1`.RecurringInterval("R5")
        }
    }

    @Test
    func `Reject recurring with invalid count`() throws {
        #expect(throws: __RecurringIntervalParserError.self) {
            _ = try ISO.`8601`.`1`.RecurringInterval("RABC/P1D")
        }
    }

    @Test
    func `Reject recurring with just R`() throws {
        #expect(throws: __RecurringIntervalParserError.self) {
            _ = try ISO.`8601`.`1`.RecurringInterval("R")
        }
    }
}

extension `ISO.8601.1.RecurringInterval Tests`.Integration {

    @Test
    func `Round-trip recurring interval with count`() throws {
        let start = try ISO.`8601`.`1`.DateTime(year: 2019, month: 1, day: 1)
        let duration = try ISO.`8601`.`1`.Duration(days: 1)
        let interval = ISO.`8601`.`1`.Interval.startDuration(start: start, duration: duration)
        let original = ISO.`8601`.`1`.RecurringInterval(repetitions: 5, interval: interval)
        let formatted = original.description
        let parsed = try ISO.`8601`.`1`.RecurringInterval(formatted)

        #expect(parsed == original)
    }

    @Test
    func `Round-trip unlimited recurring interval`() throws {
        let duration = try ISO.`8601`.`1`.Duration(days: 7)
        let interval = ISO.`8601`.`1`.Interval.duration(duration)
        let original = ISO.`8601`.`1`.RecurringInterval(repetitions: nil, interval: interval)
        let formatted = original.description
        let parsed = try ISO.`8601`.`1`.RecurringInterval(formatted)

        #expect(parsed == original)
    }

    @Test
    func `Recurring interval encodes to JSON string`() throws {
        let duration = try ISO.`8601`.`1`.Duration(days: 1)
        let interval = ISO.`8601`.`1`.Interval.duration(duration)
        let recurring = ISO.`8601`.`1`.RecurringInterval(repetitions: 5, interval: interval)
        let encoder = JSONEncoder()
        let data = try encoder.encode(recurring)
        let string = String(data: data, encoding: .utf8)

        #expect(string?.contains("R5") == true)
        #expect(string?.contains("P1D") == true)
    }

    @Test
    func `Recurring interval decodes from JSON string`() throws {
        let json = Data("\"R12/P1M\"".utf8)
        let decoder = JSONDecoder()
        let recurring = try decoder.decode(ISO.`8601`.`1`.RecurringInterval.self, from: json)

        #expect(recurring.repetitions == 12)

        guard case .duration(let dur) = recurring.interval else {
            Issue.record("Expected duration interval")
            return
        }

        #expect(dur.months == 1)
    }
}
