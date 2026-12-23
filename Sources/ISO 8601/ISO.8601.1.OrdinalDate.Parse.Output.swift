extension ISO.`8601`.`1`.OrdinalDate.Parse {

    public struct Output: Sendable, Equatable {
        public let year: Int

        public let day: Int

        @inlinable
        public init(year: some BinaryInteger, day: some BinaryInteger) {
            self.year = Int(year)
            self.day = Int(day)
        }
    }
}
