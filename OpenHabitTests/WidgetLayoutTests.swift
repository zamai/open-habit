import XCTest
import SwiftUI
import WidgetKit
import OpenHabitCore
@testable import OpenHabit

final class WidgetLayoutTests: XCTestCase {
    @MainActor func testCompactHabitCardsKeepSquareGeometryAndEqualMargins() throws {
        let now = try XCTUnwrap(LocalDay.date("2026-10-20"))
        var data = Dataset()
        data.settings.weekStart = .sunday
        let habit = Habit(name: "A habit with a longer title", emoji: "📖", color: .purple,
                          streakGoal: StreakGoal(period: .weekly, target: 3))
        for side: CGFloat in [133, 146, 169.5, 174, 188, 273] {
            let layout = CompactHabitCardLayout(side: side)
            XCTAssertGreaterThanOrEqual(layout.sectionGap, 8)
            XCTAssertEqual(28 + 44 + layout.sectionGap + layout.gridHeight, side, accuracy: 0.001)
            XCTAssertEqual(layout.contentWidth + 28, side, accuracy: 0.001)
            for appearance in [ColorScheme.light, .dark] {
                let renderer = ImageRenderer(content:
                    CompactHabitCard(habit: habit, data: data, now: now, sharedMemberCount: 3, open: {}, complete: {})
                        .frame(width: side, height: side).environment(\.colorScheme, appearance))
                renderer.scale = 2
                let image = try XCTUnwrap(renderer.uiImage)
                XCTAssertEqual(image.size.width, side, accuracy: 0.5)
                XCTAssertEqual(image.size.height, side, accuracy: 0.5)
            }
        }
    }

    @MainActor func testHabitCardsAlignCompletionWithHistoryAndCollapseEmptyDetails() throws {
        let end = try XCTUnwrap(LocalDay.date("2026-10-19"))
        var data = Dataset()
        data.settings.weekStart = .monday
        let habit = Habit(name: "Read", emoji: "📖", color: .purple)

        func render(_ habit: Habit, width: CGFloat) throws -> UIImage {
            let renderer = ImageRenderer(content:
                HabitCard(habit: habit, data: data, now: end, sharedMemberCount: nil, open: {}, complete: {})
                    .frame(width: width)
                    .environment(\.colorScheme, .light)
                    .environment(\.locale, Locale(identifier: "en_US")))
            renderer.scale = 1
            return try XCTUnwrap(renderer.uiImage)
        }

        // Card widths after the Overview's 20-point margins, across iPhone widths.
        for width: CGFloat in [335, 350, 353, 362, 374, 380, 388, 390, 400, 600] {
            let compact = try render(habit, width: width)
            let pixels = try rgbaPixels(compact)
            func coloredRightEdge(in rows: Range<Int>) throws -> Int {
                let edge = (Int(width / 2)..<Int(width - 18)).last { x in
                    rows.contains { y in
                        let offset = (y * compact.cgImage!.width + x) * 4
                        let channels = pixels[offset..<(offset + 3)]
                        return Int(channels.max()!) - Int(channels.min()!) > 8
                    }
                }
                return try XCTUnwrap(edge)
            }
            let buttonEdge = try coloredRightEdge(in: 22..<70)
            let calendarEdge = try coloredRightEdge(in: (Int(compact.size.height) - 100)..<(Int(compact.size.height) - 20))
            XCTAssertLessThanOrEqual(abs(buttonEdge - calendarEdge), 2, "Width \(width)")
            XCTAssertLessThanOrEqual(abs(calendarEdge - Int(width - 19)), 1,
                                     "The grid must fill the card, not just match an inset button")

            var described = habit
            described.detail = "Five pages, every day."
            XCTAssertGreaterThan(try render(described, width: width).size.height, compact.size.height)
            described.streakGoal = StreakGoal(period: .daily)
            XCTAssertGreaterThan(try render(described, width: width).size.height, compact.size.height)

            var whitespace = habit
            whitespace.detail = "  \n "
            XCTAssertEqual(try render(whitespace, width: width).size.height, compact.size.height)

            let attachment = XCTAttachment(image: compact)
            attachment.name = "Compact Habit Card \(Int(width))"
            attachment.lifetime = .keepAlways
            add(attachment)
        }
    }

