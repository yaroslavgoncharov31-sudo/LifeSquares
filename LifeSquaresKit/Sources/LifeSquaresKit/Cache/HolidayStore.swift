import Foundation

public struct HolidayStore: Sendable {

    private let countriesFileName: String = "countries.json"
    public let directory: URL

    public init(directory: URL) {
        self.directory = directory
    }

    public static func makeAppGroupStorage() -> Self? {
        guard let main = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) else {
            return nil
        }
        let cachePath = main.appending(path: "HolidayCache")
        return Self(directory: cachePath)
    }

    private func write<Value: Encodable>(_ value: Value, to fileName: String) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(value)
        try data.write(to: directory.appending(component: fileName), options: .atomic)
    }

    private func read<Value: Decodable>(_ value: Value.Type, from fileName: String) throws -> Value? {
        let url = directory.appending(path: fileName)
        guard FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) else { return nil }
        return try JSONDecoder().decode(Value.self, from: try Data(contentsOf: url))
    }

    private func holidaysFileName(countryCode: String, year: Int) -> String {
        "holidays-\(countryCode)-\(year).json"
    }

    public func writeHolidays(holidays: [Holiday], countryCode: String, year: Int) throws {
        try write(holidays, to: holidaysFileName(countryCode: countryCode, year: year))
    }

    public func readHolidays(countryCode: String, year: Int) throws -> [Holiday]? {
        return try read([Holiday].self, from: holidaysFileName(countryCode: countryCode, year: year))
    }

    public func writeCountries(_ codes: [String]) throws {
        try write(codes, to: countriesFileName)
    }

    public func readCountries() throws -> [String]? {
        return try read([String].self, from: countriesFileName)
    }
}
