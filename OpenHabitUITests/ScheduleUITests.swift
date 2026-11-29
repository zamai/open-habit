import XCTest

/// End to end: a Habit scheduled on specific days rests on the others.
final class ScheduleUITests: XCTestCase {
    private let app = XCUIApplication()

    func testScheduledHabitRestsTodayLogsBonusDayAndReturnsToEveryDay() {
        continueAfterFailure = false
        app.launch()
        XCTAssertTrue(app.buttons["add-habit"].waitForExistence(timeout: 10))
        app.buttons["add-habit"].tap()

        let name = "Rest test " + UUID().uuidString.prefix(6)
        let nameField = app.textFields["habit-name"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText(name)

        // Specific days starts on weekdays; make sure today is a rest day whatever today is.
        let mode = app.segmentedControls["schedule-mode"]
        for _ in 0..<8 where !mode.isHittable { app.swipeUp() }
        mode.buttons["Specific days"].tap()
        let today = Calendar.current.component(.weekday, from: Date())
        let todayChip = app.buttons["weekday-\(today)"]
        XCTAssertTrue(todayChip.waitForExistence(timeout: 5), app.debugDescription)
        if todayChip.isSelected { todayChip.tap() }
        XCTAssertFalse(todayChip.isSelected)
        XCTAssertTrue(app.buttons["schedule-weekdays"].exists)
        attach("Editor with specific days")
        app.buttons["save-habit"].tap()

        // Overview: the Habit waits under Rest today with no Completion Button.
        let rest = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", "\(name), rest day today")).firstMatch
        XCTAssertTrue(app.descendants(matching: .any)["rest-today"].waitForExistence(timeout: 5), app.debugDescription)
        // Rest cards sit below today's Habits in a lazy grid, so scroll them into view.
        for _ in 0..<8 where !(rest.exists && rest.isHittable) { app.swipeUp() }
        XCTAssertTrue(rest.isHittable, app.debugDescription)
        XCTAssertFalse(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "\(name), 0 Completions")).firstMatch.exists)
        attach("Overview rest today")

        // Habit Detail: today can still be logged as a bonus day.
        let card = app.buttons.matching(NSPredicate(format: "label CONTAINS %@ AND label CONTAINS %@", name, "Schedule")).firstMatch
        card.tap()
        XCTAssertTrue(app.descendants(matching: .any)["habit-schedule"].waitForExistence(timeout: 5), app.debugDescription)
        let key = Self.key(Date())
        let tile = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "\(key), rest day, 0 Completions")).firstMatch
        XCTAssertTrue(tile.waitForExistence(timeout: 5), app.debugDescription)
        tile.tap()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "\(key), rest day, 1 Completions")).firstMatch
            .waitForExistence(timeout: 5), app.debugDescription)
        attach("Detail bonus day")

        // Back to Every day: the Completion Button returns on the overview.
        app.buttons["Edit Habit"].tap()
        let editMode = app.segmentedControls["schedule-mode"]
        for _ in 0..<8 where !editMode.isHittable { app.swipeUp() }
        editMode.buttons["Every day"].tap()
        XCTAssertFalse(app.buttons["weekday-\(today)"].exists)
        app.buttons["save-habit"].tap()
        XCTAssertFalse(app.descendants(matching: .any)["habit-schedule"].waitForExistence(timeout: 2))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        let button = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "\(name), 1 Completions")).firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 5), app.debugDescription)
        XCTAssertFalse(rest.exists)
    }

    private static func key(_ date: Date) -> String {
        let c = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }

    private func attach(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
