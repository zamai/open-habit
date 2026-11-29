import XCTest
@testable import OpenHabitCore

final class ScheduleTests: XCTestCase {
    // 2026-11-23 is a Monday; 2026-11-28/29 are Saturday/Sunday.
    let weekdays = [2, 3, 4, 5, 6]
    func date(_ day: String) -> Date { LocalDay.date(day)! }

    func testScheduleDefaultsToEveryDayAndDecodesFromLegacyHabits() throws {
        let legacy = Habit(name: "Walk")
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(legacy)) as! [String: Any]
        json.removeValue(forKey: "weekdays")
        let decoded = try JSONDecoder().decode(Habit.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(decoded.weekdays)
        XCTAssertTrue(decoded.isScheduled("2026-11-29"))
        XCTAssertEqual(decoded.scheduledDaysPerWeek, 7)
    }

    func testWeekdayScheduleMarksWeekendsAsRestDays() throws {
        let habit = Habit(name: "Inbox", weekdays: weekdays)
        try habit.validate()
        XCTAssertTrue(habit.isScheduled("2026-11-27"))
        XCTAssertFalse(habit.isScheduled("2026-11-28"))
        XCTAssertFalse(habit.isScheduled("2026-11-29"))
        XCTAssertEqual(habit.scheduledDaysPerWeek, 5)
        XCTAssertEqual(try JSONDecoder().decode(Habit.self, from: JSONEncoder().encode(habit)), habit)
    }

    func testNormalizationAndValidation() {
        XCTAssertNil(Habit.normalizedWeekdays(1...7))
        XCTAssertNil(Habit.normalizedWeekdays([]))
        XCTAssertEqual(Habit.normalizedWeekdays([6, 2, 2, 9]), [2, 6])
        for invalid in [[], [1, 2, 3, 4, 5, 6, 7], [3, 2], [0], [2, 2]] {
            XCTAssertThrowsError(try Habit(name: "Bad", weekdays: invalid).validate(), "\(invalid)")
        }
        // A weekly goal can't ask for more days than the schedule has.
        XCTAssertThrowsError(try Habit(name: "Bad", streakGoal: StreakGoal(period: .weekly, target: 6), weekdays: weekdays).validate())
        XCTAssertNoThrow(try Habit(name: "Ok", streakGoal: StreakGoal(period: .weekly, target: 5), weekdays: weekdays).validate())
    }

    func testDailyStreakSkipsRestDays() {
        let habit = Habit(name: "Inbox", streakGoal: StreakGoal(period: .daily), weekdays: weekdays)
        var data = Dataset(); data.habits = [habit]
        for day in ["2026-11-19", "2026-11-20", "2026-11-23", "2026-11-24", "2026-11-25", "2026-11-26", "2026-11-27"] {
            data.days[Dataset.key(habit.id, day)] = HabitDay(count: 1)
        }
        // Sunday: the weekend doesn't break it, and Fri → Thu → … → Thu 19th counts 7 days.
        XCTAssertEqual(data.currentStreak(for: habit, asOf: date("2026-11-29")), 7)
        // Monday, not done yet: still open.
        XCTAssertEqual(data.currentStreak(for: habit, asOf: date("2026-11-30")), 7)
        // Tuesday with Monday missed: broken.
        XCTAssertEqual(data.currentStreak(for: habit, asOf: date("2026-12-01")), 0)
        // A logged Rest Day is a bonus: it neither adds to nor breaks the streak.
        data.days[Dataset.key(habit.id, "2026-11-28")] = HabitDay(count: 1)
        XCTAssertEqual(data.currentStreak(for: habit, asOf: date("2026-11-29")), 7)
    }

    func testWeeklyGoalCountsScheduledDaysOnly() {
        let habit = Habit(name: "Inbox", streakGoal: StreakGoal(period: .weekly, target: 5), weekdays: weekdays)
        var data = Dataset(); data.habits = [habit]; data.settings.weekStart = .monday
        for day in ["2026-11-23", "2026-11-24", "2026-11-25", "2026-11-26", "2026-11-28"] {
            data.days[Dataset.key(habit.id, day)] = HabitDay(count: 1)
        }
        XCTAssertEqual(data.completedDays(for: habit, inWeekContaining: date("2026-11-25")), 4)
        XCTAssertEqual(data.currentStreak(for: habit, asOf: date("2026-11-29")), 0)
        data.days[Dataset.key(habit.id, "2026-11-27")] = HabitDay(count: 1)
        XCTAssertEqual(data.currentStreak(for: habit, asOf: date("2026-11-29")), 1)
    }

    func testSharedDefinitionCarriesSchedule() throws {
        let habit = Habit(name: "Inbox", weekdays: weekdays)
        let definition = SharedHabitDefinition(habit: habit, weekStart: .monday)
        try definition.validate()
        XCTAssertEqual(definition.apply(to: Habit(name: "Other")).weekdays, weekdays)
    }

    func testBackupRoundTripKeepsSchedule() throws {
        var data = Dataset(); data.initialized = true
        data.habits = [Habit(name: "Inbox", weekdays: weekdays)]
        let decoded = try Backup.decode(Backup(dataset: data).encoded())
        XCTAssertEqual(decoded.dataset.habits.first?.weekdays, weekdays)
    }
}
