#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_8601
    import Testing

    extension Allocations {
        @Test
        func `ISO.8601.1.CalendarDate and its Month read their text in place`() {
            Self.record("ISO.`8601`.`1`.CalendarDate.init(extended:)", expected: 0) {
                Benchmark.consume(ISO.`8601`.`1`.CalendarDate(extended: "2024-01-15"))
            }
            Self.record("ISO.`8601`.`1`.CalendarDate.init(basic:)", expected: 0) {
                Benchmark.consume(ISO.`8601`.`1`.CalendarDate(basic: "20240115"))
            }
            Self.record("ISO.`8601`.`1`.CalendarDate.Month.init(extended:)", expected: 0) {
                Benchmark.consume(ISO.`8601`.`1`.CalendarDate.Month(extended: "2024-01"))
            }
        }

        @Test
        func `ISO.8601.1.DateTime.init(_:) reads the text in place`() {
            Self.record("ISO.`8601`.`1`.DateTime.init(_:)", expected: 0) {
                Benchmark.consume(
                    Result { () throws(ISO.`8601`.`1`.DateTime.Parser.Error) in try ISO.`8601`.`1`.DateTime("2024-01-15T10:30:00Z") }
                )
            }
        }

        @Test
        func `ISO.8601.1.Duration.init(_:) reads the text in place`() {
            Self.record("ISO.`8601`.`1`.Duration.init(_: String)", expected: 0) {
                Benchmark.consume(
                    Result { () throws(ISO.`8601`.`1`.Duration.Parser.Error) in try ISO.`8601`.`1`.Duration("P1Y2M3DT4H5M6S") }
                )
            }
        }

        @Test
        func `ISO.8601.1.Interval.init(_:) reads the text in place`() {
            Self.record("ISO.`8601`.`1`.Interval.init(_:)", expected: 0) {
                Benchmark.consume(
                    Result { () throws(ISO.`8601`.`1`.Interval.Parser.Error) in
                        try ISO.`8601`.`1`.Interval("2024-01-15T10:30:00Z/P1D")
                    }
                )
            }
        }

        @Test
        func `ISO.8601.1.RecurringInterval.init(_:) reads the text in place`() {
            Self.record("ISO.`8601`.`1`.RecurringInterval.init(_:)", expected: 0) {
                Benchmark.consume(
                    Result { () throws(ISO.`8601`.`1`.RecurringInterval.Parser.Error) in
                        try ISO.`8601`.`1`.RecurringInterval("R5/2024-01-15T10:30:00Z/P1D")
                    }
                )
            }
        }

        @Test
        func `ISO.8601.1.Time.Parser.parse(_:) reads the text in place`() {
            Self.record("ISO.`8601`.`1`.Time.Parser.parse(_:)", expected: 0) {
                Benchmark.consume(
                    Result { () throws(ISO.`8601`.`1`.Time.Parser.Error) in try ISO.`8601`.`1`.Time.Parser.parse("10:30:00Z") }
                )
            }
        }
    }
#endif
