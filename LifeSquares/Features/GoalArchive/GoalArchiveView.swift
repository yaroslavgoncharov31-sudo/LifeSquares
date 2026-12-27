import TimeCore
import SwiftData
import Foundation
import SwiftUI
import LifeSquaresKit

struct GoalArchiveView: View {
    @Query private var goals: [Goal]
    private let now: Date
    private let calendar: Calendar
    private let holidays: [Holiday]

    init(now: Date, calendar: Calendar = .autoupdatingCurrent, holidays: [Holiday]) {
        let today = calendar.startOfDay(for: now)
        _goals = Query(
            filter: #Predicate<Goal> { $0.endDay < today },
            sort: \.endDay, order: .reverse
        )
        self.holidays = holidays
        self.now = now
        self.calendar = calendar
    }

    var body: some View {
        GoalGridView(goals: goals, calendar: calendar, now: now, holidays: holidays)
            .navigationTitle("Archive")
            .overlay {
                if goals.isEmpty {
                    ContentUnavailableView {
                        Label("Archive is empty", systemImage: "clock")
                    } description: {
                        Text("Archived goals will appear here as time passes")
                    }
                }
            }
    }
}

#Preview {
    GoalArchiveView(now: .now, holidays: [])
}

