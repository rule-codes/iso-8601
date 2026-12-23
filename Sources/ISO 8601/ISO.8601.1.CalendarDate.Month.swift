extension ISO.`8601`.`1`.CalendarDate {

    public struct Month: Sendable, Hashable {

        public let year: Int

        public let month: Int

        public init(year: some BinaryInteger, month: some BinaryInteger) throws(ISO.`8601`.`1`.CalendarDate.Error) {
            let year = Int(clamping: year)
            let month = Int(clamping: month)
            guard ISO.`8601`.`1`.CalendarDate.years.contains(year) else { throw .yearOutOfRange(year) }
            guard (1...12).contains(month) else { throw .monthOutOfRange(month) }
            self.year = year
            self.month = month
        }

        public init(_ date: ISO.`8601`.`1`.CalendarDate) {
            self.year = date.year
            self.month = date.month
        }
    }
}

extension ISO.`8601`.`1`.CalendarDate.Month {

    public init?(extended text: some StringProtocol) {
        var bytes = text.utf8.makeIterator()
        guard let year = ISO.`8601`.`1`.CalendarDate.number(4, from: &bytes), bytes.next() == 0x2D,
            let month = ISO.`8601`.`1`.CalendarDate.number(2, from: &bytes), bytes.next() == nil
        else { return nil }
        do throws(ISO.`8601`.`1`.CalendarDate.Error) {
            try self.init(year: year, month: month)
        } catch {
            return nil
        }
    }

    public var extended: String {
        ISO.`8601`.`1`.CalendarDate.digits(year, 4) + "-" + ISO.`8601`.`1`.CalendarDate.digits(month, 2)
    }

    public var numberOfDays: Int {
        Int(bitPattern: ISO.`8601`.`1`.CalendarDate.numberOfDays(inMonth: month, year: year))
    }
}

extension ISO.`8601`.`1`.CalendarDate.Month: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.year, lhs.month) < (rhs.year, rhs.month)
    }
}

extension ISO.`8601`.`1`.CalendarDate.Month: CustomStringConvertible {

    public var description: String { extended }
}

#if !hasFeature(Embedded)
    extension ISO.`8601`.`1`.CalendarDate.Month: Codable {

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let text = try container.decode(String.self)
            guard let month = Self(extended: text) else {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "not a YYYY-MM month: \(text)")
            }
            self = month
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(extended)
        }
    }
#endif