    func testCompactHistoryFitsWholeMonthsAtNarrowAndWidePhoneWidths() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2
        let end = try XCTUnwrap(LocalDay.date("2026-09-29"))
        // Phone width minus Overview padding, Habit Card padding, and weekday labels.
        for (width, expectedMonths) in [(CGFloat(270), [6, 7, 8, 9]), (CGFloat(320), [5, 6, 7, 8, 9])] {
            let layout = CompactHistoryLayout(width: width, end: end, calendar: calendar)
            XCTAssertEqual(layout.months.map { calendar.component(.month, from: $0) }, expectedMonths)
            XCTAssertEqual(layout.width, width, accuracy: 0.001)
            XCTAssertGreaterThanOrEqual(layout.tileSide, 11, "Fill the width without squeezing day squares")
            XCTAssertEqual(calendar.component(.weekday, from: layout.dates[0]), 2)
            XCTAssertEqual(LocalDay.string(try XCTUnwrap(layout.dates.last)), "2026-10-04")
            XCTAssertTrue(layout.dates.contains(calendar.startOfDay(for: end)))
            XCTAssertTrue(layout.months.allSatisfy { calendar.component(.day, from: $0) == 1 && $0 <= end })
        }
    }

    @MainActor func testCompactHistoryMonthLabelsDoNotOverlapOrClipAtMonthBoundaries() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US")
        let font = UIFont.systemFont(ofSize: 12)
        for weekStart in [1, 2] {
            calendar.firstWeekday = weekStart
            for month in 1...12 {
                for day in [1, 15, 28] {
                    let end = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 14)))
                    for width in stride(from: CGFloat(200), through: 400, by: 10) {
                        let layout = CompactHistoryLayout(width: width, end: end, calendar: calendar)
                        var previousRight: CGFloat = -8
                        for date in layout.months {
                            let label = calendar.shortMonthSymbols[calendar.component(.month, from: date) - 1]
                            let labelWidth = (label as NSString).size(withAttributes: [.font: font]).width
                            let x = layout.labelX(for: date, width: labelWidth)
                            XCTAssertGreaterThanOrEqual(x, previousRight + 8, "\(end), width \(width), \(label)")
                            XCTAssertLessThanOrEqual(x + labelWidth, layout.width + 0.01)
                            previousRight = x + labelWidth
                        }
                        XCTAssertEqual(layout.width, width, accuracy: 0.001)
                    }
                }
            }
        }
    }

    @MainActor func testCaptureSharedHabitGlossary() throws {
        guard ProcessInfo.processInfo.environment["GENERATE_UI_GLOSSARY"] == "1" else {
            throw XCTSkip("Opt-in screenshot for docs/ui-glossary.md")
        }
        let habit = Habit(name: "Exercise", emoji: "🏃", target: 3)
        let definition = SharedHabitDefinition(habit: habit, weekStart: .monday)
        let owner = SharedMember(name: "Taylor", colorIndex: 0, role: .owner)
        let friend = SharedMember(name: "Marta", colorIndex: 1, role: .member)
        let membership = SharedHabitMembership(
            sharedHabitID: definition.id, localHabitID: habit.id, memberID: owner.id, role: .owner,
            visibleFromDay: nil, zoneName: "Preview", zoneOwnerName: "Preview", shareRecordName: "Preview"
        )
        let state = SharedHabitState(membership: membership, snapshot: SharedHabitSnapshot(
            definition: definition, members: [owner, friend], invitations: [SharedInvitation(id: "preview")]
        ))
        let view = SharedHabitMembersSection(state: state)
            .environment(AppModel())
            .tint(.green)
            .padding(22)
            .frame(width: 390, height: 240, alignment: .top)
            .background(Color(.systemGroupedBackground))
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        let image = try XCTUnwrap(renderer.uiImage)
        let attachment = XCTAttachment(image: image)
        attachment.name = "glossary-sharing"
        attachment.lifetime = .keepAlways
        add(attachment)

        let controls = SharedHabitSharingControls(state: state)
            .environment(AppModel())
            .tint(.green)
            .padding(22)
            .frame(width: 390, height: 440, alignment: .top)
            .background(Color(.systemGroupedBackground))
        let controlsRenderer = ImageRenderer(content: controls)
        controlsRenderer.scale = 2
        let controlsImage = try XCTUnwrap(controlsRenderer.uiImage)
        let controlsAttachment = XCTAttachment(image: controlsImage)
        controlsAttachment.name = "glossary-sharing-controls"
        controlsAttachment.lifetime = .keepAlways
        add(controlsAttachment)
    }

    @MainActor func testCompletionGlyphStatesRender() throws {
        let view = HStack(spacing: 20) {
            CompletionGlyph(count: 0, target: 1, color: .orange)
            CompletionGlyph(count: 0, target: 8, color: .blue)
            CompletionGlyph(count: 3, target: 8, color: .blue)
            CompletionGlyph(count: 8, target: 8, color: .blue)
        }
        .padding(12)
        .background(Color.white)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 3
        let image = try XCTUnwrap(renderer.uiImage)
        XCTAssertGreaterThan(try coloredPixelCount(image), 500)
        let attachment = XCTAttachment(image: image)
        attachment.name = "Completion glyph states"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor func testAllWidgetSizesRender() throws {
        let cases: [(name: String, size: CGSize, rows: Int?)] = [
            ("One Habit widget", CGSize(width: 164, height: 164), nil),
            ("Three Habits widget", CGSize(width: 350, height: 164), 3),
            ("Six Habits widget", CGSize(width: 350, height: 354), 6)
        ]
        // The Home Screen's appearance is the opposite of the app's, so each render proves the setting wins.
        for appearance in [Appearance.light, .dark] {
            let entry = HabitEntry.example.with(appearance)
            let dark = appearance == .dark
            for item in cases {
                let view = HabitWidgetContent(entry: entry, compactRows: item.rows)
                    .frame(width: item.size.width, height: item.size.height)
                    .environment(\.colorScheme, dark ? .light : .dark)
                    .background(dark ? Color.black : Color.white)
                let renderer = ImageRenderer(content: view)
                renderer.scale = 3
                let image = try XCTUnwrap(renderer.uiImage)
                XCTAssertEqual(image.size, item.size)
                try assertVisibleContent(image, minimumHabitRows: item.rows ?? 1, background: dark ? 0 : 255)
                // Text and the today outline follow the appearance: dark ink on light, light ink on dark.
                XCTAssertGreaterThan(try inkPixels(image, onLight: !dark), 1000, "\(item.name), \(appearance)")
                let name = "\(item.name) \(appearance)"
                let attachment = XCTAttachment(image: image)
                attachment.name = name
                attachment.lifetime = .keepAlways
                add(attachment)
                let size = item.rows == nil ? "small" : item.rows == 3 ? "medium" : "large"
                let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(size)-widget-\(appearance).png")
                try image.pngData()!.write(to: url)
                print("WIDGET_RENDER: \(url.path)")
            }
        }
    }

    func testTodayLayoutFillsTheWidgetWithoutOverlap() {
        for (wide, size) in [(false, CGSize(width: 124, height: 124)), (false, CGSize(width: 146, height: 146)),
                             (true, CGSize(width: 268, height: 124)), (true, CGSize(width: 340, height: 146))] {
            for count in 1...TodayLayout.capacity(wide: wide) {
                let layout = TodayLayout(count: count, size: size, wide: wide)
                XCTAssertEqual(layout.tiles.count, count)
                let frames = layout.tiles + (layout.ring.map { [$0] } ?? [])
                let bounds = CGRect(origin: .zero, size: size).insetBy(dx: -0.01, dy: -0.01)
                // Tiles always reach the trailing and bottom margins, whatever the count.
                XCTAssertEqual(layout.tiles.map(\.maxX).max()!, size.width, accuracy: 0.01)
                XCTAssertEqual(layout.tiles.map(\.maxY).max()!, size.height, accuracy: 0.01)
                for (index, frame) in frames.enumerated() {
                    XCTAssertTrue(bounds.contains(frame), "\(count) wide \(wide)")
                    XCTAssertGreaterThan(min(frame.width, frame.height), 33)
                    for other in frames.dropFirst(index + 1) {
                        XCTAssertTrue(frame.intersection(other).width < 0.01 || frame.intersection(other).height < 0.01, "\(count) wide \(wide)")
                    }
                }
            }
        }
    }

    @MainActor func testTodayWidgetsRender() throws {
        for (wide, counts) in [(false, Array(1...8)), (true, Array(1...15))] {
            for count in counts {
                for appearance in [Appearance.light, .dark] {
                    var data = HabitEntry.todayExample(count: count).data
                    data.settings.appearance = appearance
                    if count == 8 || count == 15 {
                        // A Rest Day today and the longest counter amount.
                        let weekday = Calendar(identifier: .gregorian).component(.weekday, from: Date())
                        data.habits[3].weekdays = (1...7).filter { $0 != weekday }
                        data.days[Dataset.key(data.habits[3].id, LocalDay.string())] = nil
                        data.habits[4].counter = Counter(step: 10, unit: ""); data.habits[4].target = 1
                        data.days[Dataset.key(data.habits[4].id, LocalDay.string())] = HabitDay(count: Counter.maximumAmount)
                    }
                    let entry = HabitEntry(date: Date(), data: data, ids: data.active.prefix(count).map { $0.id })
                    let dark = appearance == .dark
                    // iPhone 15 Pro widget sizes.
                    let size = CGSize(width: wide ? 338 : 158, height: 158)
                    let renderer = ImageRenderer(content: TodayWidgetContent(entry: entry)
                        .frame(width: size.width, height: size.height)
                        .environment(\.colorScheme, dark ? .light : .dark)
                        .background(dark ? Color.black : Color.white))
                    renderer.scale = 3
                    let image = try XCTUnwrap(renderer.uiImage)
                    XCTAssertEqual(image.size, size)
                    try assertVisibleContent(image, minimumHabitRows: 1, background: dark ? 0 : 255)
                    let url = FileManager.default.temporaryDirectory.appendingPathComponent("today-\(wide ? "medium" : "small")-\(count)-\(appearance).png")
                    try image.pngData()!.write(to: url)
                    print("WIDGET_RENDER: \(url.path)")
                }
            }
        }
    }

    @MainActor func testSystemAppearanceWidgetFollowsTheHomeScreen() throws {
        let entry = HabitEntry.example.with(.system)
        for scheme in [ColorScheme.light, .dark] {
            let view = HabitWidgetContent(entry: entry, compactRows: 3)
                .frame(width: 350, height: 164)
                .environment(\.colorScheme, scheme)
                .background(scheme == .dark ? Color.black : Color.white)
            let renderer = ImageRenderer(content: view)
            renderer.scale = 2
            let image = try XCTUnwrap(renderer.uiImage)
            XCTAssertGreaterThan(try inkPixels(image, onLight: scheme == .light), 500, "\(scheme)")
        }
    }

    @MainActor func testCounterWidgetsFitMaximumAmounts() throws {
        let habits = [
            Habit(name: "Steps walked every single day", emoji: "👟", color: .indigo,
                  counter: Counter(step: Counter.maximumStep, unit: "steps walked")),
            Habit(name: "Pushups", emoji: "💪", color: .orange, counter: Counter(step: 10, unit: "pushups")),
            Habit(name: "Drink water", emoji: "💧", color: .blue, counter: Counter(step: 1, unit: "glasses")),
            Habit(name: "Read", emoji: "📖", color: .teal)
        ]
        var data = Dataset()
        data.habits = habits
        let amounts = [Counter.maximumAmount, 12_345, 999, 1, 0, 9_999, 50, 100, 1_050, 7]
        for (index, habit) in habits.enumerated() {
            for offset in 0..<70 {
                let date = Calendar.current.date(byAdding: .day, value: -offset, to: Date())!
                let amount = habit.counter == nil ? offset % 2 : amounts[(offset + index) % amounts.count]
                data.days[Dataset.key(habit.id, LocalDay.string(date))] = HabitDay(count: amount)
            }
            data.days[Dataset.key(habit.id, LocalDay.string())] = HabitDay(count: habit.counter == nil ? 1 : Counter.maximumAmount)
        }
        let ids = habits.map { Optional($0.id) }
        let cases: [(name: String, size: CGSize, rows: Int?)] = [
            ("counter-small-widget", CGSize(width: 164, height: 164), nil),
            ("counter-medium-widget", CGSize(width: 350, height: 164), 3),
            ("counter-large-widget", CGSize(width: 350, height: 354), 6)
        ]
        for appearance in [Appearance.light, .dark] {
            let dark = appearance == .dark
            for item in cases {
                let entry = HabitEntry(date: Date(), data: data, ids: ids).with(appearance)
                let view = HabitWidgetContent(entry: entry, compactRows: item.rows)
                    .frame(width: item.size.width, height: item.size.height)
                    .background(dark ? Color.black : Color.white)
                let renderer = ImageRenderer(content: view)
                renderer.scale = 3
                let image = try XCTUnwrap(renderer.uiImage)
                XCTAssertEqual(image.size, item.size, "\(item.name) must not grow to fit its content")
                try assertVisibleContent(image, minimumHabitRows: min(item.rows ?? 1, habits.count), background: dark ? 0 : 255)
                let name = "\(item.name)-\(appearance)"
                let attachment = XCTAttachment(image: image)
                attachment.name = name
                attachment.lifetime = .keepAlways
                add(attachment)
                let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(name).png")
                try image.pngData()!.write(to: url)
                print("WIDGET_RENDER: \(url.path)")
            }
        }
    }

    @MainActor func testSingleHabitWidgetDrawsEmptyCellsThroughTheEndOfTheCurrentWeek() throws {
        let habit = Habit(name: "Exercise", emoji: "🏃", color: .yellow)
        var data = Dataset()
        data.habits = [habit]
        data.settings.weekStart = .monday
        let end = try XCTUnwrap(LocalDay.date("2026-09-23")) // Wednesday
        let view = WidgetHistory(habit: habit, data: data, weeks: 10, spacing: 0, end: end)
            .frame(width: 100, height: 70)
            .background(Color.black)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        let image = try XCTUnwrap(renderer.uiImage)
        let pixels = try rgbaPixels(image)

        // Thursday is in the final/current-week column and must remain visibly empty, not absent.
        XCTAssertTrue(isColored(pixels, image: image, x: 95, y: 35))
    }

    @MainActor func testHabitDetailGridDrawsEmptyCellsThroughTheEndOfTheCurrentWeek() throws {
        let habit = Habit(name: "Exercise", emoji: "🏃", color: .yellow)
        var data = Dataset()
        data.habits = [habit]
        data.settings.weekStart = .monday
        let end = try XCTUnwrap(LocalDay.date("2026-09-23")) // Wednesday
        let view = HistoryGrid(habit: habit, data: data, weeks: 10, spacing: 0, maxTileSide: 10, end: end)
            .frame(width: 100, height: 70)
            .background(Color.black)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        let image = try XCTUnwrap(renderer.uiImage)
        let pixels = try rgbaPixels(image)

        // Thursday is in the final/current-week column and must remain visibly empty, not absent.
        XCTAssertTrue(isVisible(pixels, image: image, x: 95, y: 35))
    }

    @MainActor func testTenMemberSharedHabitSectionRendersAtPhoneWidth() throws {
        let habit = Habit(name: "Exercise", emoji: "🏃", target: 3, streakGoal: StreakGoal(period: .weekly, target: 3))
        let definition = SharedHabitDefinition(habit: habit, weekStart: .monday)
        let members = (0..<10).map { index in
            SharedMember(name: index == 0 ? "Taylor Montgomery" : "Member \(index + 1)", colorIndex: index, role: index == 0 ? .owner : .member)
        }
        let view = VStack(spacing: 0) {
            ForEach(Array(members.enumerated()), id: \.element.id) { index, member in
                SharedMemberRow(member: member, definition: definition)
                if index < members.count - 1 { Divider().padding(.leading, 54) }
            }
        }
        .padding()
        .frame(width: 390, height: 900)
        .background(Color(.systemGroupedBackground))
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        let image = try XCTUnwrap(renderer.uiImage)
        XCTAssertEqual(image.size, CGSize(width: 390, height: 900))
        XCTAssertGreaterThan(try coloredPixelCount(image), 1_000, "Member colors and progress must render visibly")
        let attachment = XCTAttachment(image: image)
        attachment.name = "Ten Member Shared Habit"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor func testHabitMetricCardsHaveEqualBackgroundHeights() throws {
        let view = Grid(horizontalSpacing: 10) {
            GridRow {
            HabitMetric(value: "1", label: "Daily Target", color: .green)
            HabitMetric(value: "4", label: "Sep Total", color: .green)
            HabitMetric(value: "0", label: "Week Streak\n0 / 3 this week", color: .green)
            }
        }
        .frame(width: 331)
        .background(Color.black)
        .environment(\.colorScheme, .dark)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        let image = try XCTUnwrap(renderer.uiImage)
        let pixels = try rgbaPixels(image)
        let cardWidth = (image.cgImage!.width - 20) / 3
        let heights = (0..<3).map { card in
            nonBlackRowBounds(pixels, image: image, xRange: (card * (cardWidth + 10))..<(card * (cardWidth + 10) + cardWidth))
        }
        XCTAssertEqual(heights[0], heights[1])
        XCTAssertEqual(heights[1], heights[2])
    }

    private func coloredPixelCount(_ image: UIImage) throws -> Int {
        let pixels = try rgbaPixels(image)
        return stride(from: 0, to: pixels.count, by: 4).reduce(into: 0) { total, offset in
            let channels = pixels[offset..<(offset + 3)]
            if Int(channels.max()!) - Int(channels.min()!) > 20 { total += 1 }
        }
    }

    /// Counts gray-to-black text pixels on a light widget, or gray-to-white ones on a dark widget.
    /// Text drawn for the other appearance stays near the background and is not counted.
    private func inkPixels(_ image: UIImage, onLight: Bool) throws -> Int {
        let pixels = try rgbaPixels(image)
        return stride(from: 0, to: pixels.count, by: 4).filter { offset in
            let channels = pixels[offset..<(offset + 3)]
            guard Int(channels.max()!) - Int(channels.min()!) < 12 else { return false }
            return onLight ? channels.max()! < 170 : channels.min()! > 90
        }.count
    }

    private func rgbaPixels(_ image: UIImage) throws -> [UInt8] {
        let cgImage = try XCTUnwrap(image.cgImage)
        let width = cgImage.width, height = cgImage.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let context = try XCTUnwrap(CGContext(data: &pixels, width: width, height: height,
                                            bitsPerComponent: 8, bytesPerRow: width * 4,
                                            space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        return pixels
    }

    private func isColored(_ pixels: [UInt8], image: UIImage, x: Int, y: Int) -> Bool {
        let width = image.cgImage!.width
        let offset = (y * width + x) * 4
        let channels = pixels[offset..<(offset + 3)]
        return Int(channels.max()!) - Int(channels.min()!) > 20
    }

    private func isVisible(_ pixels: [UInt8], image: UIImage, x: Int, y: Int) -> Bool {
        let width = image.cgImage!.width
        let offset = (y * width + x) * 4
        return pixels[offset..<(offset + 3)].max()! > 5
    }

    private func nonBlackRowBounds(_ pixels: [UInt8], image: UIImage, xRange: Range<Int>) -> ClosedRange<Int>? {
        let width = image.cgImage!.width
        let height = image.cgImage!.height
        let rows = (0..<height).filter { y in
            xRange.contains { x in
                let offset = (y * width + x) * 4
                return pixels[offset] > 10 || pixels[offset + 1] > 10 || pixels[offset + 2] > 10
            }
        }
        guard let first = rows.first, let last = rows.last else { return nil }
        return first...last
    }

    // A successfully allocated image can still contain an entirely blank widget.
    private func assertVisibleContent(_ image: UIImage, minimumHabitRows: Int, background: UInt8 = 0) throws {
        let cgImage = try XCTUnwrap(image.cgImage)
        let width = cgImage.width, height = cgImage.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let context = try XCTUnwrap(CGContext(data: &pixels, width: width, height: height,
                                            bitsPerComponent: 8, bytesPerRow: width * 4,
                                            space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        var colored = 0
        for y in 0..<height {
            for x in 0..<width {
                let offset = (y * width + x) * 4
                let channels = Array(pixels[offset..<(offset + 3)])
                if Int(channels.max()!) - Int(channels.min()!) > 20 { colored += 1 }
            }
            let edge = y * width * 4
            XCTAssertEqual(Array(pixels[edge..<(edge + 3)]), [background, background, background],
                           "Content must stay inside the widget margin")
        }
        XCTAssertGreaterThan(colored, 500 * minimumHabitRows, "Every configured habit row must contribute visible content")
    }
}

private extension HabitEntry {
    func with(_ appearance: Appearance) -> HabitEntry {
        var data = data
        data.settings.appearance = appearance
        return HabitEntry(date: date, data: data, ids: ids)
    }
}
