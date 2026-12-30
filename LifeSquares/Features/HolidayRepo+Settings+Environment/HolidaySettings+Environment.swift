import SwiftUI
import LifeSquaresKit
import WidgetKit

@Observable
final class UIHolidaySettings {

    static let shared = UIHolidaySettings(settings: .makeAppGroupSettings())

    private(set) var mode: HolidaySettings.CountryMode
    private(set) var countryCode: String?
    private(set) var disabledHolidays: Set<String>

    private let settings: HolidaySettings

    init(settings: HolidaySettings) {
        self.settings = settings
        let code = settings.countryCode
        mode = settings.countryMode
        countryCode = code
        disabledHolidays = code.map { settings.disabledHolidays(countryCode: $0) } ?? []
    }

    func setMode(_ newMode: HolidaySettings.CountryMode) {
        settings.countryMode = newMode
        reload()
    }

    func setHoliday(_ name: String, isEnabled: Bool) {
        guard let countryCode else { return }
        var names = disabledHolidays
        if isEnabled {
            names.remove(name)
        } else {
            names.insert(name)
        }
        settings.setDisabledHolidays(names, countryCode: countryCode)
        reload()
    }

    func setAllHolidays(_ holidayNames: Set<String>, isEnabled: Bool) {
        guard let countryCode else { return }
        let names = isEnabled
        ? disabledHolidays.subtracting(holidayNames)
        : disabledHolidays.union(holidayNames)
        settings.setDisabledHolidays(names, countryCode: countryCode)
        reload()
    }

    private func reload() {
        mode = settings.countryMode
        countryCode = settings.countryCode
        disabledHolidays = countryCode.map { settings.disabledHolidays(countryCode: $0) } ?? []
        WidgetCenter.shared.reloadAllTimelines()
    }
}

extension EnvironmentValues {
    @Entry var holidaySettings: UIHolidaySettings = .shared
}
