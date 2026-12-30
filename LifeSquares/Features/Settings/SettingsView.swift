import SwiftUI
import LifeSquaresKit

struct SettingsView: View {
    @Environment(\.holidaySettings) private var settings
    private var countryName: String {
        guard let countryCode = settings.countryCode else { return String(localized: "Not selected") }
        return Locale.current.localizedString(forRegionCode: countryCode) ?? countryCode
    }
    var body: some View {
        Form {
            Section("Holidays") {
                NavigationLink(value: SettingsRoute.countryPicker) {
                    LabeledContent("Country", value: countryName)
                }
                NavigationLink(value: SettingsRoute.holidayPicker) {
                    Text("Chosen Holidays")
                }
            }
        }
        .navigationTitle("Settings")
        .navigationDestination(for: SettingsRoute.self) { route in
            switch route {
            case .countryPicker: CountryPickerView()
            case .holidayPicker: HolidayPickerView()
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
