public import Foundation
public import SwiftData
import TimeCore

@Model
public final class Goal: Identifiable {
    public var id: UUID = UUID()
    public var title: String = ""
    public var startDay: Date = Date.now
    public var endDay: Date = Date.now
    public var usesTwoColorBackground: Bool = false
    public var colorRaw: String = GoalColor.blue.rawValue
    public var color: GoalColor {
        get { GoalColor(rawValue: colorRaw) ?? .slate }
        set { colorRaw = newValue.rawValue }
    }
    public var offWeekdaysRaw: Int = 0
    public var includesHolidays: Bool = false
    public var offWeekdays: OffWeekdays {
        get { OffWeekdays(rawValue: offWeekdaysRaw) }
        set { offWeekdaysRaw = newValue.rawValue }
    }
    @Relationship(deleteRule: .cascade, inverse: \Milestone.goal) public var milestones: [Milestone]? = []

    public init(title: String, startDay: Date, endDay: Date, color: GoalColor, offWeekdays: OffWeekdays, includesHolidays: Bool, calendar: Calendar = .current) {
        self.title = title
        self.startDay = calendar.startOfDay(for: startDay)
        self.endDay = calendar.startOfDay(for: endDay)
        self.color = color
        self.offWeekdays = offWeekdays
        self.includesHolidays = includesHolidays
    }
    public func update(title: String, startDay: Date, endDay: Date, color: GoalColor, offWeekdays: OffWeekdays, includesHolidays: Bool, calendar: Calendar = .current) {
        self.title = title
        self.startDay = calendar.startOfDay(for: startDay)
        self.endDay = calendar.startOfDay(for: endDay)
        self.color = color
        self.offWeekdays = offWeekdays
        self.includesHolidays = includesHolidays
    }
    public static let maxTitleLength = 30
}
