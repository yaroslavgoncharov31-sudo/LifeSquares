import Testing
@testable internal import LifeSquaresKit
internal import Foundation

struct Holiday_Day_Tests {
    

    //ALL BELOW TESTS HAVE SAME YEAR (2026) AND MONTH (X, OCTOBER), ONLY IF ANOTHER YEAR IS NOT MENTIONED



    let helper = DateTesterHelper()
    let calendar: Calendar

    init() {
        calendar = helper.makeCalendar(timeZoneID: "Europe/Warsaw")
    }

    @Test func day_converts_toDate_properly() async throws {
        let day: Day = Day(year: 2026, month: 10, date: 15)
        let result = day.toDate(calendar: calendar)

        #expect(result == helper.makeDate(year: 2026, month: 10, day: 15, hour: 0, minute: 0, calendar: calendar))
    }

}
