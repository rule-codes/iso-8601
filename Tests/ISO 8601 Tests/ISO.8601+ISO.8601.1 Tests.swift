import ISO_8601
import Testing

@Suite
struct `ISO.8601+ISO.8601.1 Tests` {

    @Test
    func `the old path names the type of part 1`() {
        #expect(ISO.`8601`.CalendarDate.self == ISO.`8601`.`1`.CalendarDate.self)
        #expect(ISO.`8601`.DateTime.self == ISO.`8601`.`1`.DateTime.self)
        #expect(ISO.`8601`.Duration.self == ISO.`8601`.`1`.Duration.self)
        #expect(ISO.`8601`.Timezone.Offset.self == ISO.`8601`.`1`.Timezone.Offset.self)
    }
}
