import Foundation
import os

public struct HolidaySettings {

    public enum CountryMode: Equatable, Sendable {
        case automatic
        case manual(countryCode: String)
    }

    private enum Key {
        static let countryCode = "holidays.countryCode"
        static func disabled(_ countryCode: String) -> String {
            "holidays.disabled.\(countryCode.uppercased())"
        }
    }

    private let defaults: UserDefaults
    private let deviceRegion: String?

    public init(
        defaults: UserDefaults,
        deviceRegion: String? = Locale.current.region?.identifier
    ) {
        self.defaults = defaults
        self.deviceRegion = deviceRegion
    }

    public static func makeAppGroupSettings() -> Self {
        guard let defaults = UserDefaults(suiteName: appGroupID) else {
            Logger.persistence.error("Failed to create UserDefaults with AppGroupID suite name")
            fatalError("Failed to create UserDefaults with AppGroupID. AppGroupID: \(appGroupID)")
        }
        return Self(defaults: defaults)
    }

    public var countryMode: CountryMode {
        get {
            guard let code = defaults.string(forKey: Key.countryCode) else { return .automatic }
            return .manual(countryCode: code)
        }
        nonmutating set {
            switch newValue {
            case .automatic:
                defaults.removeObject(forKey: Key.countryCode)
            case .manual(let code):
                defaults.set(code.uppercased(), forKey: Key.countryCode)
            }
        }
    }

    public var countryCode: String? {
        switch countryMode {
        case .automatic: deviceRegion
        case .manual(let code): code
        }
    }

    public func disabledHolidays(countryCode: String) -> Set<String> {
        Set(defaults.stringArray(forKey: Key.disabled(countryCode)) ?? [])
    }

    public func setDisabledHolidays(_ names: Set<String>, countryCode: String) {
        defaults.set(names.sorted(), forKey: Key.disabled(countryCode))
    }
}
