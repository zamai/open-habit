import SwiftUI
import AVFoundation

/// One new feature on the What's New screen.
struct Highlight: Identifiable {
    let title: String
    let text: String
    /// Where to find the feature, for people who can't or don't watch the clip.
    let steps: String
    /// A muted, 560 by 1216 screen recording in OpenHabit/Resources.
    let clip: String
    var minimumOS = 17
    var id: String { title }
}

/// The Highlights of one App Store version. Releases with nothing worth showing have no entry.
struct Release {
    let version: String
    let highlights: [Highlight]
}

enum WhatsNew {
    /// Newest first. CHANGELOG.md has the full list of changes; see "Release checklist" in docs/releases.md.
    static let releases = [
        Release(version: "1.7", highlights: [
            Highlight(title: "Today widget",
                      text: "Your habits in one widget. Tap a tile to check it off and watch the ring fill up.",
                      steps: systemVersion >= 18
                          ? "Touch and hold your Home Screen, tap Edit, then Add Widget, and choose Open Habit."
                          : "Touch and hold your Home Screen, tap the plus button, and choose Open Habit.",
                      clip: "whats-new-today-widget"),
            Highlight(title: "Dark app icon",
                      text: "Open Habit now matches a dark Home Screen.",
                      steps: "Touch and hold your Home Screen, tap Edit, then Customize, and choose Dark.",
                      clip: "whats-new-dark-icon", minimumOS: 18)
        ])
    ]

    static let seenVersionKey = "whatsNewSeenVersion"
    static var systemVersion: Int { ProcessInfo.processInfo.operatingSystemVersion.majorVersion }
    static var appVersion: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0" }

    /// The releases this person updated past without seeing, newest first. Call it before the first
    /// launch creates the store: versions before 1.7 recorded nothing, so `hasData` tells an update
    /// from a new install, which starts with nothing to catch up on.
    static func unseen(in releases: [Release] = releases, current: String = appVersion, system: Int = systemVersion,
                       hasData: Bool, defaults: UserDefaults = .standard) -> [Release] {
        guard let seen = defaults.string(forKey: seenVersionKey) ?? (hasData ? "0" : nil) else {
            markSeen(current, defaults: defaults)
            return []
        }
        return available(releases, system: system).filter { isNewer($0.version, than: seen) && !isNewer($0.version, than: current) }
    }

    /// Releases with only the Highlights this iOS version supports.
    static func available(_ releases: [Release] = releases, system: Int = systemVersion) -> [Release] {
        releases.compactMap { release in
            let highlights = release.highlights.filter { $0.minimumOS <= system }
            return highlights.isEmpty ? nil : Release(version: release.version, highlights: highlights)
        }
    }

    static func markSeen(_ version: String = appVersion, defaults: UserDefaults = .standard) {
        defaults.set(version, forKey: seenVersionKey)
    }

    private static func isNewer(_ version: String, than other: String) -> Bool {
        version.compare(other, options: .numeric) == .orderedDescending
    }
}

/// Shows one Highlight at a time, with Next to move on and Done to finish.
struct WhatsNewView: View {
    private struct Page: Identifiable {
        let version: String
        let highlight: Highlight
        var id: String { version + highlight.id }
    }
    private let pages: [Page]
    @State private var selected: String
    @Environment(\.dismiss) private var dismiss

    init(releases: [Release]) {
        pages = releases.flatMap { release in release.highlights.map { Page(version: release.version, highlight: $0) } }
        _selected = State(initialValue: pages.first?.id ?? "")
    }

