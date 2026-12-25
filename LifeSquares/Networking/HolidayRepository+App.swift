import Foundation
import LifeSquaresKit

extension HolidayRepository {
    static func makeApp() -> Self {
        guard let store = HolidayStore.makeAppGroupStorage() else {
            fatalError("App Group container is unavailable: \(appGroupID)")
        }
        guard let baseURL = URL(string: "https://nagerholidays.com/api/v4") else {
            fatalError("Invalid Nager base URL")
        }
        return HolidayRepository(client: URLSessionHTTPClient(baseURL: baseURL), store: store)
    }
}
