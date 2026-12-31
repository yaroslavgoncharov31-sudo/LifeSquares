import Testing
@testable import TimeCore
internal import Foundation

struct GoalTimelineTests {


    //ALL BELOW TESTS HAVE SAME YEAR (2026) AND MONTH (X, OCTOBER), ONLY IF ANOTHER YEAR IS NOT MENTIONED


    let helper = DateTesterHelper()
    let calendar: Calendar

    init() {
        calendar = helper.makeCalendar(timeZoneID: "Europe/Moscow")
    }

    @Test func goalTimeline_elapsedDays_inTheEndOfTimeline_returnCorrectDays() {
        let start = helper.makeDate(calendar: calendar)
        let end = helper.makeDate(month: 11, day: 24, calendar: calendar)
        let now = helper.makeDate(month: 11, day: 24, calendar: calendar)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timeline.elapsedDays == 40)
    }

    @Test func goalTimeline_returnsCorrectAmountOfDays() {
        let start = helper.makeDate(calendar: calendar)
        let end = helper.makeDate(year: 2027, month: 4, day: 13, calendar: calendar)
        let now = helper.makeDate(month: 11, day: 24, calendar: calendar)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timeline.totalDays == 181)
    }

    @Test(arguments: [
        (2026, 10, 14, 0),
        (2026, 10, 15, 0),
        (2026, 11, 24, 40),
        (2027, 4, 12, 179),
        (2027, 4, 13, 180),
        (2027, 4, 20, 180)
    ])
    func elapsedDays(year: Int, month: Int, day: Int, expected: Int) {
        let start = helper.makeDate(calendar: calendar)
        let end = helper.makeDate(year: 2027, month: 4, day: 12, calendar: calendar)
        let now = helper.makeDate(year: year, month: month, day: day, calendar: calendar)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)
        #expect(timeline.elapsedDays == expected)
    }

    @Test func goalTimeline_withSameData_areEqual() {
        let start = helper.makeDate(calendar: calendar)
        let end = helper.makeDate(year: 2027, month: 4, day: 13, calendar: calendar)
        let now = helper.makeDate(month: 11, day: 24, calendar: calendar)
        let timelineA = GoalTimeline(start: start, end: end, now: now, calendar: calendar)
        let timelineB = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timelineA == timelineB)
    }

    @Test func cellState_atStartDay_returnsCorrectCellState() {
        let start = helper.makeDate(calendar: calendar)
        let end = helper.makeDate(year: 2027, month: 4, day: 13, calendar: calendar)
        let timeline = GoalTimeline(start: start, end: end, now: start, calendar: calendar)

        #expect(timeline.cellState(at: 0) == .today)
    }

    @Test func cellStatePAST() {
        let start = helper.makeDate(calendar: calendar)
        let now = helper.makeDate(month: 11, day: 24, calendar: calendar)
        let end = helper.makeDate(year: 2027, month: 4, day: 13, calendar: calendar)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timeline.cellState(at: 30) == .past)
    }

    @Test func cellStateFUTURE() {
        let start = helper.makeDate(calendar: calendar)
        let now = helper.makeDate(month: 11, day: 24, calendar: calendar)
        let end = helper.makeDate(year: 2027, month: 4, day: 13, calendar: calendar)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timeline.cellState(at: 60) == .future)
    }

    @Test func cellStateALLFUTURE() {
        let start = helper.makeDate(calendar: calendar)
        let now = helper.makeDate(day: 14, calendar: calendar)
        let end = helper.makeDate(year: 2027, month: 4, day: 13, calendar: calendar)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timeline.totalDays == 181)
        for index in 0..<timeline.totalDays {
            #expect(timeline.cellState(at: index) == .future, "index \(index)")
        }
    }

    @Test func cellStateALLPAST() {
        let start = helper.makeDate(calendar: calendar)
        let now = helper.makeDate(year: 2027, month: 4, day: 14, calendar: calendar)
        let end = helper.makeDate(year: 2027, month: 4, day: 13, calendar: calendar)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timeline.totalDays == 181)
        for index in 0..<timeline.totalDays {
            #expect(timeline.cellState(at: index) == .past, "index \(index)")
        }
    }

    @Test func cellState_invalidIndices_returnNil() {
        let start = helper.makeDate(calendar: calendar)
        let now = helper.makeDate(month: 11, day: 24, calendar: calendar)
        let end = helper.makeDate(year: 2027, month: 4, day: 13, calendar: calendar)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timeline.cellState(at: -1) == nil)
    }

    @Test func lastCell_atDeadlineDay_returnsTodayState() {
        let start = helper.makeDate(calendar: calendar)
        let now = helper.makeDate(year: 2027, month: 4, day: 13, calendar: calendar)
        let end = helper.makeDate(year: 2027, month: 4, day: 13, calendar: calendar)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)
        let lastDay = timeline.totalDays - 1

        #expect(timeline.cellState(at: lastDay) == .today)
    }

    @Test func differentTimezones_returnDifferentToday() {
        let calendarP  = helper.makeCalendar(timeZoneID: "Pacific/Kiritimati")
        let start = helper.makeDate(calendar: calendar)
        let now = helper.makeDate(month: 11, day: 24, hour: 22, minute: 0, calendar: calendar)
        let end = helper.makeDate(year: 2027, month: 4, day: 13, calendar: calendar)
        let timelineM = GoalTimeline(start: start, end: end, now: now, calendar: calendar)
        let timelineP = GoalTimeline(start: start, end: end, now: now, calendar: calendarP)

        #expect(timelineM.today == helper.makeDate(month: 11, day: 24, hour: 0, minute: 0, calendar: calendar))
        #expect(timelineP.today == helper.makeDate(month: 11, day: 25, hour: 0, minute: 0, calendar: calendarP))
        #expect(timelineM.today != timelineP.today)
    }

    @Test(arguments: [
        (0, 0),
        (12, 0),
        (23, 59)
    ])
    func today_differentTime_returnsSame_elapsedDaysAndCellState(hour: Int, minutes: Int) {
        let start = helper.makeDate(calendar: calendar)
        let now = helper.makeDate(month: 11, day: 24, hour: hour, minute: minutes, calendar: calendar)
        let end = helper.makeDate(year: 2027, month: 4, day: 13, calendar: calendar)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timeline.elapsedDays == 40)
        #expect(timeline.cellState(at: 40) == .today)
    }

    @Test func totalDays_acrossSpringForward_countsCalendarDays() {
        let calendarW = helper.makeCalendar(timeZoneID: "Europe/Warsaw")
        let start = helper.makeDate(year: 2027, month: 3, day: 27, hour: 0, minute: 0, calendar: calendarW)
        let end = helper.makeDate(year: 2027, month: 3, day: 29, hour: 0, minute: 0, calendar: calendarW)
        let now = helper.makeDate(year: 2027, month: 3, day: 28, hour: 12, minute: 0, calendar: calendarW)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendarW)

        #expect(timeline.totalDays == 3)
        #expect(timeline.elapsedDays == 1)
        #expect(timeline.cellState(at: 1) == .today)
        #expect(timeline.cellState(at: 2) == .future)
    }

    @Test func totalDays_acrossFallBack_countsCalendarDays() {
        let calendarW = helper.makeCalendar(timeZoneID: "Europe/Warsaw")
        let start = helper.makeDate(day: 24, hour: 0, minute: 0, calendar: calendarW)
        let end = helper.makeDate(day: 26, hour: 0, minute: 0, calendar: calendarW)
        let now = helper.makeDate(day: 25, hour: 12, minute: 0, calendar: calendarW)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendarW)

        #expect(timeline.totalDays == 3)
        #expect(timeline.elapsedDays == 1)
        #expect(timeline.cellState(at: 1) == .today)
        #expect(timeline.cellState(at: 2) == .future)
    }

    @Test func daysUntilStart_returnsCorrectValues() {
        let start = helper.makeDate(day: 15, calendar: calendar)
        let end = helper.makeDate(day: 25, calendar: calendar)
        var now = helper.makeDate(day: 10, calendar: calendar)
        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timeline.daysUntilStart == 5)

        now = helper.makeDate(day: 16, calendar: calendar)
        let timeline1 = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timeline1.daysUntilStart == nil)
    }
    struct Case: Sendable, CustomTestStringConvertible {
        let name: String
        let totalDays: Int
        let offset: Int
        var size = 30
        var before = 9
        var step = 1
        let expected: Range<Int>
        var testDescription: String { name }
    }

    static let cases: [Case] = [
        Case(name: "middle", totalDays: 100, offset: 50,  expected: 41..<71),
        Case(name: "goal start", totalDays: 100, offset: 3,   expected: 0..<30),
        Case(name: "start border", totalDays: 100, offset: 9,   expected: 0..<30),
        Case(name: "right after border", totalDays: 100, offset: 10,  expected: 1..<31),
        Case(name: "end border", totalDays: 100, offset: 79,  expected: 70..<100),
        Case(name: "after end border", totalDays: 100, offset: 80,  expected: 70..<100),
        Case(name: "goal end", totalDays: 100, offset: 95,  expected: 70..<100),
        Case(name: "before start", totalDays: 100, offset: -5,  expected: 0..<30),
        Case(name: "after end", totalDays: 100, offset: 120, expected: 70..<100),
        Case(name: "as window size", totalDays: 30,  offset: 15,  expected: 0..<30),
        Case(name: "day longer than window", totalDays: 31,  offset: 15,  expected: 1..<31),
        Case(name: "shorter than window", totalDays: 10,  offset: 4,   expected: 0..<10),
        Case(name: "zero duration", totalDays: 0,   offset: 0,   expected: 0..<0),
        Case(name: "other parameters", totalDays: 20,  offset: 10,  size: 5, before: 2, expected: 8..<13),
    ]

    @Test(arguments: cases)
    func visibleRange(_ c: Case) {
        let start = helper.makeDate(calendar: calendar)
        let end = calendar.date(byAdding: .day, value: c.totalDays - 1, to: start)!
        let now = calendar.date(byAdding: .day, value: c.offset, to: start)!

        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timeline.visibleRange(size: c.size, daysBeforeToday: c.before) == c.expected)
    }

    static let casesForStep: [Case] = [
        Case(name: "1/4 passed", totalDays: 200, offset: 50, size: 84, step: 14, expected: 28..<112),
        Case(name: "one day before end", totalDays: 100, offset: 99, size: 84, step: 14,  expected: 28..<100),
        Case(name: "totalDays less then size", totalDays: 61, offset: 16, size: 84, step: 14, expected: 0..<61),
    ]

    @Test(arguments: casesForStep)
    func visibleRange_returnsCorrectValues(_ c: Case) {
        let start = helper.makeDate(calendar: calendar)
        let end = calendar.date(byAdding: .day, value: c.totalDays - 1, to: start)!
        let now = calendar.date(byAdding: .day, value: c.offset, to: start)!

        let timeline = GoalTimeline(start: start, end: end, now: now, calendar: calendar)

        #expect(timeline.visibleRange(size: c.size, daysBeforeToday: c.before, step: c.step) == c.expected)
    }
}
