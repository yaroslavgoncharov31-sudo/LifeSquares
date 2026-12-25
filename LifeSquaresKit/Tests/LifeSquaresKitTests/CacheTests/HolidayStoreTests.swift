import Testing
@testable internal import LifeSquaresKit
internal import Foundation
internal import TimeCore

final class HolidayStoreTests {
    let fileURL: URL

    init() {
        self.fileURL = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    }

    deinit { try? FileManager.default.removeItem(at: fileURL) }


    ///            HOLIDAYS


    @Test func HolidayStore_writeAndRead_worksProperly() throws {
        let store = HolidayStore(directory: fileURL)
        let holiday1 = Holiday(day: Day(year: 2026, month: 10, date: 15), name: "SomeHoliday1")
        try store.writeHolidays(holidays: [holiday1], countryCode: "PL", year: 2026)

        let result = try store.readHolidays(countryCode: "PL", year: 2026)
        #expect(result == [holiday1])
    }

    @Test func HolidayStore_ifFileIsMissing_returns_nil() throws {
        let store = HolidayStore(directory: fileURL)
        let result = try store.readHolidays(countryCode: "PL", year: 2026)

        #expect(result == nil)
    }

    @Test func HolidayStore_keys_notGetMixedUp() throws {
        let store = HolidayStore(directory: fileURL)
        let holiday1 = Holiday(day: Day(year: 2026, month: 10, date: 15), name: "SomeHoliday1")
        try store.writeHolidays(holidays: [holiday1], countryCode: "PL", year: 2026)

        let result = try store.readHolidays(countryCode: "NOT_PL", year: 2026)

        #expect(result == nil)
    }

    @Test func HolidayStore_ifDataWasRewritten_latterOneIsCorrect() throws {
        let store = HolidayStore(directory: fileURL)
        let holiday1 = Holiday(day: Day(year: 2026, month: 10, date: 15), name: "SomeHoliday1")
        try store.writeHolidays(holidays: [holiday1], countryCode: "PL", year: 2026)

        let newHoliday = Holiday(day: Day(year: 2026, month: 11, date: 25), name: "SomeNewHoliday")
        try store.writeHolidays(holidays: [newHoliday], countryCode: "PL", year: 2026)

        let result = try store.readHolidays(countryCode: "PL", year: 2026)
        #expect(result == [newHoliday])
    }

    @Test func HolidayStore_correptedData_writtnDirectlyToDirectory_whenRead_returns_nil() throws {
        let holiday1 = Holiday(day: Day(year: 2026, month: 10, date: 15), name: "SomeHoliday1")
        let store = HolidayStore(directory: fileURL)
        try store.writeHolidays(holidays: [holiday1], countryCode: "PL", year: 2026)
        let file = try FileManager.default.contentsOfDirectory(at: fileURL, includingPropertiesForKeys: [])
        let coreFile = file.first

        let corruptedData = Data(("this is not a json").utf8)
        try corruptedData.write(to: coreFile!)

        #expect(throws: (any Error).self) { try store.readHolidays(countryCode: "PL", year: 2026) }
    }

    @Test func HolidayStore_writingWhileDirectoryIsNotYetCreated_write_createsNestedDirectories() throws {
        let components = fileURL.appending(path: "a/b/c")
        let store = HolidayStore(directory: components)
        let holiday = Holiday(day: Day(year: 2026, month: 10, date: 15), name: "SomeHoliday")
        try store.writeHolidays(holidays: [holiday], countryCode: "PL", year: 2026)
        let filePath = components.path(percentEncoded: false)

        let result = try store.readHolidays(countryCode: "PL", year: 2026)

        #expect(FileManager.default.fileExists(atPath: filePath))
        #expect(result == [holiday])
    }


    ///            COUNTRIES


    @Test func writeCountries_readAndWrite_worksProperly() throws {
        let codes: [String] = ["AG", "FR", "UK"]
        let store = HolidayStore(directory: fileURL)
        try store.writeCountries(codes)

        let result = try store.readCountries()
        #expect(result == ["AG", "FR", "UK"])
    }

    @Test func countriesFileIsMissing_returnsNil() throws {
        let store = HolidayStore(directory: fileURL)
        let result = try store.readCountries()

        #expect(result == nil)
    }

    @Test func countriesAndHolidaysFiles_doNotOverlap() throws {
        let store = HolidayStore(directory: fileURL)
        let codes: [String] = ["AG", "FR", "UK"]
        let holiday = Holiday(day: Day(year: 2026, month: 10, date: 15), name: "SomeHoliday")
        try store.writeCountries(codes)
        try store.writeHolidays(holidays: [holiday], countryCode: "PL", year: 2026)

        #expect(try store.readCountries() == ["AG", "FR", "UK"])
        #expect(try store.readHolidays(countryCode: "PL", year: 2026) == [holiday])
    }
}
