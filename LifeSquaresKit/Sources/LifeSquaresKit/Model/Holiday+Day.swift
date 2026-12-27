import Foundation

public struct Holiday: Codable, Sendable, Hashable {
    public let day: Day
    public let name: String
}

public struct Day: Codable, Hashable, Sendable {
    public let year: Int
    public let month: Int
    public let date: Int

    public func toDate(calendar: Calendar) -> Date? {
        let components = DateComponents(year: self.year, month: self.month, day: self.date)
        return calendar.date(from: components)
    }
}

public extension [Holiday] {
    func offDays(calendar: Calendar) -> [Date] {
        compactMap { $0.day.toDate(calendar: calendar) }
    }
}
