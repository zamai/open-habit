import XCTest

final class WhatsNewUITests: XCTestCase {
    /// The launch argument overrides the stored version, as if the person last used that one.
    private func launch(lastSeen version: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-whatsNewSeenVersion", version]
        app.launch()
        return app
    }

    func testUpdateShowsEachFeatureOnceAndSettingsReopensIt() {
        let app = launch(lastSeen: "1.6")
        XCTAssertTrue(app.staticTexts["Today widget"].waitForExistence(timeout: 10), app.debugDescription)
        attach(app, "What's New, first feature")
        let next = app.buttons["whats-new-next"]
        XCTAssertEqual(next.label, "Next")
        next.tap()
        XCTAssertTrue(app.staticTexts["Dark app icon"].waitForExistence(timeout: 5))
        XCTAssertEqual(next.label, "Done")
        attach(app, "What's New, last feature")
        next.tap()
        XCTAssertTrue(app.buttons["Settings"].waitForExistence(timeout: 5))

        app.buttons["Settings"].tap()
        let row = app.buttons["What’s New"]
        for _ in 0..<4 where !row.isHittable { app.swipeUp() }
        row.tap()
        XCTAssertTrue(app.staticTexts["Today widget"].waitForExistence(timeout: 5))
    }

    func testNothingNewOpensTheOverview() {
        let app = launch(lastSeen: "99")
        XCTAssertTrue(app.buttons["add-habit"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["whats-new-next"].waitForExistence(timeout: 3))
    }

    private func attach(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
