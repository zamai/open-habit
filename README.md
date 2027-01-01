# Open Habit

### A little, every day.

Open Habit is a free, open-source habit tracker for iPhone and iPad. Make a quick check-in from your Home Screen, run an Apple Shortcut, or open the app when you want to see the bigger picture. No subscription, ads, or Open Habit account.

[Explore the website](https://getopenhabit.com/) · [Read the privacy policy](https://getopenhabit.com/privacy/)

## Check in without opening the app

Interactive widgets put your habits and recent progress on the Home Screen. Tap to record a completion.

The **Today** widget shows the habits you choose as emoji tiles, with a ring for the day's total: up to 8 on the small widget and 15 on the medium one. Tiles stretch to fill the space, so fewer habits get bigger buttons.

<p>
  <img src="docs/images/widget-today-small.png" alt="Small Today widget with eight habits, seven of them complete" width="240">
  <img src="docs/images/widget-today-medium.png" alt="Medium Today widget with seven habits, six of them complete" width="510">
</p>

<img src="docs/images/whats-new-today-widget.gif" alt="Adding the Today widget from the Home Screen's Edit menu, then tapping tiles to complete habits" width="280">

Prefer to see your history? Choose a widget for one, three, or six habits.

<p>
  <img src="site/assets/widget-three-habits.png" alt="Open Habit interactive widget with Exercise, Drink water, and Read five pages" width="600">
  <img src="docs/images/home-screen-one-habit.jpg" alt="One-habit Open Habit widget on the Home Screen, showing Sport and its recent history" width="280">
</p>

## See your progress at a glance

Create habits with daily targets and optional streak goals. Check a habit off, or count it: a Counter Habit records amounts such as pages, glasses of water, or pushups, and each tap adds the step you choose. Track a habit every day or only on the days you pick, and rest days never break your streak.

The overview shows recent history; open a habit for its Month Calendar, full year of history, past-day corrections, and private Day Notes. Empty days stay empty—Open Habit does not label them failures.

<img src="site/assets/iphone-overview-light.png" alt="Open Habit overview showing three habits, completion controls, and rolling history grids" width="340">

## Make it work with Shortcuts

Use Open Habit actions in Apple's Shortcuts app to add or remove completions, get progress, and set Day Notes. Build a routine around them, then run it from Apple's Shortcuts widget or a Home Screen icon.

<img src="docs/images/shortcuts-actions.jpg" alt="Open Habit's four actions in Apple Shortcuts: Add Completions, Get Today's Progress, Remove Completions, and Set Day Note" width="450">

<img src="docs/images/shortcuts-add-completions.jpg" alt="Open Habit's Add Completions action in Apple Shortcuts, configured for the Sport habit" width="640">

## Private, portable, and yours to change

Tracking works offline and saves locally first. Personal data can sync through your private iCloud database; Open Habit has no advertising, analytics, tracking SDKs, or developer-operated habit-data server. Export or restore a complete JSON backup, and import supported HabitKit version 2 exports.

Open Habit is built with Swift and SwiftUI under the [MIT license](LICENSE). Inspect the code, adapt it, or [contribute](CONTRIBUTING.md).

## Better together, when you choose

Share a habit with up to nine invited people. Members see the common habit definition, names, colors, and completion counts. Day Notes, categories, app settings, and unrelated habits remain private. Shared Habits require iOS or iPadOS 18 or later and iCloud; personal tracking works on iOS and iPadOS 17 or later.

## For contributors

[Contributing and build instructions](CONTRIBUTING.md#build-and-test) · [Changelog](CHANGELOG.md) · [Illustrated UI glossary](docs/ui-glossary.md) · [Product design](docs/mvp.md) · [Verification notes](docs/verification.md) · [Security](SECURITY.md)

Questions or feedback? Visit [support](https://getopenhabit.com/support/) or email [contact@getopenhabit.com](mailto:contact@getopenhabit.com).

iOS builds in GitHub Actions are disabled to avoid hosted-runner costs. Run `bash scripts/ci/test.sh` locally before committing. Pushes and tags do not publish builds; see the [current release policy](docs/releases.md). The Files round-trip and SpringBoard widget-install tests also stay local because they depend on a disposable Files container or persistent Home Screen state.

The App Store Connect API key must have the **App Manager** or **Admin** role so a local publisher can add builds to the external group and submit them for Beta App Review.

For future releases, follow the [release process](docs/releases.md) and [signed-device verification](docs/verification.md). The [version 1.0 submission record](docs/app-store-submission.md) is retained for history.

## Implementation

- `OpenHabitCore`: domain values, fixed local date keys, deterministic edit reconciliation, full JSON validation, and locked atomic persistence.
- `OpenHabit/App`: overview, habit editor, rolling year and month calendar, Day Notes, archived habits, settings, export and confirmed replacement restore.
- `OpenHabit/Shared`: shared storage, private CloudKit synchronization, App Intents, and reusable history/completion visuals.
- `OpenHabit/Widgets`: a small or medium Today widget with chosen Habits and the day's total, plus small single-Habit, medium three-Habit, and large six-Habit history widgets. Hold a widget and choose Edit Widget to assign active Habits. Missing or archived assignments stay visible as configuration placeholders.
- `OpenHabit/Watch`: watchOS 10+ companion app with a history grid, Crown/vertical swipe paging, and a compact Habit list. Record today's Completions. Personal Habits synchronize with the paired iPhone; editing and Shared Habits remain on the phone.
- `OpenHabit/Connectivity`: Watch Connectivity exchanges the existing edit journal between local stores, preserving offline edits, deletion markers, and replacement generations.
- `OpenHabitTests`: integration tests exercising all four intents and the widget button intent against real shared storage.
- `OpenHabitWatchTests`: persistence, phone-edit reloads, multi-target Completion cycling, midnight rollover, and replacement coverage for the Watch model.
- `OpenHabitUITests`: an English-language Simulator smoke test that installs the small widget if missing and verifies its configuration menu. It changes the test Simulator’s Home Screen layout.

Cloud synchronization exchanges UUID-addressed edits. Distinct additions merge, retries are idempotent, properties/notes/order use the latest timestamp (UUID breaks ties), archive is independent of property editing, and deletion tombstones prevent resurrection. Restore and Delete All Data create a new dataset generation; older offline edits cannot bring replaced data back. Deletion and replacement redact removed content from the journal and synchronize those redactions; only causality markers remain so old offline edits cannot resurrect it.

The app synchronizes on activation, after edits, during foreground polling, and on iCloud push notifications. Widget and Shortcut actions commit locally first and attempt synchronization afterward. Cloud errors never roll back a successful local completion. The first implementation enumerates the entire private zone on each sync; incremental tokens and compaction of causality markers can be added when real dataset sizes justify them.

See [verification notes](docs/verification.md) for what has been tested and what still needs provisioned devices.
