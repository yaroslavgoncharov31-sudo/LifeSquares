import Testing
internal import LifeSquaresKit
import SwiftData
internal import Foundation
internal import TimeCore

@MainActor
struct GoalModelTests {


    //ALL BELOW TESTS HAVE SAME YEAR (2026) AND MONTH (X, OCTOBER), ONLY IF ANOTHER YEAR IS NOT MENTIONED


    let helper = DateTesterHelper()
    let calendar: Calendar

    init() {
        calendar = helper.makeCalendar(timeZoneID: "Europe/Warsaw")
    }

    @Test(arguments: GoalColor.allCases)
    func goalColor_allCases(color: GoalColor) throws {

        let goal = Goal.fixture(start: helper.makeDate(day: 12, calendar: calendar), end: helper.makeDate(day: 25, calendar: calendar), offWeekdays: [], calendar: calendar)
        goal.color = color

        #expect(goal.color == color)
        #expect(goal.colorRaw == color.rawValue)
    }

    @Test func offWeekdays_overwrite_replacesBits() throws {

        let goal = Goal.fixture(start: helper.makeDate(day: 12, calendar: calendar), end: helper.makeDate(day: 25, calendar: calendar), offWeekdays: [.saturday, .sunday], calendar: calendar)
        #expect(goal.offWeekdaysRaw == 65)

        goal.offWeekdays = [.monday]
        #expect(goal.offWeekdaysRaw == 2)

        goal.offWeekdays = []
        #expect(goal.offWeekdaysRaw == 0)

        goal.offWeekdaysRaw = 65
        #expect(goal.offWeekdays == [.saturday, .sunday])

        goal.offWeekdaysRaw = 2
        #expect(goal.offWeekdays == [.monday])

        goal.offWeekdaysRaw = 0
        #expect(goal.offWeekdays == [])
    }

}
