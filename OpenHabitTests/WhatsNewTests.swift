import XCTest
@testable import OpenHabit

final class WhatsNewTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "WhatsNewTests"
    private let releases = [
        Release(version: "1.10", highlights: [highlight("Ten")]),
        Release(version: "1.9", highlights: [highlight("Nine"), highlight("Nine on iOS 18", minimumOS: 18)]),
        Release(version: "1.7", highlights: [highlight("Seven on iOS 18", minimumOS: 18)])
    ]
    private static func highlight(_ title: String, minimumOS: Int = 17) -> Highlight {
        Highlight(title: title, text: "", steps: "", clip: "", minimumOS: minimumOS)
    }

    override func setUp() {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    private func unseen(_ current: String, hasData: Bool = true, system: Int = 18) -> [String] {
        WhatsNew.unseen(in: releases, current: current, system: system, hasData: hasData, defaults: defaults).map(\.version)
    }

    func testNewInstallSeesNothingUntilItsNextRelease() {
        XCTAssertEqual(unseen("1.9", hasData: false), [])
        // The first launch created the store, so later launches have data.
        XCTAssertEqual(unseen("1.9"), [])
        XCTAssertEqual(unseen("1.10"), ["1.10"])
    }

    func testUpdateFromAVersionThatRecordedNothing() {
        XCTAssertEqual(unseen("1.7"), ["1.7"])
        // Still waiting, because nothing showed it yet.
        XCTAssertEqual(unseen("1.7"), ["1.7"])
        WhatsNew.markSeen("1.7", defaults: defaults)
        XCTAssertEqual(unseen("1.7"), [])
    }

    func testSkippedReleasesComeNewestFirstAndCompareNumerically() {
        WhatsNew.markSeen("1.7", defaults: defaults)
        XCTAssertEqual(unseen("1.8"), [])
        XCTAssertEqual(unseen("1.9"), ["1.9"])
        XCTAssertEqual(unseen("1.10.1"), ["1.10", "1.9"])
    }

    func testOlderSystemsSkipHighlightsTheyCannotUse() {
        XCTAssertEqual(unseen("1.10", system: 17), ["1.10", "1.9"])
        XCTAssertEqual(WhatsNew.available(releases, system: 17).map { $0.highlights.map(\.title) }, [["Ten"], ["Nine"]])
    }

    func testEveryHighlightHasItsClip() {
        for release in WhatsNew.releases {
            for highlight in release.highlights {
                XCTAssertNotNil(Bundle.main.url(forResource: highlight.clip, withExtension: "mp4"), "\(release.version): \(highlight.clip)")
            }
        }
    }
}
