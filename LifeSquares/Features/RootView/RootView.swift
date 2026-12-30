import SwiftData
import SwiftUI
import LifeSquaresKit
import WidgetKit
import TimeCore

struct RootView: View {
    @Environment(\.holidaySettings) private var settings

    @State private var demoContainer: ModelContainer? = nil
    @State private var now = Date()

    private var isDemo: Bool { demoContainer != nil }
    private let calendar = Calendar.autoupdatingCurrent
    private var activeHolidays: [Holiday] {
        holidayModel.holidays.filter { !settings.disabledHolidays.contains($0.name) }
    }

    let holidayModel: HolidayModel

    var body: some View {
        ZStack {
            NavigationStack {
                GoalListView(now: now, calendar: calendar, isDemo: isDemo,
                             onStartDemo: { withAnimation { demoContainer = DemoGoalFactory.container()}}, holidays: activeHolidays)
                .navigationDestination(for: Goal.self) { goal in
                    GoalDetailView(today: now, goal: goal, calendar: calendar, holidays: activeHolidays)
                }
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .archive: GoalArchiveView(now: now, calendar: calendar, holidays: activeHolidays)
                    case .settings: SettingsView()
                    }
                }
            }
            .modifier(HolidayLoader(model: holidayModel))
            .modelContainer(demoContainer ?? SharedModelContainer.shared)
            .id(isDemo)
            .transition(.opacity)
        }
        .demoGlow(isActive: isDemo)
        .safeAreaInset(edge: .bottom) {
            if isDemo {
                DemoExitButton(onExitDemo: { withAnimation { demoContainer = nil}})
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            now = Date()
        }
        .onReceive(NotificationCenter.default.publisher(for: ModelContext.didSave)) { _ in
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}

#Preview {
    RootView(holidayModel: HolidayModel(repository: nil))
        .preferredColorScheme(.dark)
}
