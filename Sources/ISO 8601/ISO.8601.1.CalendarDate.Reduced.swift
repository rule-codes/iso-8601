extension ISO.`8601`.`1`.CalendarDate {

    public struct Reduced: Sendable, Hashable {

        public let year: Int

        public let month: Int?

        public let day: Int?

        private init(unchecked parts: (year: Int, month: Int?, day: Int?)) {
            self.year = parts.year
            self.month = parts.month
            self.day = parts.day
        }

        public init(
            year: some BinaryInteger,
            month: (some BinaryInteger)? = Int?.none,
            day: (some BinaryInteger)? = Int?.none
        ) throws(ISO.`8601`.`1`.CalendarDate.Error) {
            let year = Int(clamping: year)
            let month = month.map { Int(clamping: $0) }
            let day = day.map { Int(clamping: $0) }
            guard let month else {
                guard ISO.`8601`.`1`.CalendarDate.years.contains(year) else { throw .yearOutOfRange(year) }
                if let day { throw .dayOutOfRange(day, month: 0, year: year) }
                self.init(unchecked: (year, nil, nil))
                return
            }
            guard let day else {
                self.init(try Month(year: year, month: month))
                return
            }
            self.init(try ISO.`8601`.`1`.CalendarDate(year: year, month: month, day: day))
        }

        public init(_ date: ISO.`8601`.`1`.CalendarDate) {
            self.init(unchecked: (date.year, date.month, date.day))
        }

        public init(_ month: Month) {
            self.init(unchecked: (month.year, month.month, nil))
        }
    }
}

extension ISO.`8601`.`1`.CalendarDate.Reduced {

    public var precision: Precision {
        if day != nil { return .day }
        if month != nil { return .month }
        return .year
    }

    public var date: ISO.`8601`.`1`.CalendarDate? {
        guard let month, let day else { return nil }
        return ISO.`8601`.`1`.CalendarDate(unchecked: (year, month, day))
    }
}

extension ISO.`8601`.`1`.CalendarDate.Reduced {

    public init?(extended text: some StringProtocol) {
        if let date = ISO.`8601`.`1`.CalendarDate(extended: text) {
            self.init(date)
        } else if let month = ISO.`8601`.`1`.CalendarDate.Month(extended: text) {
            self.init(month)
        } else if text.utf8.count == 4, text.utf8.allSatisfy({ (0x30...0x39).contains($0) }), let year = Int(text) {
            self.init(unchecked: (year, nil, nil))
        } else {
            return nil
        }
    }

    public var extended: String {
        var text = ISO.`8601`.`1`.CalendarDate.digits(year, 4)
        if let month { text += "-" + ISO.`8601`.`1`.CalendarDate.digits(month, 2) }
        if let day { text += "-" + ISO.`8601`.`1`.CalendarDate.digits(day, 2) }
        return text
    }
}

extension ISO.`8601`.`1`.CalendarDate.Reduced: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.year, lhs.month ?? 0, lhs.day ?? 0) < (rhs.year, rhs.month ?? 0, rhs.day ?? 0)
    }
}

extension ISO.`8601`.`1`.CalendarDate.Reduced: CustomStringConvertible {

    public var description: String { extended }
}

#if !hasFeature(Embedded)
    extension ISO.`8601`.`1`.CalendarDate.Reduced: Codable {

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let text = try container.decode(String.self)
            guard let reduced = Self(extended: text) else {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "not an ISO 8601 calendar date: \(text)")
            }
            self = reduced
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(extended)
        }
    }
#endif

#if !hasFeature(Embedded)
    extension ISO.`8601`.`1`.CalendarDate.Reduced.Precision: Codable {}
#endif
