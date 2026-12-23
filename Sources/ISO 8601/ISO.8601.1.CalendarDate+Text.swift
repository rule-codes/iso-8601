extension ISO.`8601`.`1`.CalendarDate {

    public init?(extended text: some StringProtocol) {
        var bytes = text.utf8.makeIterator()
        guard let year = Self.number(4, from: &bytes), bytes.next() == 0x2D,
            let month = Self.number(2, from: &bytes), bytes.next() == 0x2D,
            let day = Self.number(2, from: &bytes), bytes.next() == nil
        else { return nil }
        do throws(Error) {
            try self.init(year: year, month: month, day: day)
        } catch {
            return nil
        }
    }

    public init?(basic text: some StringProtocol) {
        var bytes = text.utf8.makeIterator()
        guard let year = Self.number(4, from: &bytes), let month = Self.number(2, from: &bytes),
            let day = Self.number(2, from: &bytes), bytes.next() == nil
        else { return nil }
        do throws(Error) {
            try self.init(year: year, month: month, day: day)
        } catch {
            return nil
        }
    }

    public var extended: String {
        Self.digits(year, 4) + "-" + Self.digits(month, 2) + "-" + Self.digits(day, 2)
    }

    public var basic: String {
        Self.digits(year, 4) + Self.digits(month, 2) + Self.digits(day, 2)
    }

    static func number(_ digits: Int, from bytes: inout some IteratorProtocol<UInt8>) -> Int? {
        var value = 0
        for _ in 0..<digits {
            guard let byte = bytes.next(), (0x30...0x39).contains(byte) else { return nil }
            value = value * 10 + Int(byte - 0x30)
        }
        return value
    }

    static func digits(_ value: Int, _ count: Int) -> String {
        let text = String(value)
        return String(repeating: "0", count: max(0, count - text.count)) + text
    }
}

extension ISO.`8601`.`1`.CalendarDate: CustomStringConvertible {

    public var description: String { extended }
}

#if !hasFeature(Embedded)
    extension ISO.`8601`.`1`.CalendarDate: Codable {

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let text = try container.decode(String.self)
            guard let date = Self(extended: text) else {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "not a YYYY-MM-DD date: \(text)")
            }
            self = date
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(extended)
        }
    }
#endif
