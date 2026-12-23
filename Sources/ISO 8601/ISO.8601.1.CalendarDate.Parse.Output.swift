extension ISO.`8601`.`1`.CalendarDate.Parse {

    public struct Output: Sendable, Equatable {
        public let year: Int
        public let month: Int
        public let day: Int

        @inlinable
        public init(year: some BinaryInteger, month: some BinaryInteger, day: some BinaryInteger) {
            self.year = Int(year)
            self.month = Int(month)
            self.day = Int(day)
        }
    }
}
