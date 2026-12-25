import Testing
internal import Foundation
@testable internal import LifeSquaresKit

final class HolidayRepositoryTests {

    private let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    private var store: HolidayStore { HolidayStore(directory: directory) }
    private let newYearDTO: HolidayDTO = HolidayDTO(date: "2026-01-01", name: "New Year", nationalHoliday: true, holidayTypes: ["Public"])
    private let newYear = Holiday(day: Day(year: 2026, month: 1, date: 1), name: "New Year")
    private let frDTO = CountryDTO(countryCode: "FR")
    private let plDTO = CountryDTO(countryCode: "PL")

    deinit { try? FileManager.default.removeItem(at: directory) }

    //MARK: - holidays() tests

    @Test func emptyCache_loadsFromNetwork_andWritesToCache() async throws {
        let client = FakeHTTPClient(["Holidays/PL/2026": .success([newYearDTO])])
        let repository = HolidayRepository(client: client, store: store)

        let result = try await repository.holidays(countryCode: "PL", years: (2026...2026))

        #expect(result == [newYear])
        #expect(try store.readHolidays(countryCode: "PL", year: 2026) == [newYear])
    }

    @Test func cachedYear_doesNotTouchNetwork() async throws {
        try store.writeHolidays(holidays: [newYear], countryCode: "PL", year: 2026)
        let client = FakeHTTPClient()
        let repo = HolidayRepository(client: client, store: store)

        let result = try await repo.holidays(countryCode: "PL", years: 2026...2026)

        #expect(result == [newYear])
        #expect(client.requestedPaths.isEmpty)
    }

    @Test func cached2026_whileRequested_2026To2027_sendsRequestOnlyFor2027() async throws {
        try store.writeHolidays(holidays: [newYear], countryCode: "PL", year: 2026)
        let from2026 = HolidayDTO(date: "2026-05-01", name: "From network", nationalHoliday: true, holidayTypes: ["Public"])
        let from2027 = HolidayDTO(date: "2027-01-01", name: "New Year", nationalHoliday: true, holidayTypes: ["Public"])
        let client = FakeHTTPClient([
            "Holidays/PL/2026": .success([from2026]),
            "Holidays/PL/2027": .success([from2027])
        ])
        let repo = HolidayRepository(client: client, store: store)
        let result = try await repo.holidays(countryCode: "PL", years: 2026...2027)

        #expect(client.requestedPaths == ["Holidays/PL/2027"])
        #expect(result == [newYear, Holiday(day: Day(year: 2027, month: 1, date: 1), name: "New Year")])
    }

    @Test func regionalHolidays_andCorruptedDate_doesNotGoToResult() async throws {
        let regional = HolidayDTO(date: "2026-11-15", name: "Regional", nationalHoliday: false, holidayTypes: ["Public"])
        let notPublic = HolidayDTO(date: "2026-10-15", name: "School", nationalHoliday: true, holidayTypes: ["School"])
        let corruptedDate = HolidayDTO(date: "not a date", name: "Broken", nationalHoliday: true, holidayTypes: ["Public"])
        let client = FakeHTTPClient([
            "Holidays/PL/2026": .success([notPublic, corruptedDate, regional, newYearDTO])
        ])
        let repo = HolidayRepository(client: client, store: store)

        let result = try await repo.holidays(countryCode: "PL", years: 2026...2026)
        #expect(result == [newYear])
        #expect(try store.readHolidays(countryCode: "PL", year: 2026) == [newYear])
    }

    @Test func brokenCache_startsNewNetworkCall() async throws {
        try store.writeHolidays(holidays: [], countryCode: "PL", year: 2026)
        let files = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        let file = try #require(files.first)

        try Data("not a json".utf8).write(to: file)

        let client = FakeHTTPClient(["Holidays/PL/2026": .success([newYearDTO])])
        let repo = HolidayRepository(client: client, store: store)

        let result = try await repo.holidays(countryCode: "PL", years: 2026...2026)

        #expect(result == [newYear])
        #expect(client.requestedPaths == ["Holidays/PL/2026"])
        #expect(try store.readHolidays(countryCode: "PL", year: 2026) == [newYear])
    }

