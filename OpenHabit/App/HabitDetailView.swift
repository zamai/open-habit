import SwiftUI
import UIKit
import OpenHabitCore

struct HabitDetailView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.dismiss) private var dismiss
    let habitID: UUID
    var onDelete: ((Habit) -> Void)?
    @State private var selected = LocalDay.string()
    @State private var month = Date()
    @State private var sheet: AppSheet?
    @State private var pendingDeletion: Habit?
    @State private var noteDraft = ""
    @FocusState private var noteFocused: Bool
    var body: some View {
        Group {
            if let habit = model.data.habit(habitID) {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 16) {
                                    Text(habit.emoji).font(.system(size: 56)).frame(width: 64)
                                    Text(habit.name).font(.system(.largeTitle, design: .rounded, weight: .bold))
                                        .fixedSize(horizontal: false, vertical: true)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                if !habit.detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { Text(habit.detail).foregroundStyle(.secondary) }
                                if habit.weekdays != nil {
                                    Label(habit.scheduleSummary(firstWeekday: model.data.settings.firstWeekday), systemImage: "repeat")
                                        .font(.subheadline.weight(.semibold)).foregroundStyle(habit.tint)
                                        .accessibilityLabel("Schedule: \(habit.scheduleSummary(firstWeekday: model.data.settings.firstWeekday))")
                                        .accessibilityIdentifier("habit-schedule")
                                }
                                if habit.archived { Label("Archived Habit", systemImage: "archivebox").font(.subheadline).foregroundStyle(.secondary) }
                                if let state = model.sharedHabit(for: habit.id) {
                                    Label("\(state.snapshot.members.count) \(state.snapshot.members.count == 1 ? "Member" : "Members")", systemImage: "person.2.fill").font(.subheadline).foregroundStyle(.secondary)
                                }
                            }.frame(maxWidth: .infinity, alignment: .leading)
                            metrics(for: habit)
                            if let state = model.sharedHabit(for: habit.id) {
                                SharedTogetherSection(habit: habit, members: state.displayMembers(local: model.data),
                                                      selected: $selected,
                                                      myCount: { model.data.day(habitID, $0).count },
                                                      addToDay: incrementDay, editDay: editDayNote)
                            } else {
                                MonthCalendar(habit: habit, data: model.data, month: $month, selected: $selected,
                                              select: incrementDay,
                                              edit: editDayNote)
                                selectedDay(habit).id("selected-day-note")
                            }
                            if let state = model.sharedHabit(for: habit.id) {
                                SharedHabitMembersSection(state: state)
                            }
                        }.padding(22).frame(maxWidth: 850).frame(maxWidth: .infinity)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .refreshable { await model.sync() }
                    .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                        if noteFocused {
                            withAnimation(.smooth(duration: 0.3)) {
                                proxy.scrollTo("selected-day-note", anchor: .bottom)
                            }
                        }
                    }
                }
                .background(Color(.systemGroupedBackground))
                .toolbar {
                    if let state = model.sharedHabit(for: habit.id), state.membership.role == .member {
                        ToolbarItem(placement: .topBarTrailing) {
                            NavigationLink {
                                ScrollView { SharedHabitSharingControls(state: state).padding(22) }
                                    .background(Color(.systemGroupedBackground))
                                    .navigationTitle("Sharing Settings")
                            } label: {
                                Image(systemName: "slider.horizontal.3")
                                    .accessibilityLabel("Sharing Settings")
                            }
                        }
                    } else {
                        ToolbarItem(placement: .topBarTrailing) { Button("Edit Habit", systemImage: "slider.horizontal.3") { sheet = .edit(habit) } }
                    }
                }
            } else { ContentUnavailableView("Habit unavailable", systemImage: "leaf", description: Text("This Habit may have been deleted from another device.")) }
        }
        .onAppear { loadSelectedNote() }
        .task(id: habitID) {
            #if DEBUG && targetEnvironment(simulator)
            if ProcessInfo.processInfo.arguments.contains("--layout-audit") || ProcessInfo.processInfo.arguments.contains("--shared-counter-demo") || ProcessInfo.processInfo.arguments.contains("--preview-shared-detail") || ProcessInfo.processInfo.arguments.contains("--preview-shared-member-detail") { return }
            #endif
            if model.sharedHabit(for: habitID) != nil { await model.sync() }
        }
        .onChange(of: selected) { _, _ in
            noteFocused = false
            loadSelectedNote()
        }
        .onChange(of: model.data.day(habitID, selected).note) { oldValue, newValue in
            if !noteFocused && noteDraft == oldValue { noteDraft = newValue }
        }
        .navigationTitle("Habit Detail").navigationBarTitleDisplayMode(.inline)
        .sheet(item: $sheet, onDismiss: finishDeletion) { destination in
            switch destination {
            case .edit(let habit):
                HabitEditor(habit: habit, isNew: false) { pendingDeletion = $0 }
            case .day(let day): DayEditor(selection: day, data: model.data)
            case .create: HabitEditor(habit: Habit(), isNew: true)
            case .settings: SettingsView()
            }
        }
    }
    private func finishDeletion() {
        guard let habit = pendingDeletion else { return }
        pendingDeletion = nil
        if let onDelete {
            onDelete(habit)
        } else {
            dismiss()
            model.delete(habit.id)
        }
    }
    private func selectedDay(_ habit: Habit) -> some View {
        let day = model.data.day(habitID, selected)
        let future = selected > LocalDay.string()
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(LocalDay.date(selected)?.formatted(date: .abbreviated, time: .omitted) ?? selected).font(.headline)
                Spacer()
                if !future {
                    Button("Save Note", systemImage: "checkmark") { saveSelectedNote() }
                        .disabled(noteDraft == day.note)
                }
            }
            if future { Text("Future dates are read-only.").foregroundStyle(.secondary) }
            else {
                TextField("Add a Day Note", text: $noteDraft, axis: .vertical)
                    .lineLimit(2...5)
                    .focused($noteFocused)
                    .onChange(of: noteDraft) { _, value in
                        if value.count > 500 { noteDraft = String(value.prefix(500)) }
                    }
                    .padding(12)
                    .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                    .accessibilityLabel("Day Note")
                if noteDraft.count == 500 {
                    Text("500-character limit reached").font(.caption).foregroundStyle(.orange)
                }
            }
        }.frame(maxWidth: .infinity, alignment: .leading).padding(20).background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22))
    }

    private func metrics(for habit: Habit) -> some View {
        Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 10) {
            if typeSize.isAccessibilitySize {
                metricCards(for: habit)
            } else {
                GridRow { metricCards(for: habit) }
            }
        }
    }

    @ViewBuilder private func metricCards(for habit: Habit) -> some View {
        let streak = model.data.currentStreak(for: habit)
        let monthTotal = model.data.completionTotal(for: habit.id, inMonthContaining: month)
        if let counter = habit.counter {
            let best = model.counterScales[habit.id]?.best ?? 0
            HabitMetric(value: best.formatted(), label: counter.unit.isEmpty ? "Best Day" : "Best Day, \(counter.unit)", color: habit.tint)
        } else {
            HabitMetric(value: "\(habit.target)", label: "Daily Target", color: habit.tint)
        }
        HabitMetric(value: monthTotal.formatted(), label: "\(month.formatted(.dateTime.month(.abbreviated))) Total", color: habit.tint)
        if let goal = habit.streakGoal {
            let weeklyProgress = habit.counter == nil
                ? "\(model.data.completedDays(for: habit, inWeekContaining: Date())) / \(goal.target)"
                : "\(Counter.compact(model.data.weekTotal(for: habit, inWeekContaining: Date()))) / \(Counter.compact(goal.amount ?? 1))"
            let label = goal.period == .daily ? "Day Streak" : "Week Streak\n\(weeklyProgress) this week"
            HabitMetric(value: "\(streak)", label: label, color: habit.tint)
        }
    }

    private func loadSelectedNote() {
        noteDraft = model.data.day(habitID, selected).note
    }

    private func incrementDay(_ date: String) {
        guard let habit = model.data.habit(habitID) else { return }
        noteFocused = false
        selected = date
        let count = model.data.day(habitID, date).count
        if habit.counter != nil { model.update { try $0.add(habitID, day: date, amount: habit.step) }; return }
        model.update { try $0.setCount(habitID, day: date, count: count >= habit.target ? 0 : count + 1) }
    }

    private func editDayNote(_ date: String) {
        noteFocused = false
        selected = date
        sheet = .day(DaySelection(habitID: habitID, date: date))
    }

    private func saveSelectedNote() {
        model.update { try $0.setNote(habitID, day: selected, note: noteDraft) }
        if model.error == nil { noteFocused = false }
    }
}

