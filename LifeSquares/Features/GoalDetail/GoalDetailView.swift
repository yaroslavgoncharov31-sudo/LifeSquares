import SwiftUI
import Foundation
import TimeCore
import SwiftData
import LifeSquaresKit

struct GoalDetailView: View {
    @Environment(\.modelContext) var context
    @Environment(\.dismiss) var dismiss

    @State private var showEdit = false
    @State private var showDeleteConfirmation = false
    @State private var hapticTrigger = false
    @State private var viewModel: ViewModel

    @FocusState private var isMilestoneFocused: Bool

    private let today: Date
    private let holidays: [Holiday]

    init(today: Date, goal: Goal, calendar: Calendar = .autoupdatingCurrent, now: @escaping () -> Date = Date.init, holidays:  [Holiday]) {
        _viewModel = State(initialValue: ViewModel(goal: goal, calendar: calendar, now: now, holidays: holidays))
        self.holidays = holidays
        self.today = today
    }
    private func milestoneRow(_ m: Milestone) -> some View {
        return HStack(spacing: 12) {
            ZStack(alignment: .leading) {
                Text(m.title)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .foregroundStyle(m.status == .closed ? .secondary : .primary)
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .frame(height: 2)
                            .foregroundColor(.gray.opacity(0.7))
                            .scaleEffect(x: m.status == .closed ? 1 : 0, anchor: .leading)
                    }
            }
            .animation(.easeInOut(duration: 0.3), value: m.status == .closed)
            Spacer()
            if viewModel.isReadOnly {
                Image(systemName: m.status == .closed ? "checkmark.circle.fill" : "circle")
                    .accessibilityLabel(m.status == .closed ? "\(m.title) Closed" : "\(m.title) Open")
            } else {
                Button {
                    withAnimation(.snappy) { try? viewModel.toggle(m) }
                    hapticTrigger.toggle()
                } label: {
                    Image(systemName: m.status == .closed ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundStyle(m.status == .closed ? viewModel.goal.color.color : .secondary)
                        .contentTransition(.symbolEffect(.replace))
                }
                .sensoryFeedback(.impact, trigger: hapticTrigger)
                .buttonStyle(.plain)
                .accessibilityLabel(m.status == .closed ? "Reopen \(m.title)" : "Close \(m.title)")
            }
        }
    }

    //MAIN SCREEN COMPONENTS

    private var milestoneSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack {
                ForEach(viewModel.milestones) { m in
                    milestoneRow(m)
                    if m.id != viewModel.milestones.last?.id {
                        Divider().padding(.leading, 20)
                    }
                }
                if !viewModel.isReadOnly {
                    if !viewModel.milestones.isEmpty {
                        Divider()
                    }
                    if let range = viewModel.goalRange {
                        MilestoneInputRow(in: range, isFocused: $isMilestoneFocused) { title, date in
                            viewModel.goal.addMilestone(title: title, on: date)
                            viewModel.refresh()
                        }
                        .buttonStyle(.borderless)
                    }
                }
            }
            .padding(12)
            .glassEffect(in: RoundedRectangle(cornerRadius: 16))
        }
        .padding(.horizontal, 4)
    }

    private var insight: some View {
        InsightCard(
            leftValue: viewModel.snapshot.workingDayText,
            leftLabel: String(localized: "Working days left"),
            rightValue: viewModel.snapshot.forecast.forecastValue,
            rightLabel: viewModel.snapshot.forecast.forecastLabel,
            style: .secondary
        )


    }
    private var summary: some View {
        SummaryCard(
            leftValue: viewModel.snapshot.dayText,
            leftLabel:  String(localized: "Days passed"),
            rightValue: viewModel.snapshot.milestoneText,
            rightLabel: viewModel.snapshot.milestoneLabelText,
            style: .primary
        )
    }

    //TOOLBAR COMPONENTS

    private var twoColorToggle: some View {
        Toggle("Two-color background", systemImage: "paintpalette" ,isOn: Binding(
            get: { viewModel.goal.usesTwoColorBackground },
            set: { value in withAnimation { viewModel.goal.usesTwoColorBackground = value } }
        ))
    }

    //BODY

    var body: some View {
        ScrollView {
            summary
            insight
            VStack(alignment: .leading, spacing: 20) {
                DayGridView(cells: (viewModel.isGridExpanded ? viewModel.cells : viewModel.snapshot.windowCells()), color: viewModel.goal.color, accessibilityText: viewModel.snapshot.gridAccessibilityText)
                    .padding(10)
            }
            .glassEffect(in: RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 4)
            milestoneSection
        }
        .onChange(of: today) {
            viewModel.refresh()
        }
        .onChange(of: holidays) {
            viewModel.update(holidays)
        }
        .navigationTitle(viewModel.goal.title)
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup {
                Button {
                    withAnimation(.snappy) { viewModel.isGridExpanded.toggle() }
                } label: {
                    Image(systemName: viewModel.isGridExpanded ? "rectangle.compress.vertical"
                          : "rectangle.expand.vertical")
                }
                .accessibilityLabel(viewModel.isGridExpanded ? "Collapse days" : "Show all days")

                Menu {
                    if !viewModel.isReadOnly {
                        Button("Edit", systemImage: "pencil") { showEdit = true; isMilestoneFocused = false }
                    }

                    twoColorToggle

                    Button("Delete", systemImage: "trash", role: .destructive) { showDeleteConfirmation = true }
                } label: {
                    Image(systemName: "ellipsis")
                }
                .accessibilityLabel("Actions")
            }
        }
        .sheet(isPresented: $showEdit, onDismiss: { viewModel.refresh() }) {
            NavigationStack { GoalAddView(goal: viewModel.goal) }
        }
        .alert("Delete \(viewModel.goal.title)?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) { deleteGoal() }
        } message: {
            Text("The goal and all its milestones will be removed. This action can't be undone")
        }
        .sensoryFeedback(.warning, trigger: showDeleteConfirmation) { _, isShown in isShown }
        .background(GoalBackground(color: viewModel.goal.color, isTwoColor: viewModel.goal.usesTwoColorBackground).ignoresSafeArea())
    }
    private func deleteGoal() {
        dismiss()
        try? viewModel.deleteGoal()
    }
}

#if DEBUG
private func q() -> Goal {
    let calendar = Calendar(identifier: .gregorian)
    let start = calendar.date(from: DateComponents(year: 2026, month: 10, day: 15, hour: 10, minute: 30))!
    let end   = calendar.date(from: DateComponents(year: 2027, month: 4, day: 15, hour: 10, minute: 30))!
    return Goal(title: "Test", startDay: start, endDay: end,
                color: .slate, offWeekdays: [.saturday, .sunday],
                includesHolidays: false, calendar: calendar)
}
private func qM(goal: Goal) -> Goal {
    let calendar = Calendar(identifier: .gregorian)
    let start = calendar.date(from: DateComponents(year: 2026, month: 10, day: 15, hour: 10, minute: 30))!
    let m = Milestone(title: "TEst", targetDay: start)
    let m1 = Milestone(title: "TEst", targetDay: start)
    let m2 = Milestone(title: "TEst", targetDay: start)
    let m3 = Milestone(title: "TEst", targetDay: start)
    m.goal = goal
    m1.goal = goal
    m2.goal = goal
    m3.goal = goal
    return goal
}
#Preview {
    let calendar = Calendar(identifier: .gregorian)
    let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 28, hour: 10, minute: 30))!
    NavigationStack {
        GoalDetailView(today: now, goal: qM(goal: q()), calendar: calendar, now: { now }, holidays: [])
    }
}

#endif
