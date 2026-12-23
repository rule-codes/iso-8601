extension ISO.`8601`.`1` {

    public enum Weekday: Int, Sendable, Hashable, CaseIterable {
        case sunday = 0
        case monday = 1
        case tuesday = 2
        case wednesday = 3
        case thursday = 4
        case friday = 5
        case saturday = 6
    }
}

extension ISO.`8601`.`1`.Weekday {

    public init?(isoNumber: some BinaryInteger) {
        guard let isoNumber = Int(exactly: isoNumber), (1...7).contains(isoNumber) else { return nil }
        self = Self.allCases[isoNumber % 7]
    }

    public init?(gregorianNumber: some BinaryInteger) {
        guard let gregorianNumber = Int(exactly: gregorianNumber) else { return nil }
        self.init(rawValue: gregorianNumber)
    }

    init(daysSinceUnixEpoch days: Int) {
        self = Self.allCases[((days % 7) + 7 + 4) % 7]
    }

    public var isoNumber: Int {
        (rawValue + 6) % 7 + 1
    }

    public var gregorianNumber: Int {
        rawValue
    }
}

#if !hasFeature(Embedded)
    extension ISO.`8601`.`1`.Weekday: Codable {}
#endif
