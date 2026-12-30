import SwiftUI
import LifeSquaresKit

struct CountryPickerView: View {
    @Environment(\.holidayRepository) private var repository
    @Environment(\.dismiss) private var dismiss
    @Environment(\.holidaySettings) private var settings
    @State private var countries: [Country] = []
    @State private var search: String = ""
    @State private var loadFailed: Bool = false
    @State private var retryFlag: Bool = false
    private var filtered: [Country] {
        search.isEmpty ? countries : countries.filter {
            $0.name.localizedStandardContains(search)
        }
    }

    var body: some View {
        List {
            if search.isEmpty {
                row(String(localized: "Automatic"), isSelected: settings.mode == .automatic) {
                    settings.setMode(.automatic)
                }
            }
            ForEach(filtered) { country in
                row(country.name, isSelected: settings.mode == .manual(countryCode: country.code)) {
                    settings.setMode(.manual(countryCode: country.code))
                }
            }
        }
        .navigationTitle("Select your country")
        .task {
                await load()
                retryFlag = false
        }
        .alert("Failed to load countries", isPresented: $loadFailed) {
            Button("Retry", role: .confirm) { Task { await load() } }
            Button("OK", role: .cancel) { loadFailed = false }
        }
        .searchable(text: $search)
    }

    private func load() async {
        guard let repository else { return }
        loadFailed = false
        do {
            let codes = try await repository.availableCountries()
            countries = Country.list(codes: codes)
        } catch is CancellationError {

        } catch {
            loadFailed = true
        }
    }

    private func row(_ label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
            dismiss()
        } label: {
            HStack {
                Text(label)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}


#Preview {
    CountryPickerView()
}
