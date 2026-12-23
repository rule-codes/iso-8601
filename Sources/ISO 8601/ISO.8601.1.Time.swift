extension ISO.`8601`.`1` {

    public struct Time: Sendable, Hashable {

        public let hour: Int

        public let minute: Int?

        public let second: Int?

        public let nanoseconds: Int

        public let offset: Timezone.Offset?

        public init(
            hour: some BinaryInteger,
            minute: (some BinaryInteger)? = Int?.none,
            second: (some BinaryInteger)? = Int?.none,
            nanoseconds: some BinaryInteger = Int.zero,
            offset: Timezone.Offset? = nil
        ) throws(Error) {
            let hour = Int(clamping: hour)
            let nanoseconds = Int(clamping: nanoseconds)
            let minute = minute.map { Int(clamping: $0) }
            let second = second.map { Int(clamping: $0) }
            guard (0...24).contains(hour) else { throw .hourOutOfRange(hour) }
            guard hour < 24 || (minute ?? 0, second ?? 0, nanoseconds) == (0, 0, 0) else {
                throw .invalidEndOfDay
            }
            if let minute, !(0...59).contains(minute) { throw .minuteOutOfRange(minute) }
            if let second, !(0...60).contains(second) { throw .secondOutOfRange(second) }
            guard (0..<1_000_000_000).contains(nanoseconds) else {
                throw .nanosecondsOutOfRange(nanoseconds)
            }
            self.hour = hour
            self.minute = minute
            self.second = second
            self.nanoseconds = nanoseconds
            self.offset = offset
        }
    }
}

extension ISO.`8601`.`1`.Time: CustomStringConvertible {

    public var description: String {
        Formatter.format(self)
    }
}

#if !hasFeature(Embedded)
    extension ISO.`8601`.`1`.Time: Codable {

        public init(from decoder: any Decoder) throws {
            self = try Parser.parse(try decoder.singleValueContainer().decode(String.self))
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(description)
        }
    }
#endif
