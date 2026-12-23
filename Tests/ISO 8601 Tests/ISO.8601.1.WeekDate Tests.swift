import Foundation
import Testing

@testable import ISO_8601

@Suite
struct `ISO.8601.1.WeekDate Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}
}

extension `ISO.8601.1.WeekDate Tests`.Unit {

    @Test
    func `Create week date`() throws {
        let weekDate = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 3, weekday: 1)

        #expect(weekDate.weekYear == 2024)
        #expect(weekDate.week == 3)
        #expect(weekDate.weekday == 1)
    }

    @Test(arguments: [1, 2, 3, 4, 5, 6, 7])
    func `Create week date for all weekdays`(weekday: Int) throws {
        let weekDate = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 1, weekday: weekday)
        #expect(weekDate.weekday == weekday)
    }

    @Test
    func `Week dates with same values are equal`() throws {
        let wd1 = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 3, weekday: 1)
        let wd2 = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 3, weekday: 1)

        #expect(wd1 == wd2)
    }

    @Test
    func `Week dates with different values are not equal`() throws {
        let wd1 = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 3, weekday: 1)
        let wd2 = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 3, weekday: 2)

        #expect(wd1 != wd2)
    }
}

extension `ISO.8601.1.WeekDate Tests`.`Edge Case` {

    @Test(arguments: [0, 8, -1, 10])
    func `Reject invalid weekday`(weekday: Int) throws {
        #expect(throws: ISO.`8601`.`1`.WeekDate.Error.self) {
            _ = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 1, weekday: weekday)
        }
    }

    @Test
    func `Reject invalid week 0`() throws {
        #expect(throws: ISO.`8601`.`1`.WeekDate.Error.self) {
            _ = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 0, weekday: 1)
        }
    }

    @Test
    func `Reject week 53 in year with only 52 weeks`() throws {

        #expect(throws: ISO.`8601`.`1`.WeekDate.Error.self) {
            _ = try ISO.`8601`.`1`.WeekDate(weekYear: 2023, week: 53, weekday: 1)
        }
    }
}

extension `ISO.8601.1.WeekDate Tests`.Integration {

    @Test
    func `Convert week date to datetime`() throws {
        let weekDate = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 1, weekday: 1)
        let dateTime = try ISO.`8601`.`1`.DateTime(date: ISO.`8601`.`1`.CalendarDate(weekDate))

        #expect(dateTime.date.year == 2024 || dateTime.date.year == 2023)
    }

    @Test
    func `Week date conversion produces correct weekday`() throws {
        let weekDate = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 3, weekday: 2)
        let dateTime = try ISO.`8601`.`1`.DateTime(date: ISO.`8601`.`1`.CalendarDate(weekDate))

        #expect(dateTime.date.weekday.isoNumber == 2)
    }

    @Test
    func `Round-trip datetime to week date`() throws {
        let original = try ISO.`8601`.`1`.DateTime(year: 2024, month: 1, day: 15)
        let weekDate = ISO.`8601`.`1`.WeekDate(original.date)
        let converted = try ISO.`8601`.`1`.DateTime(date: ISO.`8601`.`1`.CalendarDate(weekDate))

        #expect(original.date.year == converted.date.year)
        #expect(original.date.month == converted.date.month)
        #expect(original.date.day == converted.date.day)
    }
}
