@testable import LifeSquares
internal import Foundation
import Testing
internal import LifeSquaresKit

@MainActor
final class UIHolidaySettingsTests {
    private let defaults: UserDefaults
    private let testSuiteName = UUID().uuidString

    init() throws {
        defaults = try #require(UserDefaults(suiteName: testSuiteName))
    }

    deinit { UserDefaults.standard.removePersistentDomain(forName: testSuiteName) }

    private func makeSettings(region: String? = "PL") -> UIHolidaySettings {
        UIHolidaySettings(settings: HolidaySettings(defaults: defaults, deviceRegion: region))
    }

    @Test func setAllHolidays_worksProperly() async {
        let settings = makeSettings(region: "PL")

        settings.setAllHolidays(["A", "B", "C"], isEnabled: false)

        settings.setAllHolidays(["A", "B"], isEnabled: true)

        #expect(settings.disabledHolidays == ["C"])
    }

    @Test func setAllHolidays_afterChangingRegion_isEmpty_butAfterReturn_containsHolidays() async {
        let settings = makeSettings(region: "PL")

        settings.setAllHolidays(["A", "B", "C"], isEnabled: false)

        settings.setAllHolidays(["A", "B"], isEnabled: true)

        #expect(settings.disabledHolidays == ["C"])

        settings.setMode(.manual(countryCode: "DE"))

        #expect(settings.disabledHolidays.isEmpty)

        settings.setMode(.manual(countryCode: "PL"))

        #expect(settings.disabledHolidays == ["C"])
    }

    @Test func settings_saveHolidaysProperly() async {
        let settings = makeSettings(region: "PL")

        settings.setAllHolidays(["A", "B", "C"], isEnabled: false)

        settings.setAllHolidays(["A", "B"], isEnabled: true)

        let settings2 = makeSettings()

        #expect(settings2.disabledHolidays == ["C"])
    }

    @Test func setAllHolidays_withoutRegion_changesNothing() async {
        let settings = makeSettings(region: nil)

        settings.setAllHolidays(["A", "B", "C"], isEnabled: false)

        settings.setAllHolidays(["A", "B"], isEnabled: true)

        #expect(settings.disabledHolidays == [])
    }
}
