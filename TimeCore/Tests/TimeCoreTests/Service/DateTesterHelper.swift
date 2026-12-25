internal import Foundation

struct DateTesterHelper {

    func makeDate(year: Int = 2026, month: Int = 10, day: Int = 15, hour: Int = 10, minute: Int = 30, calendar: Calendar) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        let date = calendar.date(from: components)
        return date ?? Date()
    }
    func makeCalendar(timeZoneID: String) -> Calendar  {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timeZoneID)!
        return calendar
    }
<<<<<<< HEAD
    func makeStart() -> Date {
        let calendar = makeCalendar(timeZoneID: "Europe/Moscow")
        let start = makeDate(year: 2026, month: 10, day: 15, hour: 10, minute: 30, calendar: calendar)
        return start
    }
    func makeNow() -> Date {
        let calendar = makeCalendar(timeZoneID: "Europe/Moscow")
        let start = makeDate(year: 2026, month: 11, day: 24, hour: 10, minute: 30, calendar: calendar)
        return start
    }
=======
>>>>>>> origin/develop
}
