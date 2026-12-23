extension ISO.`8601`.`1`.Timezone.Offset.Parse {

    public struct Output: Sendable, Equatable {

        public let totalSeconds: Int

        @inlinable
        public init(totalSeconds: some BinaryInteger) {
            self.totalSeconds = Int(totalSeconds)
        }
    }
}
