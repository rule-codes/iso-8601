import Foundation
import ISO_8601
import Testing

@Suite struct `ISO.8601.1.CalendarDate Tests` {
    private func roundTrip<Value: Codable>(_ value: Value) throws -> (json: String, value: Value) {
        let data = try JSONEncoder().encode(value)
        return (String(decoding: data, as: UTF8.self), try JSONDecoder().decode(Value.self, from: data))
    }

    private func decode<Value: Decodable>(_ type: Value.Type, _ text: String) throws -> Value {
        try JSONDecoder().decode(Value.self, from: Data("\"\(text)\"".utf8))
    }

    @Test func `a date is coded and described as YYYY-MM-DD, and ordered by the calendar`() throws {
        let date = try ISO.`8601`.`1`.CalendarDate(year: 2026, month: 3, day: 14)
        let coded = try roundTrip(date)
        #expect(coded.json == "\"2026-03-14\"")
        #expect(coded.value == date)
        #expect(date.description == "2026-03-14")
        #expect(date < (try ISO.`8601`.`1`.CalendarDate(year: 2026, month: 4, day: 1)))
        #expect(throws: DecodingError.self) { try decode(ISO.`8601`.`1`.CalendarDate.self, "2026-02-30") }
    }

    @Test func `a month is the month of its date, with its own length, order, and text`() throws {
        let month = ISO.`8601`.`1`.CalendarDate.Month(try ISO.`8601`.`1`.CalendarDate(year: 2028, month: 2, day: 3))
        #expect(month.numberOfDays == 29)
        #expect(month < (try ISO.`8601`.`1`.CalendarDate.Month(year: 2028, month: 3)))
        #expect(month.description == "2028-02")
        let coded = try roundTrip(month)
        #expect(coded.json == "\"2028-02\"")
        #expect(coded.value == month)
        #expect(throws: DecodingError.self) { try decode(ISO.`8601`.`1`.CalendarDate.Month.self, "2028-13") }
    }

    @Test func `a reduced date is made from the parts it is known to`() throws {
        let year = try ISO.`8601`.`1`.CalendarDate.Reduced(year: 2026)
        let month = try ISO.`8601`.`1`.CalendarDate.Reduced(year: 2026, month: 3)
        let day = try ISO.`8601`.`1`.CalendarDate.Reduced(year: 2026, month: 3, day: 14)
        #expect([year, month, day].map(\.description) == ["2026", "2026-03", "2026-03-14"])
        #expect(year.date == nil)
        #expect(month.date == nil)
        #expect(day.date == (try ISO.`8601`.`1`.CalendarDate(year: 2026, month: 3, day: 14)))
        #expect(year < month)
        #expect(month < day)
        #expect(!(day < year))
        #expect(throws: ISO.`8601`.`1`.CalendarDate.Error.self) {
            try ISO.`8601`.`1`.CalendarDate.Reduced(year: 2026, day: 14)
        }
    }

    @Test func `a reduced date is coded at its precision`() throws {
        for text in ["2026", "2026-03", "2026-03-14"] {
            let value = try decode(ISO.`8601`.`1`.CalendarDate.Reduced.self, text)
            let coded = try roundTrip(value)
            #expect(coded.json == "\"\(text)\"")
            #expect(coded.value == value)
        }
        #expect(throws: DecodingError.self) { try decode(ISO.`8601`.`1`.CalendarDate.Reduced.self, "26") }
    }

    @Test func `equal instants hash alike, and are coded as their text`() throws {
        let utc = try ISO.`8601`.`1`.DateTime(year: 2026, month: 3, day: 14, hour: 12)
        let offset = try ISO.`8601`.`1`.DateTime(
            year: 2026,
            month: 3,
            day: 14,
            hour: 13,
            offset: .init(seconds: 3_600)
        )
        #expect(Set([utc, offset]).count == 1)
        #expect(try roundTrip(utc).value == utc)
    }

    @Test func `offsets are ordered by their seconds`() throws {
        #expect((try ISO.`8601`.`1`.Timezone.Offset(seconds: -3_600)) < .utc)
    }

    @Test func `the end of a day needs no minute or second`() throws {
        let time = try ISO.`8601`.`1`.Time(hour: 24)
        #expect(time.minute == nil)
        #expect(time.second == nil)
        #expect(throws: ISO.`8601`.`1`.Time.Error.self) { try ISO.`8601`.`1`.Time(hour: 1, minute: 60) }
        #expect(throws: ISO.`8601`.`1`.Time.Error.self) { try ISO.`8601`.`1`.Time(hour: 1, second: 61) }
    }

    @Test func `a day outside the four-digit years is clamped to the first or the last`() {
        #expect(ISO.`8601`.`1`.CalendarDate(clampingDaysSinceUnixEpoch: 0).basic == "19700101")
        #expect(ISO.`8601`.`1`.CalendarDate(clampingDaysSinceUnixEpoch: Int.min).basic == "00000101")
        #expect(ISO.`8601`.`1`.CalendarDate(clampingDaysSinceUnixEpoch: Int.max).basic == "99991231")
    }
}
