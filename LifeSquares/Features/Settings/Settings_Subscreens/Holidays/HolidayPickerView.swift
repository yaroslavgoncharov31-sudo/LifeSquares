import LifeSquaresKit
import SwiftUI

struct HolidayPickerView: View {
    @Environment(\.holidaySettings) private var settings
    @Environment(\.holidayRepository) private var repository
    @State private var holidays: [Holiday] = []
    @State private var loadFailed: Bool = false
    private var allSelected: Binding<Bool> {
        let names = Set(holidays.map(\.name))
        return Binding(
            get: { settings.disabledHolidays.isDisjoint(with: names) },
            set: { settings.setAllHolidays(names, isEnabled: $0) }
        )
    }

    var body: some View {
        List {
            Section {
                Toggle("Select All", isOn: allSelected)
                    .disabled(holidays.isEmpty)
            }
            ForEach(holidays, id: \.name) { holiday in
                Toggle(isOn: Binding(
                    get: { !settings.disabledHolidays.contains(holiday.name) },
                    set: { settings.setHoliday(holiday.name, isEnabled: $0) }
                )) {
                    Text(holiday.name)
                    if let date = holiday.day.toDate(calendar: .current) {
                        Text(date.formatted(.dateTime.day().month(.wide)))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Selected Holidays")
        .task {
            await load()
        }
        .alert("Failed to load holidays", isPresented: $loadFailed) {
            Button("Retry", role: .confirm) { Task { await load() } }
            Button("OK", role: .cancel) { loadFailed = false }
        }
    }
    private func load() async {
        holidays = []
        loadFailed = false
        guard let repository, let code = settings.countryCode else { return }
        let year = Calendar(identifier: .gregorian).component(.year, from: .now)
        do {
            let loaded = try await repository.holidays(countryCode: code, years: year...year + 1)
            var seen = Set<String>()
            holidays = loaded.filter { seen.insert($0.name).inserted }
        } catch is CancellationError {
        } catch {
            loadFailed = true
        }
    }
}
#Preview {
    HolidayPickerView()
}
