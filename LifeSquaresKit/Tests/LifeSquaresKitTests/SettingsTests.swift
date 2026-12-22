internal import TimeCore
import Testing
internal import LifeSquaresKit
internal import Foundation

final class HolidaySettingsTests {

    let defaults: UserDefaults
    let testSuiteName = UUID().uuidString

    init() throws {
        self.defaults = try #require(UserDefaults(suiteName: testSuiteName))
    }

    deinit { UserDefaults.standard.removePersistentDomain(forName: testSuiteName) }

    @Test func automatic_usesDeviceRegion() {
        let settings = HolidaySettings(defaults: defaults, deviceRegion: "PL")
        settings.countryMode = .automatic

        #expect(settings.countryCode == "PL")
    }

    @Test func manual_ignoresDeviceRegion_andPersists() {
        let settings = HolidaySettings(defaults: defaults, deviceRegion: "PL")
        settings.countryMode = .manual(countryCode: "DE")

        #expect(settings.countryCode == "DE")
    }

    @Test func manualSameAsRegion_staysManual() {
        let settings = HolidaySettings(defaults: defaults, deviceRegion: "PL")
        settings.countryMode = .manual(countryCode: "PL")

        #expect(settings.countryMode == .manual(countryCode: "PL"))
    }

    @Test func backToAutomatic_usesRegionAgain() {
        let settings = HolidaySettings(defaults: defaults, deviceRegion: "PL")
        settings.countryMode = .manual(countryCode: "DE")
        #expect(settings.countryMode == .manual(countryCode: "DE"))
        settings.countryMode = .automatic
        #expect(settings.countryCode == "PL")
    }

    @Test func automatic_withoutRegion_returnsNil() {
        let settings = HolidaySettings(defaults: defaults, deviceRegion: nil)
        #expect(settings.countryMode == .automatic)
        #expect(settings.countryCode == nil)
    }

    @Test func manual_lowercasedCode_isNormalized() {
        let settings = HolidaySettings(defaults: defaults, deviceRegion: "PL")
        settings.countryMode = .manual(countryCode: "de")
        #expect(settings.countryCode == "DE")
    }

    @Test func disabledHolidays_doNotMixBetweenCountries() {
        let settings = HolidaySettings(defaults: defaults, deviceRegion: "PL")
        settings.setDisabledHolidays(["New Year", "Christmas"], countryCode: "PL")

        let disabled = settings.disabledHolidays(countryCode: "DE")
        #expect(disabled == [])
    }

    @Test func disabledHolidays_newValueReplacesOld() {
        let settings = HolidaySettings(defaults: defaults, deviceRegion: "PL")
        settings.setDisabledHolidays(["New Year", "Christmas"], countryCode: "PL")
        let disabledBefore = settings.disabledHolidays(countryCode: "PL")
        #expect(disabledBefore == ["New Year", "Christmas"])

        settings.setDisabledHolidays(["Easter"], countryCode: "PL")
        let disabledAfter = settings.disabledHolidays(countryCode: "PL")
        #expect(disabledAfter == ["Easter"])
    }

    @Test func disabledHolidays_codeCaseDoesNotMatter() {
        let settings = HolidaySettings(defaults: defaults, deviceRegion: "PL")
        settings.setDisabledHolidays(["Christmas"], countryCode: "pl")

        #expect(settings.disabledHolidays(countryCode: "PL") == ["Christmas"])
    }

}
