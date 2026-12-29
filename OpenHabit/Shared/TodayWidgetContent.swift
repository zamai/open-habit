import SwiftUI
import WidgetKit
import AppIntents
import OpenHabitCore

/// Where the Today Ring and each Habit tile sit inside a Today Widget. Every row of tiles stretches to
/// the full width, so any number of Habits fills the widget; fewer Habits get bigger tiles.
struct TodayLayout {
    static func capacity(wide: Bool) -> Int { wide ? 15 : 8 }

    /// Missing for a single Habit on the small widget: its one tile already shows the whole day.
    let ring: CGRect?
    let tiles: [CGRect]
    /// How far a tile's tap area reaches past its edges: half the gap to the next tile.
    let reach: CGFloat

    init(count: Int, size: CGSize, wide: Bool) {
        let count = min(count, Self.capacity(wide: wide))
        let gap: CGFloat = count > (wide ? 7 : 3) ? 10 : 12
        let all = CGRect(origin: .zero, size: size)
        /// Splits an area into rows of equal height, each filled by its own number of equal cells.
        func cells(_ rows: [Int], in area: CGRect) -> [CGRect] {
            let height = (area.height - gap * CGFloat(rows.count - 1)) / CGFloat(rows.count)
            return rows.enumerated().flatMap { row, columns in
                let width = (area.width - gap * CGFloat(columns - 1)) / CGFloat(columns)
                return (0..<columns).map {
                    CGRect(x: area.minX + CGFloat($0) * (width + gap), y: area.minY + CGFloat(row) * (height + gap), width: width, height: height)
                }
            }
        }
        func square(_ side: CGFloat, centeredIn area: CGRect) -> CGRect {
            CGRect(x: area.midX - side / 2, y: area.midY - side / 2, width: side, height: side)
        }
        /// The area right of a leading column of this width.
        func trailing(_ width: CGFloat, height: CGFloat? = nil) -> CGRect {
            CGRect(x: width + gap, y: 0, width: size.width - width - gap, height: height ?? size.height)
        }
        let third = (size.height - gap * 2) / 3
        let twoThirds = third * 2 + gap
        let bottom = CGRect(x: 0, y: twoThirds + gap, width: size.width, height: third)

        switch (wide, count) {
        case (false, ...1):
            ring = nil
            tiles = Array(cells([1], in: all).prefix(count))
        case (false, ...3):
            let grid = cells([2, count - 1], in: all)
            ring = square(min(grid[0].width, grid[0].height), centeredIn: grid[0])
            tiles = Array(grid.dropFirst())
        case (false, ...5):
            // The ring takes four of nine cells; tiles wrap around it.
            ring = CGRect(x: 0, y: 0, width: twoThirds, height: twoThirds)
            tiles = cells([1, 1], in: trailing(twoThirds, height: twoThirds)) + cells([count - 2], in: bottom)
        case (false, _):
            ring = CGRect(x: 0, y: 0, width: third, height: third)
            let below = CGRect(x: 0, y: third + gap, width: size.width, height: twoThirds)
            tiles = cells([count == 8 ? 2 : 1], in: trailing(third, height: third)) + cells([3, count == 6 ? 2 : 3], in: below)
        case (true, ...4):
            ring = CGRect(x: 0, y: 0, width: size.height, height: size.height)
            tiles = cells(count < 3 ? [count] : [count - 2, 2], in: trailing(size.height))
        case (true, ...7):
            let grid = cells([count == 5 ? 3 : 4, count == 7 ? 4 : 3], in: all)
            ring = square(min(grid[0].width, grid[0].height), centeredIn: grid[0])
            tiles = Array(grid.dropFirst())
        default:
            let side = min(twoThirds, size.width - (third + gap) * 5)
            ring = CGRect(x: 0, y: (size.height - side) / 2, width: side, height: side)
            tiles = cells([count / 3, (count + 1) / 3, (count + 2) / 3], in: trailing(side))
        }
        reach = gap / 2
    }
}

/// Today's chosen Habits as emoji tiles that log a Completion, with a ring for the day's total.
struct TodayWidgetContent: View {
    let entry: HabitEntry
    @Environment(\.colorScheme) private var systemColorScheme

    private var colorScheme: ColorScheme { entry.data.settings.appearance.colorScheme(system: systemColorScheme) }
    private var habits: [Habit] {
        entry.ids.compactMap { $0.flatMap(entry.data.habit) }.filter { !$0.archived }
    }

    var body: some View {
        let habits = habits
        GeometryReader { geometry in
            if habits.isEmpty {
                VStack(alignment: .leading, spacing: 3) {
                    Label("Choose Habits", systemImage: "leaf").font(.caption.weight(.semibold))
                    Text("Hold widget → Edit Widget").font(.caption2).foregroundStyle(.secondary)
                }.frame(width: geometry.size.width, height: geometry.size.height, alignment: .leading)
            } else {
                let layout = TodayLayout(count: habits.count, size: geometry.size,
                                         wide: geometry.size.width > geometry.size.height * 1.5)
                let shown = Array(zip(habits, layout.tiles))
                ZStack {
                    if let ring = layout.ring {
                        TodayRing(colors: doneColors(shown.map(\.0)), total: scheduled(shown.map(\.0)).count, size: ring.width)
                            .position(x: ring.midX, y: ring.midY)
                    }
                    ForEach(shown, id: \.0.id) { habit, rect in
                        tile(habit, size: rect.size, reach: layout.reach)
                            .position(x: rect.midX, y: rect.midY)
                    }
                }
            }
        }
        .padding(12)
        .foregroundStyle(.primary)
        .environment(\.colorScheme, colorScheme)
        // Chosen here rather than as a dynamic color: the background is outside the overridden environment.
        .containerBackground(for: .widget) { colorScheme == .dark ? Color.black : Color.white }
    }

