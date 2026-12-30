import Foundation
import LifeSquaresKit
import WidgetKit
import os

@Observable
final class HolidayModel {
    private(set) var holidays: [Holiday] = []
    private let repository: HolidayRepository?
    private var loadedCountryCode: String?

    init(repository: HolidayRepository?) {
        self.repository = repository
    }

    func load(countryCode: String?, years: ClosedRange<Int>) async {
        if countryCode != loadedCountryCode {
            holidays = []
            loadedCountryCode = countryCode
        }
        guard let repository, let countryCode else {
            holidays = []
            return
        }
        do {
            let loaded = try await repository.holidays(countryCode: countryCode, years: years)
            try Task.checkCancellation()
            holidays = loaded
            WidgetCenter.shared.reloadAllTimelines()
        } catch is CancellationError {

        } catch {
            Logger.networking.error("Failed to load holidays: \(error.localizedDescription, privacy: .public)")
        }
    }
}

