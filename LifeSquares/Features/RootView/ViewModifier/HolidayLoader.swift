import SwiftUI
import SwiftData
import LifeSquaresKit


struct HolidayLoader: ViewModifier {
    private struct Trigger: Equatable {
        let countryCode: String?
        let years: ClosedRange<Int>?
    }
    @Query private var goals: [Goal]
    @Environment(\.holidaySettings) private var settings
    let model: HolidayModel

    private var years: ClosedRange<Int>? {
        guard let start = goals.map(\.startDay).min(),
              let end = goals.map(\.endDay).max(),
              start <= end else { return nil }
        let calendar = Calendar(identifier: .gregorian)
        return calendar.component(.year, from: start)...calendar.component(.year, from: end)
    }

    func body(content: Content) -> some View {
        let trigger = Trigger(countryCode: settings.countryCode, years: years)
        content.task(id: trigger) {
            guard let years = trigger.years else { return }
            await model.load(countryCode: trigger.countryCode, years: years)
        }
    }
}
