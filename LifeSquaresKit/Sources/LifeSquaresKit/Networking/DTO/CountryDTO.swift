import Foundation

struct CountryDTO: Decodable, Sendable {
    let countryCode: String
}

extension Request where Response == [CountryDTO] {
    static var availableCountries: Self {
        Request(path: "Countries/Available")
    }
}
