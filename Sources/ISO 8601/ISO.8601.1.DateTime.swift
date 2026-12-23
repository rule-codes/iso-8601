import Byte
import Cursor
public import Time

extension ISO.`8601`.`1` {

    public struct DateTime: Sendable {

        public let date: CalendarDate

        public let hour: Int

        public let minute: Int

        public let second: Int

        public let nanoseconds: Int

        public let offset: Timezone.Offset

        public init(
            date: CalendarDate,
            hour: some BinaryInteger = Int.zero,
            minute: some BinaryInteger = Int.zero,
            second: some BinaryInteger = Int.zero,
            nanoseconds: some BinaryInteger = Int.zero,
            offset: Timezone.Offset = .utc
        ) throws(Error) {
            let hour = Int(clamping: hour)
            let minute = Int(clamping: minute)
            let second = Int(clamping: second)
            let nanoseconds = Int(clamping: nanoseconds)
            guard (0...23).contains(hour) else { throw .hourOutOfRange(hour) }
            guard (0...59).contains(minute) else { throw .minuteOutOfRange(minute) }
            guard (0...59).contains(second) else { throw .secondOutOfRange(second) }
            guard (0..<1_000_000_000).contains(nanoseconds) else {
                throw .nanosecondsOutOfRange(nanoseconds)
            }
            self.date = date
            self.hour = hour
            self.minute = minute
            self.second = second
            self.nanoseconds = nanoseconds
            self.offset = offset
        }
    }
}

extension ISO.`8601`.`1`.DateTime {

    public init(
        year: some BinaryInteger,
        month: some BinaryInteger,
        day: some BinaryInteger,
        hour: some BinaryInteger = Int.zero,
        minute: some BinaryInteger = Int.zero,
        second: some BinaryInteger = Int.zero,
        nanoseconds: some BinaryInteger = Int.zero,
        offset: ISO.`8601`.`1`.Timezone.Offset = .utc
    ) throws(Error) {
        let date: ISO.`8601`.`1`.CalendarDate
        do throws(ISO.`8601`.`1`.CalendarDate.Error) {
            date = try ISO.`8601`.`1`.CalendarDate(year: year, month: month, day: day)
        } catch {
            throw .date(error)
        }
        try self.init(
            date: date,
            hour: hour,
            minute: minute,
            second: second,
            nanoseconds: nanoseconds,
            offset: offset
        )
    }
}

extension ISO.`8601`.`1`.DateTime {

    public init(
        _ instant: Time.Instant,
        offset: ISO.`8601`.`1`.Timezone.Offset = .utc
    ) throws(Error) {
        let local =
            Int128(instant.seconds) * Self.nanosecondsPerSecond
            + Int128(instant.nanoseconds)
            + Int128(offset.seconds) * Self.nanosecondsPerSecond
        let nanosecondOfDay =
            (local % Self.nanosecondsPerDay + Self.nanosecondsPerDay) % Self.nanosecondsPerDay
        let secondOfDay = Int(nanosecondOfDay / Self.nanosecondsPerSecond)
        let date: ISO.`8601`.`1`.CalendarDate
        do throws(ISO.`8601`.`1`.CalendarDate.Error) {
            date = try ISO.`8601`.`1`.CalendarDate(
                daysSinceUnixEpoch: Int(clamping: (local - nanosecondOfDay) / Self.nanosecondsPerDay)
            )
        } catch {
            throw .date(error)
        }
        try self.init(
            date: date,
            hour: secondOfDay / 3_600,
            minute: secondOfDay % 3_600 / 60,
            second: secondOfDay % 60,
            nanoseconds: Int(nanosecondOfDay % Self.nanosecondsPerSecond),
            offset: offset
        )
    }

    public var instant: Time.Instant {
        let total: Int128 = nanosecondsSinceUnixEpoch
        let perSecond: Int128 = Self.nanosecondsPerSecond
        let fraction: Int128 = (total % perSecond + perSecond) % perSecond
        let seconds: Int128 = (total - fraction) / perSecond
        return Time.Instant(
            _unchecked: (),
            secondsSinceUnixEpoch: Int64(seconds),
            nanosecondFraction: Int32(fraction)
        )
    }
}

extension ISO.`8601`.`1`.DateTime {

    static let nanosecondsPerSecond: Int128 = 1_000_000_000

    static let nanosecondsPerDay: Int128 = 86_400 * nanosecondsPerSecond

    var secondOfDay: Int {
        hour * 3_600 + minute * 60 + second
    }

    var nanosecondsSinceUnixEpoch: Int128 {
        (Int128(date.daysSinceUnixEpoch) * 86_400 + Int128(secondOfDay - offset.seconds))
            * Self.nanosecondsPerSecond
            + Int128(nanoseconds)
    }
}

extension ISO.`8601`.`1`.DateTime: Hashable, Comparable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.nanosecondsSinceUnixEpoch == rhs.nanosecondsSinceUnixEpoch
    }

    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.nanosecondsSinceUnixEpoch < rhs.nanosecondsSinceUnixEpoch
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(nanosecondsSinceUnixEpoch)
    }
}

extension ISO.`8601`.`1`.DateTime: CustomStringConvertible {

    public var description: String {
        Formatter.format(self, timezone: offset == .utc ? .utc : .offset(extended: true))
    }
}

#if !hasFeature(Embedded)
    extension ISO.`8601`.`1`.DateTime: Codable {

        public init(from decoder: any Decoder) throws {
            self = try ISO.`8601`.`1`.DateTime(try decoder.singleValueContainer().decode(String.self))
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(description)
        }
    }
#endif

extension ISO.`8601`.`1`.DateTime {

    public init(_ string: String) throws(ISO.`8601`.`1`.DateTime.Parser.Error) {
        var input = ISO.`8601`.`1`.Text(string)
        let value = try ISO.`8601`.`1`.DateTime.Parser<ISO.`8601`.`1`.Text>().parse(&input)
        guard input.isEmpty else { throw .unexpectedTrailingInput }
        self = value
    }
}
