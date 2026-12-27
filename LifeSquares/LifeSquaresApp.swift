import SwiftUI
import LifeSquaresKit

@main struct LifeSquaresApp: App {
    private let repository: HolidayRepository
    @State private var holidayModel: HolidayModel

    init() {
        let repository = HolidayRepository.makeApp()
        self.repository = repository
        _holidayModel = State(initialValue: HolidayModel(repository: repository))
    }
    var body: some Scene {
        WindowGroup {
            RootView(holidayModel: holidayModel)
                .environment((\.holidayRepository), repository)
        }
    }
}

