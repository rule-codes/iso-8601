import Byte
import Cursor

extension ISO.`8601`.`1` {

    public struct Duration: Sendable, Hashable {

        public let years: Int

        public let months: Int

        public let days: Int

        public let hours: Int

        public let minutes: Int

        public let seconds: Int

        public let nanoseconds: Int

        public init(
            years: some BinaryInteger = Int.zero,
            months: some BinaryInteger = Int.zero,
            days: some BinaryInteger = Int.zero,
            hours: some BinaryInteger = Int.zero,
            minutes: some BinaryInteger = Int.zero,
            seconds: some BinaryInteger = Int.zero,
            nanoseconds: some BinaryInteger = Int.zero
        ) throws(Error) {
            let years = Int(years)
            let months = Int(months)
            let days = Int(days)
            let hours = Int(hours)
            let minutes = Int(minutes)
            let seconds = Int(seconds)
            let nanoseconds = Int(clamping: nanoseconds)
            guard (0..<1_000_000_000).contains(nanoseconds) else {
                throw .nanosecondsOutOfRange(nanoseconds)
            }
            self.years = years
            self.months = months
            self.days = days
            self.hours = hours
            self.minutes = minutes
            self.seconds = seconds
            self.nanoseconds = nanoseconds
        }
    }
}

extension ISO.`8601`.`1`.Duration {

    public var isZero: Bool {
        [years, months, days, hours, minutes, seconds, nanoseconds].allSatisfy { $0 == 0 }
    }
}

extension ISO.`8601`.`1`.Duration: CustomStringConvertible {

    public var description: String {
        Formatter.format(self)
    }
}

#if !hasFeature(Embedded)
    extension ISO.`8601`.`1`.Duration: Codable {

        public init(from decoder: any Decoder) throws {
            self = try ISO.`8601`.`1`.Duration(try decoder.singleValueContainer().decode(String.self))
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(description)
        }
    }
#endif

extension ISO.`8601`.`1`.Duration {

    public init(_ string: String) throws(ISO.`8601`.`1`.Duration.Parser.Error) {
        var input = ISO.`8601`.`1`.Text(string)
        let value = try ISO.`8601`.`1`.Duration.Parser<ISO.`8601`.`1`.Text>().parse(&input)
        guard input.isEmpty else { throw .unexpectedTrailingInput }
        self = value
    }
}
