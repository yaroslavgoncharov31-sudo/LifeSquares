import TimeCore
import LifeSquaresKit
import SwiftUI

struct BigDayNumber: View {
    let snapshot: GoalSnapshot
    @ScaledMetric var numberSize: CGFloat

    init(snapshot: GoalSnapshot, size: CGFloat) {
        self.snapshot = snapshot
        _numberSize = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }
    var body: some View {
        Group {
            if snapshot.timeline.daysUntilStart != nil {
                Text(snapshot.compactDayText)
                    .font(.system(size: numberSize * 0.6, weight: .medium, design: .rounded))
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text(snapshot.timeline.elapsedDays, format: .number)
                        .font(.system(size: numberSize, weight: .medium, design: .rounded))
                    Text("/\(snapshot.timeline.totalDays)")
                        .font(.system(size: numberSize * 0.4, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
}

struct BigMilestoneNumber: View {
    let snapshot: GoalSnapshot
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(snapshot.progress.closed, format: .number)
                .font(.system(.title3, design: .rounded, weight: .bold))
            Text("/\(snapshot.progress.total)")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.secondary)
        }
    }
}