struct HabitMetric: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value).font(.title2.monospacedDigit().weight(.bold)).foregroundStyle(color)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 64, maxHeight: .infinity, alignment: .topLeading)
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}

private struct MonthCalendar: View {
    @Environment(\.counterScales) private var counterScales
    let habit: Habit
    let data: Dataset
    @Binding var month: Date
    @Binding var selected: String
    let select: (String) -> Void
    let edit: (String) -> Void
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        switch data.settings.weekStart { case .system: calendar.firstWeekday = Calendar.current.firstWeekday; case .monday: calendar.firstWeekday = 2; case .sunday: calendar.firstWeekday = 1 }
        return calendar
    }
    private var start: Date { calendar.date(from: calendar.dateComponents([.year, .month], from: month))! }
    private var offset: Int { (calendar.component(.weekday, from: start) - calendar.firstWeekday + 7) % 7 }
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button("Previous month", systemImage: "chevron.left") { month = calendar.date(byAdding: .month, value: -1, to: month)! }.labelStyle(.iconOnly).frame(width: 44, height: 44)
                Spacer()
                Text(month.formatted(.dateTime.month(.wide).year())).font(.headline)
                Spacer()
                Button("Next month", systemImage: "chevron.right") { month = calendar.date(byAdding: .month, value: 1, to: month)! }.labelStyle(.iconOnly).frame(width: 44, height: 44)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(0..<7, id: \.self) { index in
                    Text(calendar.veryShortWeekdaySymbols[(index + calendar.firstWeekday - 1) % 7]).font(.caption.weight(.medium)).foregroundStyle(.secondary)
                }
                ForEach(0..<(offset + calendar.range(of: .day, in: .month, for: start)!.count), id: \.self) { index in
                    if index < offset { Color.clear.frame(height: 44) }
                    else {
                        let date = calendar.date(byAdding: .day, value: index - offset, to: start)!
                        let key = LocalDay.string(date)
                        let day = data.day(habit.id, key)
                        let intensity = habit.intensity(day.count, reference: counterScales[habit.id]?.reference)
                        let canSelect = key <= LocalDay.string()
                        let rest = !habit.isScheduled(on: date)
                        Button { if canSelect { select(key) } } label: {
                            VStack(spacing: 0) {
                                Text("\(index - offset + 1)").font(habit.counter == nil ? .body.monospacedDigit() : .caption2.monospacedDigit())
                                    .foregroundStyle(key > LocalDay.string() ? .secondary : habit.counter == nil ? .primary : .secondary)
                                if habit.counter != nil && day.count > 0 {
                                    Text(Counter.compact(day.count))
                                        .font(.system(.subheadline, design: .rounded, weight: .bold).monospacedDigit())
                                        .foregroundStyle(intensity >= 0.6 ? .white : .primary)
                                        .lineLimit(1).minimumScaleFactor(0.6)
                                }
                            }
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(habit.tint.opacity(day.count == 0 ? (rest ? 0 : 0.05) : 0.15 + intensity * 0.55), in: RoundedRectangle(cornerRadius: 12))
                                // Rest Days are outlined with a dash: empty means resting, filled means a bonus day.
                                .overlay { if rest { RoundedRectangle(cornerRadius: 12).strokeBorder(habit.tint.opacity(day.count == 0 ? 0.3 : 0.9), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])).padding(day.count == 0 ? 0 : -3) } }
                                .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(key == selected ? habit.tint : key == LocalDay.string() ? Color.primary.opacity(0.5) : .clear, lineWidth: key == selected ? 2 : 1) }
                                .overlay(alignment: .bottom) { if !day.note.isEmpty { Circle().fill(.primary).frame(width: 4, height: 4).padding(.bottom, 3) } }
                        }.buttonStyle(CompletionStyle())
                            .completionFeedback(count: day.count)
                            .disabled(!canSelect)
                            .highPriorityGesture(LongPressGesture(minimumDuration: 0.5).onEnded { _ in
                                if canSelect { edit(key) }
                            })
                            .accessibilityLabel("\(key)\(rest ? ", rest day" : ""), \(habit.counter == nil ? "\(day.count) Completions, target \(habit.target)" : habit.progressText(day.count))\(day.note.isEmpty ? "" : ", has Day Note")")
                            .accessibilityHint(canSelect ? "Tap to add \(habit.counter == nil ? "a Completion" : "\(habit.step)"). Touch and hold to edit the Day Note." : "Future dates are read-only")
                            .accessibilityAddTraits(key == selected ? .isSelected : [])
                            .accessibilityAction(named: "Edit Habit Day") { if key <= LocalDay.string() { edit(key) } }
                    }
                }
            }
        }
    }
}

