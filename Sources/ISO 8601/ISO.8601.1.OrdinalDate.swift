extension ISO.`8601`.`1` {

    public struct OrdinalDate: Sendable, Hashable {

        public let year: Int

        public let day: Int

        public init(year: some BinaryInteger, day: some BinaryInteger) throws(Error) {
            let year = Int(clamping: year)
            let day = Int(clamping: day)
            guard ISO.`8601`.`1`.CalendarDate.years.contains(year) else { throw .yearOutOfRange(year) }
            guard (1...Int(bitPattern: ISO.`8601`.`1`.CalendarDate.numberOfDays(inYear: year))).contains(day) else {
                throw .dayOutOfRange(day, year: year)
            }
            self.year = year
            self.day = day
        }

        public init(_ date: ISO.`8601`.`1`.CalendarDate) {
            self.year = date.year
            self.day = date.ordinalDay
        }
    }
}
