import Testing
internal import LifeSquaresKit
import SwiftData
internal import Foundation
internal import TimeCore

@MainActor
struct MilestoneTests {

    //ALL BELOW TESTS HAVE SAME YEAR (2026) AND MONTH (X, OCTOBER), ONLY IF ANOTHER YEAR IS NOT MENTIONED


    let helper = DateTesterHelper()
    let container: ModelContainer
    let context: ModelContext
    let calendar: Calendar

    init() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: Goal.self, Milestone.self, configurations: config)
        context = container.mainContext
        calendar = helper.makeCalendar(timeZoneID: "Europe/Moscow")
    }

    @Test func milestone_timeNormalization_worksCorrectly() {
        let targetDay = helper.makeDate(hour: 10, minute: 30, calendar: calendar)
        let m = Milestone(title: "TestTitle", targetDay: targetDay, calendar: calendar)

        #expect(m.targetDay == helper.makeDate(hour: 0, minute: 0, calendar: calendar))
    }

    @Test func milestone_withAnotherTimeZone_returnsDifferentTime() {
        let calendarA = helper.makeCalendar(timeZoneID: "America/New_York")
        let targetDay = helper.makeDate(day: 15, hour: 2, minute: 0, calendar: calendar)

        let mM = Milestone(title: "TestM", targetDay: targetDay, calendar: calendar)
        let mA = Milestone(title: "TestA", targetDay: targetDay, calendar: calendarA)

        #expect(mM.targetDay == helper.makeDate(day: 15, hour: 0, minute: 0, calendar: calendar))
        #expect(mA.targetDay == helper.makeDate(day: 14, hour: 0, minute: 0, calendar: calendarA))
        #expect(mM.targetDay != mA.targetDay)
    }

    @Test func milestone_closedAtProperty_nilByDefault() {
        let target = helper.makeDate(calendar: calendar)
        let m = Milestone(title: "Test", targetDay: target, calendar: calendar)

        #expect(m.closedAt == nil)
    }

    @Test func milestone_closedAt_closesProperly() {
        let target = helper.makeDate(day: 15, calendar: calendar)
        let m = Milestone(title: "Test", targetDay: target, closedAt: target, calendar: calendar)
        #expect(m.closedAt == helper.makeDate(day: 15, calendar: calendar))

        m.closedAt = helper.makeDate(day: 14, calendar: calendar)
        #expect(m.closedAt == helper.makeDate(day: 14, calendar: calendar))

        m.closedAt = nil
        #expect(m.closedAt == nil)
    }

    @Test func insert_fetchReturnsValidFields() throws {
        let target = helper.makeDate(hour: 10, minute: 30, calendar: calendar)
        let m = Milestone(title: "Test", targetDay: target, closedAt: target, calendar: calendar)
        context.insert(m)
        try context.save()

        let read = ModelContext(container)
        let fetched = try read.fetch(FetchDescriptor<Milestone>())

        let first = try #require(fetched.first)
        #expect(first.title == "Test")
        #expect(first.targetDay == helper.makeDate(hour: 0, minute: 0, calendar: calendar))
        #expect(first.closedAt == helper.makeDate(hour: 10, minute: 30, calendar: calendar))
    }
}