struct DayEditor: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let selection: DaySelection
    @State private var count: Int
    @State private var note: String
    @FocusState private var noteFocused: Bool
    init(selection: DaySelection, data: Dataset) {
        self.selection = selection
        let day = data.day(selection.habitID, selection.date)
        _count = State(initialValue: day.count); _note = State(initialValue: day.note)
    }
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(LocalDay.date(selection.date)?.formatted(date: .complete, time: .omitted) ?? selection.date).font(.headline)
                    if let counter = model.data.habit(selection.habitID)?.counter {
                        LabeledContent("Amount\(counter.unit.isEmpty ? "" : " (\(counter.unit))")") {
                            HStack {
                                TextField("0", value: $count, format: .number)
                                    .keyboardType(.numberPad).multilineTextAlignment(.trailing)
                                    .font(.body.monospacedDigit()).frame(maxWidth: 90)
                                    .accessibilityIdentifier("day-amount")
                                Stepper("Amount", value: $count, in: 0...Counter.maximumAmount, step: counter.step).labelsHidden()
                            }
                        }
                        .onChange(of: count) { _, value in count = min(Counter.maximumAmount, max(0, value)) }
                    } else {
                        Stepper(value: $count, in: 0...max(99, count)) {
                            Text("Completions: \(count)")
                                .completionFeedback(count: count)
                        }
                    }
                }
                Section {
                    TextEditor(text: $note).frame(minHeight: 150).accessibilityLabel("Day Note")
                        .focused($noteFocused)
                        .onChange(of: note) { _, value in
                            if value.count > 500 { note = String(value.prefix(500)) }
                        }
                } header: { Text("Day Note (optional)") } footer: {
                    if note.count == 500 { Text("500-character limit reached") }
                }
            }
            .disabled(selection.date > LocalDay.string())
            .onAppear { noteFocused = true }
            .navigationTitle("Edit Habit Day").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        noteFocused = false
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        model.update { journal in
                            try journal.setCount(selection.habitID, day: selection.date, count: count)
                            try journal.setNote(selection.habitID, day: selection.date, note: note)
                        }
                        if model.error == nil {
                            noteFocused = false
                            dismiss()
                        }
                    }.disabled(selection.date > LocalDay.string())
                }
            }
        }
    }
}
