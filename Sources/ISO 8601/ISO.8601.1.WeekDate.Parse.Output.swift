extension ISO.`8601`.`1`.WeekDate.Parse {

    public struct Output: Sendable, Equatable {

        public let weekYear: Int

        public let week: Int

        public let weekday: Int

        @inlinable
        public init(weekYear: some BinaryInteger, week: some BinaryInteger, weekday: some BinaryInteger) {
            self.weekYear = Int(weekYear)
            self.week = Int(week)
            self.weekday = Int(weekday)
        }
    }
}