    @Test func networkReturnedError_itShootsOut_cacheRemainsEmpty() async throws {
        let client = FakeHTTPClient(["Holidays/PL/2026": .failure(NetworkError.badStatus(500))])
        let repo = HolidayRepository(client: client, store: store)

        await #expect {
            try await repo.holidays(countryCode: "PL", years: 2026...2026)
        } throws: { error in
            guard case NetworkError.badStatus(500) = error else { return false }
            return true
        }
        #expect(try store.readHolidays(countryCode: "PL", year: 2026) == nil)
    }

    @Test func cancellationError_returnsAsItIs() async throws {
        let client = FakeHTTPClient(["Holidays/PL/2026": .failure(CancellationError())])
        let repo = HolidayRepository(client: client, store: store)

        await #expect(throws: CancellationError.self) {
            try await repo.holidays(countryCode: "PL", years: 2026...2026)
        }
    }

    @Test func year2026Loaded_next2027Failed_errorIsThrown_year2026IsInCache() async throws {
        let client = FakeHTTPClient([
            "Holidays/PL/2026": .success([newYearDTO]),
            "Holidays/PL/2027": .failure(NetworkError.badStatus(500))
        ])
        let repo = HolidayRepository(client: client, store: store)

        await #expect {
            try await repo.holidays(countryCode: "PL", years: 2026...2027)
        } throws: { error in
            guard case NetworkError.badStatus(500) = error else { return false }
            return true
        }
        #expect(try store.readHolidays(countryCode: "PL", year: 2026) == [newYear])
        #expect(try store.readHolidays(countryCode: "PL", year: 2027) == nil)
    }

    @Test func cacheDidNotSave_holidaysAreReturnedAnyway() async throws {
        try Data().write(to: directory)
        let client = FakeHTTPClient(["Holidays/PL/2026": .success([newYearDTO])])
        let repo = HolidayRepository(client: client, store: store)

        let result = try await repo.holidays(countryCode: "PL", years: 2026...2026)

        #expect(try store.readHolidays(countryCode: "PL", year: 2026) == nil)
        #expect(result == [newYear])
    }

    @Test func emptyResponse_isNotCached() async throws {
        let client = FakeHTTPClient(["Holidays/PL/2026": .success([HolidayDTO]())])
        let repo = HolidayRepository(client: client, store: store)

        let result = try await repo.holidays(countryCode: "PL", years: 2026...2026)

        #expect(result.isEmpty)
        #expect(try store.readHolidays(countryCode: "PL", year: 2026) == nil)
    }


    //MARK: - availableCountries() tests


    @Test func emptyCache_fetchesAvailableCountries_returns_andWritesToCache_inTheSameOrder() async throws {
        let client = FakeHTTPClient(["Countries/Available": .success([plDTO, frDTO]) ])
        let repo = HolidayRepository(client: client, store: store)
        let result = try await repo.availableCountries()

        #expect(result == ["PL", "FR"])
        #expect(try store.readCountries() == ["PL", "FR"])
        #expect(client.requestedPaths == ["Countries/Available"])
    }

    @Test func ifCacheExists_itIsReturned_networkCallDoesNotHappen() async throws {
        try store.writeCountries(["PL", "FR"])
        let client = FakeHTTPClient(["Countries/Available": .success([plDTO, frDTO]) ])
        let repo = HolidayRepository(client: client, store: store)

        let result = try await repo.availableCountries()
        #expect(result == ["PL", "FR"])
        #expect(client.requestedPaths.isEmpty)
    }

    @Test func brokenCountryCache_startsNewNetworkCall() async throws {
        try store.writeCountries([])
        let files = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        let file = try #require(files.first)
        try Data("garbage".utf8).write(to: file)

        let client = FakeHTTPClient(["Countries/Available": .success([plDTO, frDTO])])
        let repo = HolidayRepository(client: client, store: store)

        let result = try await repo.availableCountries()

        #expect(try store.readCountries() == ["PL", "FR"])
        #expect(result == ["PL", "FR"])
        #expect(client.requestedPaths == ["Countries/Available"])
    }

    @Test func networkError_shootsOut_readCountriesReturnsNil() async throws {
        let client = FakeHTTPClient(["Countries/Available": .failure(NetworkError.badStatus(500)) ])
        let repo = HolidayRepository(client: client, store: store)

        await #expect {
            try await repo.availableCountries()
        } throws: { error in
            guard case NetworkError.badStatus(500) = error else { return false }
            return true
        }
        #expect(try store.readCountries() == nil)
    }

    @Test func cancellationError_returnsProperly() async throws {
        let client = FakeHTTPClient(["Countries/Available": .failure(CancellationError()) ])
        let repo = HolidayRepository(client: client, store: store)

        await #expect(throws: CancellationError.self) {
            try await repo.availableCountries()
        }
    }

    @Test func emptyAnswer_isNotCached() async throws {
        let client = FakeHTTPClient(["Countries/Available": .success([CountryDTO]()) ])
        let repo = HolidayRepository(client: client, store: store)

        let result = try await repo.availableCountries()
        #expect(result == [])
        #expect(try store.readCountries() == nil)
    }

    @Test func cacheDidNotWrite_codesReturnAnyway() async throws {
        try Data().write(to: directory)
        let client = FakeHTTPClient(["Countries/Available": .success([plDTO, frDTO]) ])
        let repo = HolidayRepository(client: client, store: store)

        let result = try await repo.availableCountries()

        #expect(try store.readCountries() == nil)
        #expect(result == ["PL", "FR"])
    }
}
