public import Byte
import Cursor

extension ISO.`8601`.`1` {

    public struct RecurringInterval: Sendable, Equatable, Hashable {

        public let repetitions: Int?

        public let interval: Interval

        public init(repetitions: Cardinal?, interval: Interval) {
            self.repetitions = repetitions.map { Int(bitPattern: $0) }
            self.interval = interval
        }
    }
}

extension ISO.`8601`.`1`.RecurringInterval {

    public var isUnlimited: Bool {
        repetitions == nil
    }
}

extension ISO.`8601`.`1`.RecurringInterval: CustomStringConvertible {
    public var description: String {
        Formatter.format(self)
    }
}

#if !hasFeature(Embedded)
    extension ISO.`8601`.`1`.RecurringInterval: Codable {
        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)
            self = try ISO.`8601`.`1`.RecurringInterval(string)
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(description)
        }
    }
#endif

extension ISO.`8601`.`1`.RecurringInterval {

    public init(_ string: String) throws(ISO.`8601`.`1`.RecurringInterval.Parser.Error) {
        var input = ISO.`8601`.`1`.Text(string)
        let value = try ISO.`8601`.`1`.RecurringInterval.Parser<ISO.`8601`.`1`.Text>().parse(&input)
        guard input.isEmpty else { throw .unexpectedTrailingInput }
        self = value
    }
}
