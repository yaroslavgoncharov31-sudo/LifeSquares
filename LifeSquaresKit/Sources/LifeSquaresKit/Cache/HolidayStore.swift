import Foundation

public struct HolidayStore {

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

    private func fileURL(countryCode: String, year: Int) -> URL {
        return directory.appending(component: "holidays-\(countryCode)-\(year).json")
    }

    public func write(holidays: [Holiday], countryCode: String, year: Int) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = fileURL(countryCode: countryCode, year: year)
        let data = try JSONEncoder().encode(holidays)
        try data.write(to: url, options: .atomic)
    }

    public func read(countryCode: String, year: Int) throws -> [Holiday]? {
        let filePath = fileURL(countryCode: countryCode, year: year).path(percentEncoded: false)
        guard FileManager.default.fileExists(atPath: filePath) else { return nil }
        let data = try Data(contentsOf: fileURL(countryCode: countryCode, year: year))
        let decoded = try JSONDecoder().decode([Holiday].self, from: data)
        return decoded
    }
}
