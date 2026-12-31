import SwiftUI
import TimeCore
import LifeSquaresKit
import Foundation
import WidgetKit

struct WidgetLargeView: View {
    let title: String
    let color: GoalColor
    let snapshot: GoalSnapshot
    let columnCount: Int
    let milestones: [UpcomingMilestone]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.title2.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer()
                BigDayNumber(snapshot: snapshot, size: 52)
                    .layoutPriority(1)
            }
            WidgetGoalGridLayout(color: color, snapshot: snapshot, columnCount: columnCount, size: 84, daysBeforeToday: 9)
                .widgetAccentable()
            VStack(spacing: 8) {
                if !milestones.isEmpty {
                    Text("Upcoming milestones:")
                        .font(.subheadline.weight(.regular))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    ForEach(milestones) { milestone in
                        bulletPoint(milestone: milestone, color: color, timeline: snapshot.timeline)
                    }
                } else {
                    Text ("No upcoming milestones")
                        .frame(maxWidth: .infinity, alignment: .center)
                        .font(.subheadline.weight(.light))
                }
            }
            .padding(.top, 15)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func bulletPoint(milestone: UpcomingMilestone, color: GoalColor, timeline: GoalTimeline) -> some View {
        HStack(spacing: 6) {
            Circle().frame(width: 7, height: 7).foregroundStyle(color.color)
            Text(milestone.title)
                .lineLimit(1)
            Spacer()
            let daysBefore = daysBeforeMilestone(milestone: milestone, timeline: timeline)
            if daysBefore == 0 {
                Text("Today")
                    .foregroundStyle(.secondary)
            } else {
                Text("\(daysBefore) days")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }

        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    private func daysBeforeMilestone(milestone: UpcomingMilestone, timeline: GoalTimeline) -> Int {
        let calendar = timeline.calendar
        let startOfMilestone = calendar.startOfDay(for: milestone.day)
        let components = calendar.dateComponents([.day], from: timeline.today, to: startOfMilestone)
        return components.day!
    }
}
#Preview(as: .systemLarge) {
    LifeSquaresWidget()
} timeline: {
    GoalEntry.makeSample()
    GoalEntry(date: .now, content: .noGoal)
}