    private var index: Int { pages.firstIndex { $0.id == selected } ?? 0 }
    private var isLast: Bool { index + 1 >= pages.count }

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geometry in
                TabView(selection: $selected) {
                    ForEach(pages) { page in
                        content(page, clipHeight: min(470, geometry.size.height * 0.64)).tag(page.id)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            HStack {
                if pages.count > 1 {
                    HStack(spacing: 7) {
                        ForEach(pages) { page in
                            Capsule().fill(page.id == selected ? Color.green : .secondary.opacity(0.3))
                                .frame(width: page.id == selected ? 20 : 7, height: 7)
                        }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Feature \(index + 1) of \(pages.count)")
                }
                Spacer()
                Button {
                    if isLast { dismiss() } else { withAnimation { selected = pages[index + 1].id } }
                } label: {
                    Text(isLast ? "Done" : "Next").fontWeight(.semibold).frame(minWidth: 72)
                }
                .buttonStyle(.borderedProminent).buttonBorderShape(.capsule).controlSize(.large)
                .accessibilityIdentifier("whats-new-next")
            }
            .padding(.horizontal, 26).padding(.vertical, 12)
        }
        // Seen once it is on screen, so nothing can make it return on every launch.
        .onAppear { WhatsNew.markSeen() }
    }

    private func content(_ page: Page, clipHeight: CGFloat) -> some View {
        ScrollView {
            VStack(spacing: 20) {
                // Only the visible page loads and plays its clip.
                Group {
                    if page.id == selected { PhoneClip(name: page.highlight.clip, height: clipHeight) } else { Color.clear }
                }.frame(height: clipHeight)
                VStack(spacing: 7) {
                    Text("New in \(page.version)").textCase(.uppercase)
                        .font(.caption.weight(.semibold)).tracking(1.2).foregroundStyle(.green)
                    Text(page.highlight.title).font(.system(.title, design: .rounded, weight: .bold))
                        .accessibilityAddTraits(.isHeader)
                    Text(page.highlight.text).foregroundStyle(.secondary)
                    Text(page.highlight.steps).font(.footnote).foregroundStyle(.secondary).padding(.top, 2)
                }
                .multilineTextAlignment(.center).padding(.horizontal, 30)
            }
            .frame(maxWidth: .infinity).padding(.top, 32).padding(.bottom, 12)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}

/// A looping clip in a phone outline. With Reduce Motion, or video autoplay turned off, it shows the
/// result and plays once when tapped.
private struct PhoneClip: View {
    let name: String
    let height: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var playing = false

    private var autoplays: Bool { !reduceMotion && UIAccessibility.isVideoAutoplayEnabled }

    var body: some View {
        let width = height * 560 / 1216
        ClipPlayer(name: name, loops: autoplays, playing: autoplays || playing) { playing = false }
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: width * 0.13, style: .continuous))
            .overlay {
                if !autoplays && !playing {
                    Button { playing = true } label: {
                        Image(systemName: "play.circle.fill").font(.system(size: 56))
                            .symbolRenderingMode(.palette).foregroundStyle(.white, .black.opacity(0.55))
                            .frame(maxWidth: .infinity, maxHeight: .infinity).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
            }
            .padding(width * 0.022)
            .background(.black, in: RoundedRectangle(cornerRadius: width * 0.15, style: .continuous))
            .shadow(color: .black.opacity(0.2), radius: 14, y: 6)
            // The steps below say the same in words.
            .accessibilityHidden(true)
    }
}

private struct ClipPlayer: UIViewRepresentable {
    let name: String
    let loops: Bool
    let playing: Bool
    let onEnd: () -> Void

    func makeUIView(context: Context) -> ClipPlayerView { ClipPlayerView(name: name) }
    func updateUIView(_ view: ClipPlayerView, context: Context) {
        view.loops = loops
        view.onEnd = onEnd
        view.playing = playing
    }
}

private final class ClipPlayerView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    var loops = true
    var onEnd: () -> Void = {}
    var playing: Bool? {
        didSet {
            guard playing != oldValue else { return }
            if playing == true {
                player.seek(to: .zero)
                player.play()
            } else {
                player.pause()
                // The last frame shows the finished result.
                player.seek(to: .positiveInfinity)
            }
        }
    }
    private let player: AVPlayer

    init(name: String) {
        player = AVPlayer(playerItem: Bundle.main.url(forResource: name, withExtension: "mp4").map { AVPlayerItem(url: $0) })
        super.init(frame: .zero)
        player.isMuted = true
        player.actionAtItemEnd = .pause
        player.preventsDisplaySleepDuringVideoPlayback = false
        let layer = layer as! AVPlayerLayer
        layer.player = player
        layer.videoGravity = .resizeAspectFill
        NotificationCenter.default.addObserver(self, selector: #selector(ended), name: .AVPlayerItemDidPlayToEndTime, object: player.currentItem)
        NotificationCenter.default.addObserver(self, selector: #selector(resume), name: UIApplication.willEnterForegroundNotification, object: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    @objc private func ended() {
        guard playing == true else { return }
        if loops { player.seek(to: .zero); player.play() } else { onEnd() }
    }
    /// iOS pauses video when the app leaves the foreground.
    @objc private func resume() { if playing == true { player.play() } }
}

#Preview("What's New") { WhatsNewView(releases: WhatsNew.releases).tint(.green) }
