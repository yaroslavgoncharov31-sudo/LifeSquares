import Foundation

public struct HolidayRepository: Sendable {
    private let client: any HTTPClient
    private let store: HolidayStore

    public init(client: any HTTPClient, store: HolidayStore) {
        self.client = client
        self.store = store
    }

    public func holidays(countryCode: String, years: ClosedRange<Int>) async throws -> [Holiday] {
        var result: [Holiday] = []
        for year in years {
            let holidays = try await holidays(countryCode: countryCode, year: year)
            result += holidays
        }
        return result
    }

    private func holidays(countryCode: String, year: Int) async throws -> [Holiday] {
        if let cached = try? store.readHolidays(countryCode: countryCode, year: year) { return cached }
        let dtos = try await client.send(Request.publicHolidays(year: year, countryCode: countryCode))
        let holidays = dtos.filter (\.isNationalPublic).compactMap { $0.toHoliday() }
        if !holidays.isEmpty {
            try? store.writeHolidays(holidays: holidays, countryCode: countryCode, year: year)
        }
        return holidays
    }

    public func availableCountries() async throws -> [String] {
        if let cached = try? store.readCountries() { return cached }
        let dtos = try await client.send(Request.availableCountries)
        let countryCodes = dtos.map(\.countryCode)
        if !countryCodes.isEmpty {
            try? store.writeCountries(countryCodes)
        }
        return countryCodes
    }
}
