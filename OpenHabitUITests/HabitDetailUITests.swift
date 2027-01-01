import XCTest

/// Opt-in real Simulator screenshots. The normal suite skips this audit.
final class LayoutAuditUITests: XCTestCase {
    private let app = XCUIApplication()
    private var directory: URL!

    func testCaptureLandscape() throws {
        guard let path = ProcessInfo.processInfo.environment["OPEN_HABIT_AUDIT_DIR"] else {
            throw XCTSkip("Opt-in phone-width audit")
        }
        directory = URL(fileURLWithPath: path)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }
        launch()
        capture("23-overview-landscape")
        app.swipeUp()
        capture("24-overview-landscape-lower")
    }

    func testCaptureInlineKeyboard() throws {
        guard let path = ProcessInfo.processInfo.environment["OPEN_HABIT_AUDIT_DIR"] else {
            throw XCTSkip("Opt-in phone-width audit")
        }
        continueAfterFailure = false
        directory = URL(fileURLWithPath: path)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        launch()
        openHabit("Drum kit practice")
        let note = app.descendants(matching: .any)["Day Note"].firstMatch
        reveal(note)
        note.tap()
        let keyboard = app.keyboards.firstMatch
        XCTAssertTrue(keyboard.waitForExistence(timeout: 5))
        RunLoop.current.run(until: Date().addingTimeInterval(1))
        capture("22-inline-note-keyboard")
        let gap = keyboard.frame.minY - note.frame.maxY
        print("INLINE_NOTE_KEYBOARD_GAP: \(gap)")
        XCTAssertGreaterThan(gap, 8)
        XCTAssertLessThan(gap, 80)
    }

    func testCaptureAccessibleLayouts() throws {
        guard let path = ProcessInfo.processInfo.environment["OPEN_HABIT_AUDIT_DIR"] else {
            throw XCTSkip("Opt-in phone-width audit")
        }
        continueAfterFailure = false
        directory = URL(fileURLWithPath: path)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        launch()
        capture("01-overview")
        app.swipeUp()
        capture("02-overview-lower")
        let longTitle = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "A longer habit title")).firstMatch
        reveal(longTitle)
        let completion = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "A longer habit title")).firstMatch
        XCTAssertGreaterThanOrEqual(longTitle.frame.minX, 20)
        XCTAssertLessThanOrEqual(completion.frame.maxX, app.frame.maxX - 20)
        app.swipeUp()
        capture("02b-shared-card")
        launch()
        app.buttons["add-habit"].tap()
        capture("03-new-habit")
        launch()
        app.buttons["Settings"].tap()
        capture("04-settings")
        let sync = app.buttons["Sync now"]
        XCTAssertTrue(sync.staticTexts["Sync now"].isHittable)
        XCTAssertLessThan(sync.frame.height, 88)
        reveal(app.buttons["Source Code"])
        capture("05-settings-lower")
        launch()
        openHabit("Drum kit practice")
        capture("06-habit-detail")
        launch()
        openHabit("A longer habit title")
        reveal(app.staticTexts["Taylor"])
        app.staticTexts["Taylor"].tap()
        capture("07-member-progress")
        let identity = app.buttons["Edit My Member Identity"]
        XCTAssertGreaterThanOrEqual(identity.frame.width, 44)
        XCTAssertGreaterThanOrEqual(identity.frame.height, 44)
        identity.tap()
        capture("08-member-identity")
    }

    func testCapturePhoneLayoutAudit() throws {
        guard let path = ProcessInfo.processInfo.environment["OPEN_HABIT_AUDIT_DIR"] else {
            throw XCTSkip("Opt-in phone-width audit")
        }
        continueAfterFailure = false
        executionTimeAllowance = 600
        directory = URL(fileURLWithPath: path)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        XCUIDevice.shared.orientation = .portrait
        launch()
        capture("01-overview")
        app.swipeUp()
        capture("02-overview-lower")
        guard ProcessInfo.processInfo.environment["OPEN_HABIT_AUDIT_DEEP"] == "1" else { return }

        launch()
        openHabit("Drum kit practice")
        capture("03-habit-detail")
        let day = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", " Completions, target ")).firstMatch
        day.press(forDuration: 0.7)
        XCTAssertTrue(app.navigationBars["Edit Habit Day"].waitForExistence(timeout: 5))
        capture("04-day-note")
        app.navigationBars["Edit Habit Day"].buttons["Cancel"].tap()
        app.swipeUp()
        capture("05-inline-note")
        app.buttons["Edit Habit"].tap()
        XCTAssertTrue(app.navigationBars["Edit Habit"].waitForExistence(timeout: 5))
        capture("06-habit-settings")
        app.buttons["habit-emoji"].tap()
        XCTAssertTrue(app.navigationBars["Choose Emoji"].waitForExistence(timeout: 5))
        capture("07-emoji-picker")
        app.navigationBars["Choose Emoji"].buttons["Cancel"].tap()
        reveal(app.buttons["Share Habit"])
        capture("08-habit-actions")
        app.buttons["Share Habit"].tap()
        XCTAssertTrue(app.navigationBars["Share Habit"].waitForExistence(timeout: 5))
        capture("09-share-setup")

        launch()
        app.buttons["add-habit"].tap()
        XCTAssertTrue(app.navigationBars["New Habit"].waitForExistence(timeout: 5))
        capture("10-new-habit")
        launch()
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        capture("11-settings")
        reveal(app.buttons["Source Code"])
        capture("12-settings-lower")
        launch()
        app.buttons["Settings"].tap()
        reveal(app.buttons["Archived Habits"])
        app.buttons["Archived Habits"].tap()
        capture("14-archived-habits")
        app.navigationBars["Archived Habits"].buttons.firstMatch.tap()
        reveal(app.buttons["Recovery Backups"])
        app.buttons["Recovery Backups"].tap()
        capture("15-recovery-backups")

        launch()
        openHabit("A longer habit title")
        reveal(app.staticTexts["Taylor"])
        capture("16-shared-members")
        app.staticTexts["Taylor"].tap()
        capture("17-member-progress")
        app.buttons["Edit My Member Identity"].tap()
        capture("18-member-identity")
        launch()
        openHabit("A longer habit title")
        app.buttons["Edit Habit"].tap()
        reveal(app.buttons["Stop Sharing"])
        capture("19-sharing-controls")
        let cancelInvitation = app.buttons["Cancel Pending Invitation 1"]
        XCTAssertGreaterThanOrEqual(cancelInvitation.frame.width, 44)
        XCTAssertGreaterThanOrEqual(cancelInvitation.frame.height, 44)

        launch(arguments: ["--preview-join"])
        capture("20-join-identity")
        app.textFields.firstMatch.tap()
        app.textFields.firstMatch.typeText("Alex")
        app.buttons["join-continue"].tap()
        capture("21-join-tracking")
    }

    private func launch(arguments: [String] = ["--layout-audit"]) {
        app.terminate()
        app.launchArguments = arguments
        app.launch()
        XCTAssertTrue(app.navigationBars.firstMatch.waitForExistence(timeout: 5))
    }

    private func openHabit(_ name: String) {
        let title = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", name)).firstMatch
        reveal(title)
        title.tap()
        XCTAssertTrue(app.navigationBars["Habit Detail"].waitForExistence(timeout: 5))
    }

    private func reveal(_ element: XCUIElement) {
        for _ in 0..<8 where !element.isHittable { app.swipeUp() }
        XCTAssertTrue(element.isHittable, app.debugDescription)
    }

    private func capture(_ name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        try! screenshot.pngRepresentation.write(to: directory.appendingPathComponent(name + ".png"))
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}

