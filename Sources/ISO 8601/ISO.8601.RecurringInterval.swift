public import Byte
import Cursor

extension ISO.`8601` {

    public struct RecurringInterval: Sendable, Equatable, Hashable {

        public let repetitions: Int?

        public let interval: Interval

        /// Never throws: a `Cardinal` is never negative. The `throws` keeps the calls of the `Int?` form compiling.
        public init(repetitions: Cardinal?, interval: Interval) throws(Error) {
            self.repetitions = repetitions.map { Int(bitPattern: $0) }
            self.interval = interval
        }

        @available(*, deprecated, message: "rewrite: RecurringInterval.init(repetitions: Cardinal(UInt($0)), interval: $1)")
        @_disfavoredOverload
        public init(repetitions: Int?, interval: Interval) throws(Error) {
            guard (repetitions ?? 0) >= 0 else { throw .negativeRepetitions(repetitions ?? 0) }
            self.repetitions = repetitions
            self.interval = interval
        }
    }
}

extension ISO.`8601`.RecurringInterval {

    public var isUnlimited: Bool {
        repetitions == nil
    }
}

extension ISO.`8601`.RecurringInterval: CustomStringConvertible {
    public var description: String {
        Formatter.format(self)
    }
}

#if !hasFeature(Embedded)
    extension ISO.`8601`.RecurringInterval: Codable {
        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)
            self = try ISO.`8601`.RecurringInterval(string)
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(description)
        }
    }
#endif

extension ISO.`8601`.RecurringInterval {

    public init(_ string: String) throws(ISO.`8601`.RecurringInterval.Parser.Error) {
        var input = [Byte](utf8: string)[...]
        let value = try ISO.`8601`.RecurringInterval.Parser<ArraySlice<Byte>>().parse(&input)
        guard input.isEmpty else { throw .unexpectedTrailingInput }
        self = value
    }
}