    private func count(_ habit: Habit) -> Int { entry.data.day(habit.id, LocalDay.string(entry.date)).count }
    /// Rest Days don't count toward the day's total.
    private func scheduled(_ habits: [Habit]) -> [Habit] { habits.filter { $0.isScheduled(on: entry.date) } }
    private func doneColors(_ habits: [Habit]) -> [Color] {
        scheduled(habits).filter { count($0) >= $0.target }.map(\.tint)
    }

    @ViewBuilder private func tile(_ habit: Habit, size: CGSize, reach: CGFloat) -> some View {
        let count = count(habit)
        let rest = !habit.isScheduled(on: entry.date)
        let tile = TodayTile(habit: habit, count: count, rest: rest, size: size)
        if rest {
            tile.accessibilityElement(children: .ignore).accessibilityLabel("\(habit.name), rest day today")
        } else {
            Button(intent: ToggleHabitIntent(id: habit.id)) {
                tile.modifier(WidgetCompletionTransition(count: count))
                    .padding(reach)
                    .contentShape(Rectangle())
            }
            .buttonStyle(CompletionStyle())
            .accessibilityLabel(habit.counter == nil ? "\(habit.name), \(count) Completions, Daily Target \(habit.target)" : "\(habit.name), \(habit.progressText(count)) today")
            .accessibilityHint(habit.completionHint(count: count))
        }
    }
}

private struct TodayTile: View {
    let habit: Habit
    let count: Int
    let rest: Bool
    let size: CGSize
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.widgetRenderingMode) private var renderingMode

    /// Tinted and clear Home Screens keep only opacity, so a solid tile would swallow its emoji.
    private var fullColor: Bool { renderingMode == .fullColor }
    private var done: Bool { count >= habit.target }
    private var side: CGFloat { min(size.width, size.height) }
    private var badgeSize: CGFloat { side > 100 ? 28 : side > 50 ? 18 : 14 }
    private var cornerRadius: CGFloat { min(side * 0.29, 22) }

    var body: some View {
        let resting = rest && !done
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(resting ? Color.secondary.opacity(0.16) : habit.tint.opacity(done ? (fullColor ? 1 : 0.5) : 0.2))
            Text(habit.emoji).font(.system(size: side * 0.5)).opacity(resting ? 0.45 : 1)
            if !done && !rest && habit.target > 1 {
                SegmentedOutline(count: count, target: habit.target, color: habit.tint,
                                 cornerRadius: cornerRadius, inset: 1.5)
            }
        }
        .frame(width: size.width, height: size.height)
        .overlay(alignment: .bottomTrailing) {
            Group {
                if resting { symbolBadge("moon.circle.fill", color: .gray) }
                else if done, habit.counter != nil { amountBadge }
                else if done { symbolBadge("checkmark.circle.fill", color: habit.tint) }
            }.offset(x: 4, y: 4)
        }
    }

    private func symbolBadge(_ name: String, color: Color) -> some View {
        Image(systemName: name)
            .resizable()
            .symbolRenderingMode(fullColor ? .palette : .monochrome)
            .foregroundStyle(.white, color)
            .fontWeight(.bold)
            .frame(width: badgeSize, height: badgeSize)
            .background { cutout(Circle()) }
    }

    private var amountBadge: some View {
        Text(Counter.compact(count))
            .font(.system(size: badgeSize * 0.64, weight: .bold, design: .rounded).monospacedDigit())
            .foregroundStyle(.white).lineLimit(1).fixedSize()
            .padding(.horizontal, badgeSize * 0.25)
            .frame(minWidth: badgeSize, minHeight: badgeSize, maxHeight: badgeSize)
            .background(habit.tint.opacity(fullColor ? 1 : 0.3), in: Capsule())
            .background { cutout(Capsule()) }
    }

    /// A rim in the widget's background color, separating the badge from its tile.
    @ViewBuilder private func cutout(_ shape: some Shape) -> some View {
        if fullColor { shape.fill(colorScheme == .dark ? Color.black : Color.white).padding(-2) }
    }
}

/// The day's total: one segment per scheduled Habit, filled in the color of each one completed.
private struct TodayRing: View {
    let colors: [Color]
    let total: Int
    let size: CGFloat

    private var lineWidth: CGFloat { size > 100 ? 12 : size > 75 ? 9 : size > 50 ? 7 : 4 }

    var body: some View {
        ZStack {
            Canvas { context, canvas in
                let circle = Path(ellipseIn: CGRect(origin: .zero, size: canvas).insetBy(dx: lineWidth / 2, dy: lineWidth / 2))
                let segments = max(total, 1)
                let gap = segments == 1 ? 0 : min(0.032, 0.28 / CGFloat(segments))
                for segment in 0..<segments {
                    let path = circle.trimmedPath(from: CGFloat(segment) / CGFloat(segments) + gap / 2,
                                                  to: CGFloat(segment + 1) / CGFloat(segments) - gap / 2)
                    context.stroke(path, with: .color(segment < colors.count ? colors[segment] : .secondary.opacity(0.25)),
                                   lineWidth: lineWidth)
                }
            }
            .rotationEffect(.degrees(-90))
            if total == 0 {
                Image(systemName: "moon.zzz.fill").font(.system(size: size * 0.3, weight: .semibold)).foregroundStyle(.secondary)
            } else {
                (Text("\(colors.count)") + Text("/\(total)").foregroundColor(.secondary))
                    .font(.system(size: size * 0.32, weight: .bold, design: .rounded).monospacedDigit())
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .frame(width: size - lineWidth * 2 - 4)
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(total == 0 ? "Rest day" : "\(colors.count) of \(total) Habits complete today")
    }
}
