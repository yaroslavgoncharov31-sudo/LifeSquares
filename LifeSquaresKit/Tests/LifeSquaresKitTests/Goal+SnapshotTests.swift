import Testing
@testable internal import LifeSquaresKit
import SwiftData
internal import Foundation
internal import TimeCore

@MainActor
struct Goal_SnapshotTests {


    //ALL BELOW TESTS HAVE SAME YEAR (2026) AND MONTH (X, OCTOBER), ONLY IF ANOTHER YEAR IS NOT MENTIONED


    let helper = DateTesterHelper()
    let container: ModelContainer
    let context: ModelContext
    let calendar: Calendar

    init() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: Goal.self, Milestone.self, configurations: config)
        context = container.mainContext
        calendar = helper.makeCalendar(timeZoneID: "Europe/Warsaw")
    }

    @Test func goalSnapshot_fromContext_returnsCorrectData() throws {
        let start = helper.makeDate(day: 12, calendar: calendar)
        let end = helper.makeDate(day: 25, calendar: calendar)
        let now = helper.makeDate(day: 19, calendar: calendar)
        let m1 = Milestone(title: "Test1", targetDay: helper.makeDate(day: 15, calendar: calendar))
        let m2 = Milestone(title: "Test2", targetDay: helper.makeDate(day: 16, calendar: calendar))
        let m3 = Milestone(title: "Test3", targetDay: helper.makeDate(day: 17, calendar: calendar))
        let m4 = Milestone(title: "Test4", targetDay: helper.makeDate(day: 18, calendar: calendar))
        let goal = Goal.fixture(start: start, end: end, calendar: calendar)
        m1.status = .closed
        m2.status = .closed
        let context = ModelContext(container)
        context.insert(goal)
        for m in [m1, m2, m3, m4] {
            context.insert(m)
            m.goal = goal
        }
        try context.save()

        let fresh = ModelContext(container)
        let goalF = try #require(try fresh.fetch(FetchDescriptor<Goal>()).first)
        let snapshot = goalF.snapshot(now: now, calendar: calendar, holidays: [])

        #expect(goalF.milestones?.count == 4)
        #expect(snapshot.timeline.totalDays == 14)
        #expect(snapshot.timeline.elapsedDays == 7)
        #expect(snapshot.availability.totalAvailable == 10)
        #expect(snapshot.availability.elapsedAvailable == 5)
        #expect(snapshot.availability.remainingAvailable == 5)
        #expect(snapshot.progress.total == 4)
        #expect(snapshot.progress.closed == 2)
        #expect(snapshot.progress.fraction == 0.5)
        #expect(snapshot.forecast == .projected(workingDaysNeeded: 5))
    }

    @Test func goalSnapshot_goalWithoutMilestones_returnsCorrectForecast() throws {
        let start = helper.makeDate(day: 12, calendar: calendar)
        let end = helper.makeDate(day: 25, calendar: calendar)
        let now = helper.makeDate(day: 19, calendar: calendar)
        let goal = Goal.fixture(start: start, end: end, calendar: calendar)

        let snapshot = goal.snapshot(now: now, calendar: calendar, holidays: [])
        #expect(snapshot.progress.total == 0)
        #expect(snapshot.progress.closed == 0)
        #expect(snapshot.progress.fraction == nil)
        #expect(snapshot.forecast == .notEnoughData)
    }

    @Test func goalSnapshot_differentNowMoment_returnsDifferentElapsedDaysValues() throws {
        let start = helper.makeDate(day: 12, calendar: calendar)
        let end = helper.makeDate(day: 25, calendar: calendar)
        let now19 = helper.makeDate(day: 19, calendar: calendar)
        let now20 = helper.makeDate(day: 20, calendar: calendar)
        let goal = Goal.fixture(start: start, end: end, calendar: calendar)

        let snapshot19 = goal.snapshot(now: now19, calendar: calendar, holidays: [])
        let snapshot20 = goal.snapshot(now: now20, calendar: calendar, holidays: [])

        #expect(snapshot19.timeline.elapsedDays == 7)
        #expect(snapshot19.availability.elapsedAvailable == 5)
        #expect(snapshot19.availability.remainingAvailable == 5)
        #expect(snapshot20.timeline.elapsedDays == 8)
        #expect(snapshot20.availability.elapsedAvailable == 6)
        #expect(snapshot20.availability.remainingAvailable == 4)
    }

    @Test func goalSnapshot_goalSnapshotMethodMadeSnapshot_isEqualTo_handMadeSnapshot() {
        let start = helper.makeDate(day: 12, calendar: calendar)
        let end = helper.makeDate(day: 25, calendar: calendar)
        let now = helper.makeDate(day: 19, calendar: calendar)
        let goal = Goal.fixture(start: start, end: end, calendar: calendar)

        let snapshot = goal.snapshot(now: now, calendar: calendar, holidays: [])

        #expect(snapshot == GoalSnapshot(start: start, end: end, now: now, calendar: calendar, offWeekdays: [.saturday, .sunday], offDays: [], milestones: []))
    }

    @Test(arguments:[
            (13, true, 13),
            (13, false, 14),
            (26, true, 14),
    ])
    func goalSnapshot_includesHolidaysParameter_returnsCorrect_amountOfDays(holidayDate: Int, includesHolidays: Bool, totalAvailable: Int) {
        let start = helper.makeDate(day: 12, calendar: calendar)
        let end = helper.makeDate(day: 25, calendar: calendar)
        let now = helper.makeDate(day: 19, calendar: calendar)
        let goal = Goal.fixture(start: start, end: end, offWeekdays: [], includesHolidays: includesHolidays)

        let holiday1 = Holiday(day: Day(year: 2026, month: 10, date: holidayDate), name: "SomeHoliday1")

        let snapshot = goal.snapshot(now: now, calendar: calendar, holidays: [holiday1])

        #expect(snapshot.availability.totalAvailable == totalAvailable)
    }

    @Test func goalSnapshot_includesHolidaysParameter_in_NewYork_returnsCorrect_holidayDate() {
        let calendarNY = helper.makeCalendar(timeZoneID: "America/New_York")
        let start = helper.makeDate(day: 12, calendar: calendarNY)
        let end = helper.makeDate(day: 25, calendar: calendarNY)
        let now = helper.makeDate(day: 19, calendar: calendarNY)
        let goal = Goal.fixture(start: start, end: end, offWeekdays: [], includesHolidays: true, calendar: calendarNY)

        let holiday1 = Holiday(day: Day(year: 2026, month: 10, date: 13), name: "SomeHoliday1")

        let snapshot = goal.snapshot(now: now, calendar: calendarNY, holidays: [holiday1])

        #expect(snapshot.availability.isAvailable(at: 1) == false)
        #expect(snapshot.availability.isAvailable(at: 2) == true)
    }

}
