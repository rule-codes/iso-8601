#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_8601
    import Testing

    extension Allocations {
        @Test
        func `ISO.8601.DateTime.init(_:) copies the text into one byte buffer`() {
            Self.record("ISO.`8601`.DateTime.init(_:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(ISO.`8601`.DateTime.Parser.Error) in try ISO.`8601`.DateTime("2024-01-15T10:30:00Z") }
                )
            }
        }

        @Test
        func `ISO.8601.Duration.init(_:) copies the text into one byte buffer`() {
            Self.record("ISO.`8601`.Duration.init(_:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(ISO.`8601`.Duration.Parser.Error) in try ISO.`8601`.Duration("P1Y2M3DT4H5M6S") }
                )
            }
        }

        @Test
        func `ISO.8601.Interval.init(_:) copies the text into one byte buffer`() {
            Self.record("ISO.`8601`.Interval.init(_:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(ISO.`8601`.Interval.Parser.Error) in
                        try ISO.`8601`.Interval("2024-01-15T10:30:00Z/P1D")
                    }
                )
            }
        }

        @Test
        func `ISO.8601.RecurringInterval.init(_:) copies the text into one byte buffer`() {
            Self.record("ISO.`8601`.RecurringInterval.init(_:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(ISO.`8601`.RecurringInterval.Parser.Error) in
                        try ISO.`8601`.RecurringInterval("R5/2024-01-15T10:30:00Z/P1D")
                    }
                )
            }
        }

        @Test
        func `ISO.8601.Time.Parser.parse(_:) copies the text into one byte buffer`() {
            Self.record("ISO.`8601`.Time.Parser.parse(_:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(ISO.`8601`.Time.Parser.Error) in try ISO.`8601`.Time.Parser.parse("10:30:00Z") }
                )
            }
        }
    }
#endif
