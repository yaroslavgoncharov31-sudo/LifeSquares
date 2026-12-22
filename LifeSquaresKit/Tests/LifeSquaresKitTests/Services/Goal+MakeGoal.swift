internal import Foundation
internal import TimeCore
internal import LifeSquaresKit

extension Goal {
    static func fixture(start: Date, end: Date, title: String = "TestTitle", color: GoalColor = .slate, offWeekdays: OffWeekdays = [.saturday, .sunday], includesHolidays: Bool = false, calendar: Calendar = DateTesterHelper().makeCalendar(timeZoneID: "Europe/Warsaw")) -> Goal {
        return Goal(title: title, startDay: start, endDay: end, color: color, offWeekdays: offWeekdays, includesHolidays: includesHolidays, calendar: calendar)
    }
}
