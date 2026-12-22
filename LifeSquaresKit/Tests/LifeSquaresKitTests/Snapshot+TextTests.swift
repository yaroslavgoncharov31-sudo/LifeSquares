internal import TimeCore
import Testing
internal import LifeSquaresKit
internal import Foundation

struct Snapshot_TextTests {
    

    //ALL BELOW TESTS HAVE SAME YEAR (2026) AND MONTH (X, OCTOBER), ONLY IF ANOTHER YEAR IS NOT MENTIONED



    let helper = DateTesterHelper()
    let calendar: Calendar

    init() {
        calendar = helper.makeCalendar(timeZoneID: "Europe/Warsaw")
    }

    @Test(arguments: [
        (1, "Starting in 3 days"),
        (4, "0/14"),
        (5, "1/14"),
        (17, "13/14"),
        (19, "14/14"),
    ])
    func snapshot_passedDays_returnsCorrectText(day: Int, result: String) async throws {
        let now = helper.makeDate(day: day, calendar: calendar)
        let start = helper.makeDate(day: 4, calendar: calendar)
        let end = helper.makeDate(day: 17, calendar: calendar)
        let snapshot = GoalSnapshot(start: start, end: end, now: now, calendar: calendar, offWeekdays: [], offDays: [], milestones: [])

        #expect(snapshot.dayText == result)
    }

}
