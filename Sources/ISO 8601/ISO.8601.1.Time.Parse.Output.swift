extension ISO.`8601`.`1`.Time.Parse {

    public struct Output: Sendable, Equatable {
        public let hour: Int
        public let minute: Int
        public let second: Int

        public let nanoseconds: Int

        @inlinable
        public init(
            hour: some BinaryInteger,
            minute: some BinaryInteger,
            second: some BinaryInteger,
            nanoseconds: some BinaryInteger
        ) {
            self.hour = Int(hour)
            self.minute = Int(minute)
            self.second = Int(second)
            self.nanoseconds = Int(nanoseconds)
        }
    }
}
