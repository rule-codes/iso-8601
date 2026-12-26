import ISO_8601
import Testing

@Suite
struct `ISO.8601 Tests` {
    @Test
    func `the family's namespace is named by its number`() {
        #expect("\(ISO.`8601`.self)" == "`8601`")
    }
}
