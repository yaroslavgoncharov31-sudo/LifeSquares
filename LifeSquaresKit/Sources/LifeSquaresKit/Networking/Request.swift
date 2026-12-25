import Foundation

public struct Request<Response: Decodable & Sendable>: Sendable {
    public let path: String
    public let query: [URLQueryItem]

    public init(path: String, query: [URLQueryItem] = []) {
        self.path = path
        self.query = query
    }
}

extension Request where Response == [HolidayDTO] {
    public static func publicHolidays(year: Int, countryCode: String) -> Self {
        Request(path: "Holidays/\(countryCode)/\(year)")
    }

}
