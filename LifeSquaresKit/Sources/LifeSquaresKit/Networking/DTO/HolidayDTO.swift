import Foundation

struct HolidayDTO: Sendable, Decodable {
    let date: String
    let name: String
    let nationalHoliday: Bool
    let holidayTypes: [String]
}

extension HolidayDTO {
    var isNationalPublic: Bool {
        nationalHoliday && holidayTypes.contains("Public")
    }
    func toHoliday() -> Holiday? {
        let parts = date.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return Holiday(day: Day(year: parts[0], month: parts[1], date: parts[2]), name: name)
    }
}