final class HabitDetailUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        #if !targetEnvironment(simulator)
        throw XCTSkip("Habit Detail UI tests run on Simulator.")
        #endif
    }

    func testCompactOverviewPersistsAndKeepsCompletionAndDetailActions() {
        app.launch()
        let compact = app.segmentedControls["overview-layout"].buttons["Compact"]
        XCTAssertTrue(compact.waitForExistence(timeout: 5))
        compact.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5)).tap()
        XCTAssertTrue(compact.isSelected)
        XCTAssertGreaterThan(app.scrollViews.firstMatch.frame.maxY, compact.frame.maxY,
                             "Habit content should extend behind the floating switcher")
        let completion = app.buttons["complete-00000000-0000-0000-0000-000000000001"]
        makeHittable(completion)
        let original = completion.label
        completion.tap()
        XCTAssertNotEqual(completion.label, original)
        completion.tap()
        XCTAssertEqual(completion.label, original)
        let history = app.buttons["history-00000000-0000-0000-0000-000000000001"]
        history.tap()
        XCTAssertTrue(app.navigationBars["Habit Detail"].waitForExistence(timeout: 5))
        app.navigationBars["Habit Detail"].buttons.firstMatch.tap()
        XCTAssertTrue(compact.waitForExistence(timeout: 5))
        XCTAssertTrue(compact.isSelected)
        XCTAssertEqual(completion.label, original, "Opening history must not log a Completion")
        app.terminate()
        app.launch()
        XCTAssertTrue(compact.waitForExistence(timeout: 5))
        XCTAssertTrue(compact.isSelected, "The view selection should survive relaunch")
        app.segmentedControls["overview-layout"].buttons["Details"].tap()
        XCTAssertTrue(app.segmentedControls["overview-layout"].buttons["Details"].isSelected)
    }

    func testOverviewSwitcherHidesScrollingDownAndReturnsScrollingUp() {
        app.launch()
        let picker = app.segmentedControls["overview-layout"]
        XCTAssertTrue(picker.waitForExistence(timeout: 5))
        let details = picker.buttons["Details"]
        details.tap()
        XCTAssertTrue(details.isSelected)
        app.scrollViews.firstMatch.swipeUp()
        capture("overview-switcher-scrolled-down")
        XCTAssertTrue(picker.waitForNonExistence(timeout: 3), app.debugDescription)
        app.scrollViews.firstMatch.swipeDown()
        XCTAssertTrue(picker.waitForExistence(timeout: 3), "Scrolling up should restore the switcher")
        XCTAssertTrue(details.isSelected, "Scrolling should not change the chosen layout")
        app.terminate()
        app.launch()
        XCTAssertTrue(picker.waitForExistence(timeout: 5), "The switcher should start visible after relaunch")
    }

    func testCreatingHabitReturnsToTopAndKeepsNewestHabitFirst() {
        app.launch()
        app.swipeUp()
        app.buttons["add-habit"].tap()
        let name = "Morning stretch \(UUID().uuidString.prefix(8))"
        let field = app.textFields["habit-name"]
        XCTAssertTrue(field.waitForExistence(timeout: 3))
        field.tap()
        field.typeText(name)
        app.buttons["save-habit"].tap()
        XCTAssertTrue(app.navigationBars["New Habit"].waitForNonExistence(timeout: 5))

        let created = app.buttons.matching(NSPredicate(format: "label ENDSWITH %@", ", " + name)).firstMatch
        let existing = app.buttons["complete-00000000-0000-0000-0000-000000000001"]
        XCTAssertTrue(created.waitForExistence(timeout: 3), app.debugDescription)
        XCTAssertTrue(created.isHittable, "The new Habit should be visible without scrolling")
        XCTAssertLessThan(created.frame.minY, existing.frame.minY)
        capture("New Habit at the top")

        app.terminate()
        app.launch()
        XCTAssertTrue(created.waitForExistence(timeout: 3), app.debugDescription)
        XCTAssertTrue(created.isHittable)
        XCTAssertLessThan(created.frame.minY, existing.frame.minY, "The new order should survive relaunch")
    }

    func testWholeHabitCardOpensQuickActionsWithoutArchiveOrDelete() {
        app.launch()

        let title = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", ", Exercise,")).firstMatch
        let completion = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Exercise, ")).firstMatch
        let history = app.descendants(matching: .any)["View Exercise history"].firstMatch
        makeHittable(title)
        makeHittable(history)
        makeHittable(completion)
        let originalCompletions = completion.label

        let padding = app.coordinate(withNormalizedOffset: .zero).withOffset(
            CGVector(dx: title.frame.minX - 9, dy: title.frame.minY + 10)
        )
        let targets = [
            title.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)),
            completion.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)),
            history.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)),
            padding
        ]
        for target in targets {
            target.press(forDuration: 1)
            let addNote = app.buttons["Add today’s note"]
            XCTAssertTrue(addNote.waitForExistence(timeout: 3), app.debugDescription)
            XCTAssertTrue(app.buttons["Mark yesterday complete"].exists)
            XCTAssertFalse(app.buttons["Undo latest Completion today"].exists)
            XCTAssertFalse(app.buttons["Mark today complete"].exists)
            XCTAssertTrue(app.buttons["Edit Habit"].exists)
            XCTAssertFalse(app.buttons["Archive Habit"].exists)
            XCTAssertFalse(app.buttons["Delete Habit"].exists)
            app.navigationBars.firstMatch.tap()
            XCTAssertTrue(addNote.waitForNonExistence(timeout: 3), app.debugDescription)
            XCTAssertEqual(completion.label, originalCompletions, "Long pressing must not change Completions")
        }

        completion.tap()
        XCTAssertNotEqual(completion.label, originalCompletions, "A normal tap must still change Completions")
        completion.tap()
        XCTAssertEqual(completion.label, originalCompletions)
        title.tap()
        XCTAssertTrue(app.navigationBars["Habit Detail"].waitForExistence(timeout: 3), app.debugDescription)
    }

    func testHabitCardHistoryTapsOpenDetailWithoutChangingCompletions() {
        app.launch()
        let history = app.buttons["history-00000000-0000-0000-0000-000000000001"]
        let completion = app.buttons["complete-00000000-0000-0000-0000-000000000001"]
        makeHittable(history)
        let originalCompletions = completion.label

        // Canvas cells, labels, and gaps should all belong to the same navigation button.
        for point in [CGVector(dx: 0.5, dy: 0.5), CGVector(dx: 0.85, dy: 0.8), CGVector(dx: 0.05, dy: 0.4)] {
            history.coordinate(withNormalizedOffset: point).tap()
            XCTAssertTrue(app.navigationBars["Habit Detail"].waitForExistence(timeout: 3), app.debugDescription)
            app.navigationBars["Habit Detail"].buttons.firstMatch.tap()
            makeHittable(history)
            XCTAssertEqual(completion.label, originalCompletions, "Opening history must not log a Completion")
        }
    }

    func testSharedDetailEndsWithMembersAndKeepsSharingInSettings() {
        app.launchArguments = ["--preview-shared-detail"]
        app.launch()
        let exercise = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", ", Exercise,")).firstMatch
        makeHittable(exercise)
        exercise.tap()

        let day = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", " together. ")).firstMatch
        let note = app.descendants(matching: .any)["Day Note"].firstMatch
        let members = app.staticTexts["Members"].firstMatch
        makeHittable(day)
        XCTAssertFalse(app.buttons.matching(NSPredicate(format: "label CONTAINS %@", " Completions, target ")).firstMatch.exists,
                       "Shared Habits show the Together Chart instead of the Month Calendar")
        let editDay = app.buttons["Edit My Day"]
        makeHittable(editDay)
        editDay.tap()
        XCTAssertTrue(app.navigationBars["Edit Habit Day"].waitForExistence(timeout: 3), app.debugDescription)
        app.navigationBars["Edit Habit Day"].buttons["Cancel"].tap()
        XCTAssertTrue(app.navigationBars["Edit Habit Day"].waitForNonExistence(timeout: 5))
        XCTAssertFalse(note.exists, "Shared Habits edit Day Notes only through Edit My Day")
        XCTAssertTrue(app.buttons["shared-day-complete"].exists, "The Share Bar card logs the selected day like the Overview")
        makeHittable(members)
        XCTAssertLessThan(day.frame.minY, members.frame.minY)
        XCTAssertFalse(app.staticTexts["Invitations"].exists)
        XCTAssertFalse(app.buttons["Invite a Member"].exists)
        XCTAssertFalse(app.buttons["Stop Sharing"].exists)
        XCTAssertFalse(app.staticTexts["Empty"].exists, "The Full Completion Grid and its legend are gone")

        app.buttons["Edit Habit"].tap()
        XCTAssertTrue(app.navigationBars["Edit Habit"].waitForExistence(timeout: 3))
        let invitations = app.staticTexts["Invitations"]
        for _ in 0..<8 where !invitations.exists { app.swipeUp() }
        XCTAssertTrue(invitations.exists)
        XCTAssertTrue(app.buttons["Invite a Member"].exists)
        XCTAssertTrue(app.buttons["Stop Sharing"].exists)
    }

    func testSharedMemberCanStillLeaveFromSettings() {
        app.launchArguments = ["--preview-shared-member-detail"]
        app.launch()
        let exercise = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", ", Exercise,")).firstMatch
        makeHittable(exercise)
        exercise.tap()

        XCTAssertTrue(app.staticTexts["Members"].exists)
        XCTAssertFalse(app.buttons["Leave Shared Habit"].exists)
        app.buttons["Sharing Settings"].tap()
        XCTAssertTrue(app.navigationBars["Sharing Settings"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Leave Shared Habit"].exists)
    }

    func testCaptureUIGlossary() throws {
        guard ProcessInfo.processInfo.environment["GENERATE_UI_GLOSSARY"] == "1" else {
            throw XCTSkip("Opt-in screenshots for docs/ui-glossary.md")
        }
        executionTimeAllowance = 600
        app.launch()
        let title = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", ", Exercise,")).firstMatch
        let history = app.buttons["history-00000000-0000-0000-0000-000000000001"]
        makeHittable(history)
        capture("glossary-overview")

        title.tap()
        XCTAssertTrue(app.navigationBars["Habit Detail"].waitForExistence(timeout: 3))
        capture("glossary-habit-detail")
        let date = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", " Completions, target ")).firstMatch
        makeHittable(date)
        date.press(forDuration: 1)
        XCTAssertTrue(app.navigationBars["Edit Habit Day"].waitForExistence(timeout: 3), app.debugDescription)
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 3))
        capture("glossary-day-note-sheet")
        app.navigationBars["Edit Habit Day"].buttons["Cancel"].tap()
        XCTAssertTrue(app.navigationBars["Edit Habit Day"].waitForNonExistence(timeout: 5))

        makeHittable(app.descendants(matching: .any)["Day Note"].firstMatch)
        app.swipeUp()
        capture("glossary-inline-note")
        app.buttons["Edit Habit"].tap()
        XCTAssertTrue(app.navigationBars["Edit Habit"].waitForExistence(timeout: 3), app.debugDescription)
        capture("glossary-habit-settings")
        app.buttons["habit-emoji"].tap()
        XCTAssertTrue(app.navigationBars["Choose Emoji"].waitForExistence(timeout: 3))
        capture("glossary-emoji-picker")
        app.navigationBars["Choose Emoji"].buttons["Cancel"].tap()
        XCTAssertTrue(app.navigationBars["Choose Emoji"].waitForNonExistence(timeout: 5))
        app.collectionViews.firstMatch.swipeUp()
        makeHittable(app.buttons["Share Habit"])
        capture("glossary-habit-actions")
        app.buttons["Share Habit"].tap()
        XCTAssertTrue(app.navigationBars["Share Habit"].waitForExistence(timeout: 3))
        capture("glossary-share-setup")
        app.navigationBars["Share Habit"].buttons["Cancel"].tap()
        XCTAssertTrue(app.navigationBars["Share Habit"].waitForNonExistence(timeout: 5))
        app.navigationBars["Edit Habit"].buttons["Cancel"].tap()
        XCTAssertTrue(app.navigationBars["Edit Habit"].waitForNonExistence(timeout: 5))

        app.navigationBars["Habit Detail"].buttons.firstMatch.tap()
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 3))
        capture("glossary-app-settings")
        app.buttons["Done"].tap()

        makeHittable(history)
        history.press(forDuration: 1)
        XCTAssertTrue(app.buttons["Add today’s note"].waitForExistence(timeout: 3), app.debugDescription)
        XCTAssertTrue(app.buttons["Edit Habit"].exists)
        XCTAssertTrue(app.buttons["Mark yesterday complete"].exists)
        XCTAssertFalse(app.buttons["Undo latest Completion today"].exists)
        XCTAssertFalse(app.buttons["Mark today complete"].exists)
        XCTAssertFalse(app.buttons["Archive Habit"].exists)
        XCTAssertFalse(app.buttons["Delete Habit"].exists)
        capture("glossary-quick-actions")
    }

    func testCalendarTapCyclesCompletionsAndHoldOpensDayNote() {
        app.launch()
        app.segmentedControls["overview-layout"].buttons["Details"].tap()

        let exercise = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", ", Exercise,")).firstMatch
        makeHittable(exercise)
        exercise.tap()

        // On the 1st, yesterday is in a month the calendar isn't showing, so use today.
        let isFirstOfMonth = Calendar.current.component(.day, from: Date()) == 1
        let day = Calendar.current.date(byAdding: .day, value: isFirstOfMonth ? 0 : -1, to: Date())!
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        let date = formatter.string(from: day)
        let calendarDate = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", date + ",")).firstMatch
        makeHittable(calendarDate)
        let completionsBeforeTap = Int(calendarDate.label.split(separator: ",")[1].split(separator: " ")[0])!
        let completionsAfterTap = completionsBeforeTap >= 1 ? 0 : completionsBeforeTap + 1

        calendarDate.tap()
        XCTAssertTrue(calendarDate.label.contains(", \(completionsAfterTap) Completions,"))
        XCTAssertFalse(app.keyboards.firstMatch.exists)
        XCTAssertFalse(app.buttons["Go to today"].exists)

        calendarDate.tap()
        let completionsAfterSecondTap = completionsAfterTap >= 1 ? 0 : completionsAfterTap + 1
        XCTAssertTrue(calendarDate.label.contains(", \(completionsAfterSecondTap) Completions,"))

        calendarDate.press(forDuration: 1)
        XCTAssertTrue(app.navigationBars["Edit Habit Day"].waitForExistence(timeout: 3), app.debugDescription)
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 3), app.debugDescription)
        XCTAssertFalse(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", " / 500")).firstMatch.exists)
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.navigationBars["Edit Habit Day"].waitForNonExistence(timeout: 5), app.debugDescription)
        XCTAssertTrue(calendarDate.label.contains(", \(completionsAfterSecondTap) Completions,"))

        let note = app.descendants(matching: .any)["Day Note"].firstMatch
        makeHittable(note)
        note.tap()
        let keyboard = app.keyboards.firstMatch
        XCTAssertTrue(keyboard.waitForExistence(timeout: 3), app.debugDescription)
        let deadline = Date().addingTimeInterval(3)
        while note.frame.maxY >= keyboard.frame.minY - 8 && Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        XCTAssertLessThan(note.frame.maxY, keyboard.frame.minY - 8)
        XCTAssertLessThan(keyboard.frame.minY - note.frame.maxY, 80)
        let settledNoteY = note.frame.minY
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        XCTAssertLessThan(abs(note.frame.minY - settledNoteY), 8)
        XCTAssertFalse(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", " / 500")).firstMatch.exists)
    }

    private func makeHittable(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: 3), app.debugDescription, file: file, line: line)
        for _ in 0..<10 where !element.isHittable { app.swipeUp() }
        XCTAssertTrue(element.isHittable, app.debugDescription, file: file, line: line)
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
