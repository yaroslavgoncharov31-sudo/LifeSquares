import LifeSquaresKit
import SwiftUI
import TimeCore
import Foundation
import WidgetKit

struct GoalWidgetView: View {
    let entry: GoalProvider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch entry.content {
        case .noGoal:
            NoGoalView()
                .containerBackground(for: .widget) {
                    GoalWidgetBackground(color: GoalColor.slate)
                }
        case let .goal(title, color, snapshot, milestones):
            switch family {
            case .systemSmall: WidgetSmallView(title: title, color: color, snapshot: snapshot, columnCount: 10)
                    .containerBackground(for: .widget) {
                        GoalWidgetBackground(color: color)
                    }
            case .systemMedium: WidgetMediumView(title: title, color: color, snapshot: snapshot, columnCount: 9)
                    .containerBackground(for: .widget) {
                        GoalWidgetBackground(color: color)
                    }
            case .accessoryCircular: AccessoryCircularView(snapshot: snapshot)
                    .containerBackground(for: .widget) {
                        GoalWidgetBackground(color: color)
                    }
            case .accessoryRectangular: AccessoryRectangularView(title: title, snapshot: snapshot)
                    .containerBackground(for: .widget) {
                        GoalWidgetBackground(color: color)
                    }
            case .accessoryInline: AccessoryInlineView(title: title, snapshot: snapshot)
                    .containerBackground(for: .widget) {
                        GoalWidgetBackground(color: color)
                    }
            case .systemLarge: WidgetLargeView(title: title, color: color, snapshot: snapshot, columnCount: 14, milestones: milestones)
                    .containerBackground(for: .widget) {
                        GoalWidgetBackground(color: color)
                    }
            default: WidgetGoalGridLayout(color: color, snapshot: snapshot, columnCount: 10, size: GridWindow.size, daysBeforeToday: GridWindow.daysBeforeToday)
                    .containerBackground(for: .widget) {
                        GoalWidgetBackground(color: color)
                    }
            }
        }
    }
}


struct NoGoalView: View {
    var body: some View {
        VStack {
            Image(systemName: "plus.circle")
                .accessibilityHidden(true)
                .padding(.bottom, 3)
            Text("Create a goal in the app")
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
    }
}


#Preview(as: .systemMedium) {
    LifeSquaresWidget()
} timeline: {
    GoalEntry.makeSample()
    GoalEntry(date: .now, content: .noGoal)
}
