import Foundation
import TimeCore
import SwiftUI
import SwiftData
import UIKit
import LifeSquaresKit

struct GoalAddView: View {
    private enum Field: Hashable {
        case goalTitle, duration, milestoneTitle
    }
    @Environment(\.holidaySettings) private var settings
    @Environment(\.holidayRepository) private var repository
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var viewModel: ViewModel
    @State private var saveError: GoalFormError?
    @State private var durationText: String = ""
    @FocusState private var isMilestoneFocused: Bool
    @FocusState private var focus: Field?

    init(goal: Goal? = nil) {
        if let goal {
            _viewModel = State(wrappedValue: ViewModel(goal: goal))
        } else {
            _viewModel = State(wrappedValue: ViewModel())
        }
    }
    private var titleSection: some View {
        Section("Title") {
            TextField("e.g. Run 10 km", text: $viewModel.title)
                .characterLimit(Goal.maxTitleLength, text: $viewModel.title)
                .focused($focus, equals: .goalTitle)
        }
    }
    private var termSection: some View {
        Section {
            DatePicker("Start", selection: $viewModel.startDay, displayedComponents: .date)

            LabeledContent("Duration") {
                TextField("Days", text: $durationText)
                    .keyboardType(.numberPad)
                    .onAppear { durationText = String(viewModel.durationDays) }
                    .onChange(of: durationText) { old, new in
                        let digits = new.filter { $0.isASCII && $0.isNumber }
                        if let value = Int(digits), value > GoalAddView.ViewModel.maxDuration {
                            durationText = old
                            return
                        }
                        if digits != new {
                            durationText = digits
                            return
                        }
                        viewModel.durationDays = Int(digits) ?? 0
                    }
                    .multilineTextAlignment(.trailing)
                    .focused($focus, equals: .duration)
            }

            HStack(spacing: 8) {
                ForEach(ViewModel.durationPresets, id: \.self) { days in
                    Button {
                        viewModel.durationDays = days
                    } label: {
                        Text("\(days)")
                            .monospacedDigit()
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(viewModel.durationDays == days ? .accentColor : .secondary)
                    .accessibilityLabel("\(days) days")
                    .accessibilityAddTraits(viewModel.durationDays == days ? .isSelected : [])
                }
            }
            if viewModel.durationDays == 0 {
                Text("Specify duration first")
            } else {
                LabeledContent("End", value: viewModel.endDay.formatted(date: .abbreviated, time: .omitted))
            }
        } header: {
            Text("Term")
        } footer: {
            if viewModel.validationIssues.contains(.durationOutOfRange) {
                Text("From 1 to 3650 days")
            }
            if viewModel.hasMilestoneOutOfRange {
                Text("Can't be shorter than the last milestone (day \(viewModel.lastMilestoneDay))")
                    .foregroundStyle(.red)
            }
        }
        .onChange(of: viewModel.durationDays) { _, new in
            if Int(durationText) != new { durationText = String(new) }
        }
    }
    private var colorSection: some View {
        Section("Color") {
            HStack(spacing: 0) {
                ForEach(GoalColor.allCases, id: \.rawValue) { color in
                    let isSelected = viewModel.color == color
                    Button {
                        viewModel.color = color
                    } label: {
                        Image(systemName: "square.grid.2x2.fill")
                            .font(.title2)
                            .foregroundStyle(color.color)
                            .padding(6)
                            .overlay {
                                RoundedRectangle(cornerRadius: 8)
                                    .strokeBorder(.primary, lineWidth: isSelected ? 2 : 0)
                            }
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(color.displayName)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])

                }
            }
        }
    }
    private var weekdaySection: some View {
        Section {
            HStack {
                ForEach(viewModel.orderedWeekdays, id: \.self) { weekday in
                    Button(viewModel.weekdaySymbol(weekday)) {
                        viewModel.toggleWeekday(weekday)
                    }
                    .frame(maxWidth: .infinity)
                    .buttonStyle(.bordered)
                    .tint(viewModel.isOff(weekday) ? .accentColor : .secondary)
                    .accessibilityAddTraits(viewModel.isOff(weekday) ? .isSelected : [])
                    .accessibilityLabel(viewModel.makeDayAccessibilityText(weekday: weekday))

                }
            }
        } header: {
            Text("Non-working days")
        } footer: {
            if viewModel.durationDays > 0 {
                Text("\(viewModel.availability.totalAvailable) out of \(viewModel.availability.timeline.totalDays) days available")
            }
        }
    }

    private var holidayToggleSection: some View {
        Section() {
            Toggle("Include Holidays?", isOn: $viewModel.includesHolidays)
        } footer: {
            Text("Holidays count as normal days off")
        }
    }

    private var milestoneSection: some View {
        Section {
            ForEach(viewModel.milestones) { m in
                LabeledContent(m.title, value: "day \(m.dayNumber)")
            }
            .onDelete { indexSet in
                indexSet.map { viewModel.milestones[$0] }.forEach(viewModel.removeMilestone)
            }
                if let range = viewModel.goalRange {
                    MilestoneInputRow(in: range, isFocused: $isMilestoneFocused) { title, date in
                        withAnimation { viewModel.addMilestone(title: title, on: date) }
                    }
                    .buttonStyle(.borderless)
                } else {
                    Text("Specify duration first")
                        .foregroundStyle(.primary)
                }
        } header: {
            Text("Milestones")
        } footer: {
            Text("You can add milestones later")
        }
    }
    var body: some View {
        Form {
            titleSection
            termSection
            colorSection
            weekdaySection
            holidayToggleSection
            milestoneSection
        }
        .navigationTitle(viewModel.isEditing ? "Edit goal" : "New goal")
        .interactiveDismissDisabled(viewModel.hasChanges)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: viewModel.holidayYears) {
            guard let repository, let code = settings.countryCode,
                  let years = viewModel.holidayYears,
                  let loaded = try? await repository.holidays(countryCode: code, years: years),
                    !Task.isCancelled else { return }
            viewModel.holidays = loaded.filter { !settings.disabledHolidays.contains($0.name) }
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(viewModel.isEditing ? "Save" : "Create") { save() }
                .disabled(!viewModel.isValid)
            }
        }
        .sensoryFeedback(.error, trigger: saveError != nil) { _, hasError in hasError }
        .alert("Couldn't save", isPresented: .constant(saveError != nil), presenting: saveError) { _ in
            Button("OK") { saveError = nil
            }
        }  message: { error in
            Text(error.errorDescription ?? "")
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button { focus = nil; isMilestoneFocused = false } label: {
                    Image(systemName: "checkmark")
                }
                .accessibilityLabel("Done")
            }
        }
        .scrollBounceBehavior(.basedOnSize)
    }
    private func save() {
        do {
            try viewModel.save(in: context)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            dismiss()
        } catch let error as GoalFormError {
            saveError = error
        } catch {
            saveError = .saveFailed(underlying: error)
        }
    }
}

#Preview {
    NavigationStack { GoalAddView() }
}
