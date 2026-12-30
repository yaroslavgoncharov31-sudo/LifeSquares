import Foundation

struct Country: Hashable, Identifiable {
    let code: String
    let name: String
    var id: String { code }

    static func list(codes: [String], locale: Locale = .current) -> [Country] {
        codes.map { Country(code: $0, name: locale.localizedString(forRegionCode: $0) ?? $0) }
            .sorted { $0.name.compare($1.name, locale: locale) == .orderedAscending }

    }
}
