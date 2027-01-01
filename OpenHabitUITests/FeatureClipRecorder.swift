import XCTest

/// Performs each feature on the Home Screen while scripts/clips/record.sh records the Simulator.
/// Only that script runs these; they need its throwaway Simulator and English.
final class FeatureClipRecorder: XCTestCase {
    private let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    private var marks = ""

    override func setUpWithError() throws {
        continueAfterFailure = false
        try XCTSkipUnless(ProcessInfo.processInfo.environment["CLIP_DIR"] != nil, "Run scripts/clips/record.sh")
    }
    override func tearDown() {
        guard let directory = ProcessInfo.processInfo.environment["CLIP_DIR"] else { return }
        try? marks.write(toFile: "\(directory)/marks.txt", atomically: true, encoding: .utf8)
    }

    /// Keeps the next seconds of the recording. Everything outside these windows is waiting, and is cut.
    private func keep(_ seconds: Double) { marks += "\(Date().timeIntervalSince1970) \(seconds)\n" }
    private func tap(_ element: XCUIElement, keep seconds: Double) {
        XCTAssertTrue(element.waitForExistence(timeout: 10), home.debugDescription)
        keep(seconds)
        element.tap()
    }
    private func goToOpenHabitPage() {
        XCUIDevice.shared.press(.home)
        sleep(1)
        if !home.icons["Open Habit"].firstMatch.isHittable { home.swipeLeft(); sleep(1) }
    }
    private func openEditMenu() {
        keep(2.4)
        home.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.62)).press(forDuration: 1.4)
        tap(home.buttons["Edit"].firstMatch, keep: 1.5)
    }

    /// Seeds sample Habits and takes the test runner's icon off the Home Screen.
    func testPrepare() {
        let app = XCUIApplication()
        app.launchArguments = ["--website-demo"]
        app.launch()
        sleep(2)
        goToOpenHabitPage()
        let runner = home.icons.matching(NSPredicate(format: "label BEGINSWITH 'OpenHabitUITests'")).firstMatch
        guard runner.waitForExistence(timeout: 3) else { return }
        runner.press(forDuration: 1.5)
        home.buttons["Remove App"].firstMatch.tap()
        let remove = home.buttons["Remove from Home Screen"].firstMatch
        XCTAssertTrue(remove.waitForExistence(timeout: 5), home.debugDescription)
        remove.tap()
    }

    func testTodayWidget() {
        goToOpenHabitPage()
        openEditMenu()
        tap(home.buttons["Add Widget"].firstMatch, keep: 0.9)
        let search = home.searchFields.matching(NSPredicate(format: "placeholderValue CONTAINS 'Widgets'")).firstMatch
        tap(search, keep: 2.4)
        search.typeText("Open Habit")
        tap(home.cells.containing(NSPredicate(format: "label CONTAINS 'Open Habit'")).firstMatch, keep: 1.6)
        let add = home.buttons.matching(NSPredicate(format: "label CONTAINS 'Add Widget'")).firstMatch
        XCTAssertTrue(add.waitForExistence(timeout: 10))
        // The medium Today Widget is the last of five pages.
        for _ in 0..<4 { keep(0.9); home.swipeLeft(velocity: .fast) }
        tap(add, keep: 2.2)
        tap(home.buttons["Done"].firstMatch, keep: 1.6)
        let tiles = home.buttons.matching(NSPredicate(format: "label CONTAINS 'Completions, Daily Target'"))
        XCTAssertTrue(tiles.firstMatch.waitForExistence(timeout: 10), home.debugDescription)
        for index in [0, 2, 3, 4] { tap(tiles.element(boundBy: index), keep: 1.3) }
        keep(2)
        sleep(3)
    }

    /// Runs after testTodayWidget, so the widget changes with the icon.
    func testDarkIcon() {
        goToOpenHabitPage()
        openEditMenu()
        tap(home.buttons["Customize"].firstMatch, keep: 1.8)
        tap(home.buttons["Dark"].firstMatch, keep: 2.2)
        sleep(1)
        keep(3.5)
        home.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        sleep(4)
    }
}
