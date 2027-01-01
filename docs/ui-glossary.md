# Open Habit UI glossary

Use these names when discussing the interface, reporting a bug, or requesting a design change. The underlying domain terms, such as Habit, Completion, Daily Target, Habit Day, and Day Note, are defined in [CONTEXT.md](../CONTEXT.md).

A **Habit Card** is inside the app. A **Home Screen Widget** is on the iPhone or iPad Home Screen. They are not the same thing.

The small squares are the **Completion Grid**. The numbered dates are the **Month Calendar**. A **Day Tile** is one cell in either of them. Use **touch and hold** or **long press**, not “force push”; pressure is not required.

## Screen map

```text
Overview
├── App Settings button
├── Add Habit button
└── Habit Card
    ├── Habit Header: emoji, name, description, optional badges
    ├── Completion Button: today's quick logging control
    ├── Compact Completion Grid: recent history
    └── Quick Actions menu: touch and hold anywhere on the card

Habit Detail
├── Habit Settings button: sliders icon, opens Edit Habit
├── Habit Header
├── Metric Cards
├── Month Calendar: Private Habits only
├── Together Chart and Share Bar: Shared Habits only
├── Inline Note Editor: selected date's private Day Note, Private Habits only
└── Members Section: Shared Habits only

Habit Settings (screen title: Edit Habit)
├── Habit Definition fields
├── Emoji Picker and Color Picker
├── Daily Target and Completion Preview
├── Schedule: Every day or Specific days, Weekday Picker, Weekdays/Weekends presets
├── Streak Goal controls
├── Habit Actions: Private Habits
└── Sharing Controls: Shared Habits
```

## Overview and Habit Card

<img src="images/ui-glossary/overview.png" alt="Overview with Exercise and Drink water Habit Cards, their Completion Buttons, and Compact Completion Grids" width="340">

| Canonical name | Where to look | Behavior |
| --- | --- | --- |
| Overview | The screen titled Open Habit | Lists active Habits. |
| App Settings button | Gear at the top left | Opens settings for the whole app. |
| Add Habit button | Plus at the top right | Opens New Habit. |
| Habit Card | A rounded container in Details or Compact layout | Contains one Habit's header, quick logging control, and history. Touch and hold anywhere on it for Quick Actions. Hold and drag to reorder, or choose Reorder Habits in Quick Actions to show drag handles until you tap Done. Avoid “habit widget” or “pill” for this container. |
| Habit Header | Emoji, Habit name, and description at the top of the card | Tap to open Habit Detail. |
| Streak Badge | Optional flame and day/week count below the description | Shows Current Streak when a Streak Goal is enabled. It is not a Completion count. |
| Members Badge | Optional people icon and Member count | Identifies a Shared Habit. |
| Completion Button | Colored squircle at the top right | Each tap adds one Completion today. A tap after reaching the Daily Target clears today's Completions: `0 → 1 → … → target → 0`. |
| Compact Completion Grid | Small colored squares below the header | Tap anywhere in its area, including labels or gaps, to open Habit Detail. This does not log a Completion or select an individual day. Avoid “garden,” “candle area,” or “small calendar.” |

| Rest today | Group below today's Habits | Habits whose Schedule skips today. Their cards are muted, show a Schedule Badge (repeat icon and days), and an **Off today** label replaces the Completion Button. In Completion Grids and widgets an unlogged Rest Day is a small dot; in the Month Calendar it has a dashed outline, filled when logged as a bonus day. |

The Streak Badge and Members Badge appear only when applicable; the starter Habits in this screenshot do not have them.

### Completion Button states

<img src="images/ui-glossary/completion-states.png" alt="Completion Button states: empty single-target outline, empty multi-target segmented outline, partial segmented outline, and complete filled checkmark" width="340">

From left to right: an empty single-target Habit, an empty multi-target Habit, partial Daily Progress, and a complete Habit Day. For multi-target Habits, each outline segment represents one Completion toward the Daily Target. The plus is part of the Completion Button, not a separate action.

### Quick Actions menu

<img src="images/ui-glossary/quick-actions.png" alt="Habit Card Quick Actions with Mark yesterday complete, Add today’s note, and Edit Habit with a sliders icon" width="340">

| Action | Result |
| --- | --- |
| Mark yesterday complete | Sets yesterday's Completion count to the Daily Target. It does not increment today's count. |
| Add today's note | Opens the Day Note Sheet for today. An existing note is loaded rather than erased. Saving is explicit. |
| Edit Habit | Opens Habit Settings. Its icon is sliders, matching the button in Habit Detail. Only the Owner can edit a Shared Habit's definition. |

Undo latest Completion today, Mark today complete, Archive Habit, and Delete Habit are not in Quick Actions. Today's quick logging belongs to the Completion Button; archive and delete belong to Habit Actions in Habit Settings.

### Overview view switcher

The floating icon-only switcher at the bottom chooses **Details** (full Habit Cards) or **Compact** (two tinted, square Habit Cards per row). It uses a native segmented control inside one shared capsule: Liquid Glass on iOS 26 and later, adaptive material on earlier versions. Switching layouts produces selection haptics. Scrolling down hides the control; scrolling up brings it back. Reduce Motion replaces the movement with a short fade. Habit content scrolls behind the controls without a full-width shelf. The selection is saved on this device. VoiceOver announces both labels and the selected view. Accessibility text sizes use full-width Habit Cards for readability.

Compact Habit Cards show the emoji, optional Current Streak badge, Habit name, Completion Button, and Completion Grid. Shared Habits also show a people indicator. Header and history taps open Habit Detail; the Completion Button logs today. Quick Actions and reordering work in both layouts. The app name is no longer repeated at the center of the Overview toolbar.

## Habit Detail

<img src="images/ui-glossary/habit-detail.png" alt="Habit Detail showing the Habit Header, Metric Cards, and Month Calendar with numbered dates" width="340">

| Canonical name | Where to look | Behavior |
| --- | --- | --- |
| Habit Detail | The screen titled Habit Detail | Shows one Habit's progress, Month Calendar, private Day Note, and Members when shared. Avoid “widget details.” |
| Habit Settings button | Sliders at the top right | Opens Edit Habit for an Owner or Private Habit. Non-Owner Members see a Sharing Settings button instead, where they can leave the Shared Habit. |
| Metric Cards | Small rounded boxes above the calendar | Show Daily Target, Month Total, and Current Streak when enabled. The month total follows the displayed calendar month. |
| Month Calendar | Numbered dates under a month heading | Tap a past date or today to select it and cycle its Completions up to the Daily Target, then back to zero. Touch and hold to open its Day Note Sheet without incrementing Completions. Future dates are read-only. |
| Month Navigation | Left and right chevrons around the month heading | Changes the displayed month. |
| Day Tile | One date cell in a calendar or grid | Represents one Habit Day. Its fill shows Daily Progress, not the presence of a note. |
| Today Outline | Border around today's Day Tile | Identifies today. |
| Selected Date Outline | Habit-colored border in the Month Calendar | Identifies the date shown in the Inline Note Editor. Today and the selected date can be different. |
| Note Indicator | Tiny dot on a Day Tile | Indicates that the Habit Day has a Day Note. It is not an extra Completion. |

### Inline Note Editor

<img src="images/ui-glossary/inline-note.png" alt="Habit Detail with the Inline Note Editor below the Month Calendar" width="340">

| Canonical name | Where to look | Behavior |
| --- | --- | --- |
| Inline Note Editor | Rounded box with a date, text field, and Save Note | Edits the selected Habit Day's private Day Note within Habit Detail. Focus scrolls the box above the keyboard. Save Note persists changes. |
| Day Note field | Text input inside the Inline Note Editor or Day Note Sheet | Plain text, up to 500 characters. The limit message appears only when the limit is reached. |

The Month Calendar remains the way to select a Habit Day and see its note. Habit Detail has no Completion Grid. The Compact Completion Grid remains on each Habit Card; Member Progress has a separate history grid.

### Day Note Sheet

<img src="images/ui-glossary/day-note-sheet.png" alt="Day Note Sheet, titled Edit Habit Day, with the selected date, Completion stepper, private note input, Cancel, and Save" width="340">

The **Day Note Sheet** is the separate editor titled **Edit Habit Day**. It opens from Add today's note or by touching and holding a past date. The **Completion Stepper** can correct that day's count, while the **Day Note field** edits its note. Save persists both values; Cancel discards the draft. Opening the sheet alone does not record a Completion.

This differs from the **Inline Note Editor**, which remains embedded in Habit Detail. Neither is the Habit Description, which belongs to the Habit definition.

## Habit Settings

<img src="images/ui-glossary/habit-settings.png" alt="Habit Settings, titled Edit Habit, showing the emoji, Habit name and description, Color Picker, Daily Target, Completion Preview, and Streak Goal controls" width="340">

| Canonical name | Where to look | Behavior |
| --- | --- | --- |
| Habit Settings | The sheet titled Edit Habit | Settings for one Habit, not for the app. Cancel discards definition edits; Save applies them. New Habit uses the same form with Create. |
| Habit Definition fields | Emoji, name, and description at the top | Define what the Habit is. The description is not a dated Day Note. |
| Color Picker | Preset color circles and Custom color | Chooses the Habit's tint. Member Colors are separate. |
| Daily Target control | Stepper labeled Daily Target | Sets the threshold for interpreting both current and past Habit Days. |
| Completion Preview | Try it out row and sample Completion Button | Demonstrates the button's states without recording real Completions. |
| Streak Goal controls | Track a streak, Daily/Weekly, optional Weekly Goal | Configures how Current Streak is derived. |

### Emoji Picker

<img src="images/ui-glossary/emoji-picker.png" alt="Emoji Picker, titled Choose Emoji, with preset emoji cells and a Custom option" width="340">

The **Emoji Picker** is the sheet titled **Choose Emoji**. Tap a preset to select it. **Custom Emoji** is the separate full-screen input opened by Custom; it accepts one emoji from the system keyboard. These names distinguish the app's preset picker from iOS's emoji keyboard.

### Habit Actions

<img src="images/ui-glossary/habit-actions.png" alt="Habit Actions section in Edit Habit, with Share Habit, Archive Habit, and red Delete Habit" width="340">

The **Habit Actions** section is the grouped list of Share Habit, Archive Habit, and Delete Habit for a Private Habit. Archive hides the Habit from active tracking while preserving it. Delete requires confirmation and removes its history. An Archived Habit offers Restore Habit instead of Archive Habit.

### Share Setup

<img src="images/ui-glossary/share-setup.png" alt="Share Setup, titled Share Habit, with Member Name and Full History or Start Fresh selection" width="340">

**Share Setup** is the sheet titled **Share Habit**. It asks for the Owner's Member Name and Shared History choice. Opening it does not start sharing; the Share button does that. Day Notes remain private under either history choice.

## Members and sharing

<img src="images/ui-glossary/sharing.png" alt="Rendered Members Section with two Member Rows" width="340">

| Canonical name | Where to look | Behavior |
| --- | --- | --- |
| Together Chart | Week / Month / Year card with stacked columns in a Shared Habit's Habit Detail | Replaces the Month Calendar for Shared Habits. One column per day (month in Year), one segment per Member in Member Color. Week is a rolling seven days ending today. Tap a column to select it; this never logs. |
| Period Totals | Member rows under the Together Chart | Each Member's total and active days for the shown period, in Member order. |
| Share Bar | Card below the Together Chart | The selected day's total split by Member, with a legend of amounts. Its right corner holds the Edit My Day pill (pencil) and a Completion Button for the selected day; both are hidden in Year and for future days. |
| Edit My Day pill | Pencil pill in the Share Bar card | Opens the Day Note Sheet for the selected day, to set an exact amount or the private Day Note. |
| Today Strip | Member initials with today's amounts on a Shared Habit Card in Overview | Shows each Member's amount today and the group's total. Your own Completion Grid stays below it. |
| Members Section | Members heading and grouped Member Rows after the Inline Note Editor, or after the Share Bar for Shared Habits | Shows participants in a Shared Habit. It is the last section in Habit Detail. |
| Member Row | Colored initial, name, seven small bars, today's count, and chevron | Tap to open Member Progress. The Owner can touch and hold another Member's row to remove them with confirmation. |
| Member Progress Strip | Seven short bars below a Member Name | Shows that Member's last seven days, not a Month Calendar. |
| Member Progress | Screen opened from a Member Row | Shows that Member's Completion counts and history grid. Other Members' Day Notes are never shown. |
| Member Identity | Editor opened using the pencil by your own name in Member Progress | Edits your Member Name and Member Color for that Shared Habit. This pencil is separate from the Habit Settings icon. |
| Sharing Controls | Grouped invitation and membership-management rows | Appears under Sharing in Habit Settings. Non-Owner Members can reach their leave action through Sharing Settings. |
| Pending Invitation row | Envelope, numbered invitation, creation date, and red cancel icon | Represents an unaccepted Invitation. Cancel Invitation revokes that Invitation, not an existing membership. |
| Invite a Member | Row with person-plus icon and chevron | Creates an Invitation, then opens the Invitation Sheet. Disabled when Members plus pending Invitations fill all ten places. |
| Stop Sharing | Red row for the Owner | Requires confirmation. Ends sharing for everyone while preserving their personal Habits and history. |
| Leave Shared Habit | Red row for a non-Owner Member | Requires confirmation. Ends that Member's shared visibility while preserving their Private Habit. |
| Invitation Sheet | Sheet titled Invite Member | Offers the created Invitation link for sharing or copying. |
| Sharing Progress Screen | Full-screen iCloud icon, spinner, action title, and message | Gives feedback while setting up sharing, creating/canceling an Invitation, stopping/leaving sharing, or removing a Member. It is not a success confirmation. |
| Join Flow | Your Name → Review Habit → Choose Your Habit | The invitation recipient's three-step flow, distinct from the Owner's Share Setup. |

<img src="images/ui-glossary/sharing-controls.png" alt="Habit Settings Sharing Controls with a Pending Invitation, Invite a Member, and Stop Sharing" width="340">

These illustrations use sample Members rendered from the real SwiftUI components. Capturing them does not create an iCloud Shared Habit or send an Invitation.

## App Settings

<img src="images/ui-glossary/app-settings.png" alt="App Settings with Appearance, First day of week, iCloud sync status, Archived Habits, backup, import, recovery, and Delete All Data, followed by Privacy Policy, Support, and Source Code links" width="340">

**App Settings** is the screen titled **Settings**, opened from the gear in Overview. It contains Appearance, First day of week, Sync Status and Sync now, Archived Habits, Export Backup, Import, Recovery Backups, and Delete All Data, followed by What's New and links to the Privacy Policy, Support, and Source Code with the app version beneath them. These apply across the app rather than to one Habit.

**Archived Habits** is the list of preserved Habits excluded from Overview and widgets. **Recovery Backups** is the list of local recovery snapshots. **Import Confirmation** is the preview and choice of Add New Habits or Replace All Data before a Data Import is applied.

## What's New

| Canonical name | Meaning and behavior |
| --- | --- |
| What's New | The sheet that opens over Overview once after an update that added something worth showing. New installs don't see it. If the app was opened from an Invitation or a widget, it waits for the next launch. The What's New row in App Settings opens it again. Avoid “splash screen,” “onboarding,” or “changelog” for this sheet. |
| Highlight | One feature in What's New: a Feature Clip, title, short text, and steps to find it. Next moves on; Done closes the sheet after the last one. Someone who skipped releases sees the Highlights of each, newest first. |
| Feature Clip | The muted, looping recording in a phone outline. With Reduce Motion, or video autoplay off, it shows the finished result and plays once when tapped. |

## Home Screen Widgets

<img src="images/widget-today-small.png" alt="Small Today Widget with eight Habit tiles and the Today Ring" width="180">
<img src="images/widget-today-medium.png" alt="Medium Today Widget with seven Habit tiles and the Today Ring" width="340">
<img src="images/ui-glossary/widget-one.png" alt="Rendered One Habit Home Screen Widget with a Completion Button and Compact Completion Grid" width="180">
<img src="images/ui-glossary/widget-three.png" alt="Rendered Three Habits Home Screen Widget with recent day rows" width="340">
<img src="images/ui-glossary/widget-six.png" alt="Rendered Six Habits Home Screen Widget with recent day rows" width="340">

| Canonical name | Meaning and behavior |
| --- | --- |
| Home Screen Widget | An iOS widget outside the app. Touch and hold it for the system menu, including Edit Widget. This is not the Habit Card Quick Actions menu. |
| One Habit Widget | Small widget with one Habit, a Completion Button, and a Compact Completion Grid. The history opens Habit Detail; the Completion Button logs today. |
| Three Habits Widget / Six Habits Widget | Medium/large widget with three/six Habit rows and ten recent dates. |
| Today Widget | Small or medium widget with up to 8 or 15 chosen Habits as emoji tiles, and the Today Ring. Tiles stretch to fill the widget: fewer Habits get bigger tiles. Tap a tile to log a Completion. Until someone chooses, it shows the Overview's first Habits. |
| Today Ring | The day's total in the Today Widget, such as 4/8. Each completed Habit fills one segment in its own color. Rest Days don't count. One Habit on the small widget has no ring. |
| Widget Habit Row | One Habit's emoji and recent Day Tiles in a multi-Habit widget. |
| Recent Days Strip | The ten dates in a Widget Habit Row. Tap today to cycle Completions; past tiles open Habit Detail rather than log a Completion. |
| Widget Configuration | The system Edit Widget interface for choosing the active Habits to display. |

The Today Widget images are cropped from a Simulator Home Screen. The other widget illustrations are renders of the current widget components, not photographs of a configured Home Screen.

## Example requests using the names

> In Overview, tapping the Compact Completion Grid on the Exercise Habit Card should open Habit Detail without recording a Completion.

> In Habit Detail, keep the Inline Note Editor below the Month Calendar and the Members Section last.

> In Habit Settings, put Invite a Member and Stop Sharing in the same grouped-row style as Habit Actions.

> In the Three Habits Widget, make today's Day Tile easier to distinguish in the Recent Days Strip.

## Code map and screenshot maintenance

| UI names | Implementation |
| --- | --- |
| Overview, Habit Card, Habit Header, badges, Quick Actions | `OpenHabit/App/OverviewView.swift` (`HabitCard`, `quickMenu`) |
| Completion Button, Day Tile, Compact Completion Grid, Member Progress history grid | `OpenHabit/Shared/HabitVisuals.swift` (`CompletionButton`, `DayTile`, `LabeledHistoryGrid`, `HistoryGrid`) |
| Habit Detail, Month Calendar, Inline Note Editor, Day Note Sheet | `OpenHabit/App/HabitDetailView.swift` (`HabitDetailView`, `MonthCalendar`, `selectedDay`, `DayEditor`) |
| Habit Settings, Emoji Picker, Custom Emoji, Habit Actions | `OpenHabit/App/HabitEditor.swift` (`HabitEditor`, `HabitEmojiPicker`, `CustomEmojiPicker`) |
| Members Section, Member Progress, Sharing Controls, Share Setup, Join Flow | `OpenHabit/App/SharedHabitViews.swift` |
| App Settings, Archived Habits, Recovery Backups, Import Confirmation | `OpenHabit/App/SettingsView.swift` |
| What's New, Highlight, Feature Clip | `OpenHabit/App/WhatsNew.swift` (`WhatsNew`, `WhatsNewView`, `PhoneClip`) |
| Home Screen Widgets and Recent Days Strip | `OpenHabit/Shared/HabitWidgetContent.swift`, `OpenHabit/Widgets/OpenHabitWidgets.swift` |
| Today Widget, Today Ring | `OpenHabit/Shared/TodayWidgetContent.swift` (`TodayWidgetContent`, `TodayLayout`, `TodayRing`) |

Screenshots captured on 28 September 2026 using the iPhone 17 Pro simulator and sample data. They document layout and vocabulary, not proof of a TestFlight deployment or live iCloud operation. The source names `HistoryGrid`, `HabitEditor`, and `DayEditor` are implementation names; use the UI names above when discussing the product.

To refresh the screenshots, run the opt-in `HabitDetailUITests/testCaptureUIGlossary` and `WidgetLayoutTests/testCaptureSharedHabitGlossary` tests with `TEST_RUNNER_GENERATE_UI_GLOSSARY=1`. Also run `WidgetLayoutTests/testAllWidgetSizesRender` and `testCompletionGlyphStatesRender`. Export their named attachments from the resulting `.xcresult` and replace the matching files in `docs/images/ui-glossary/`. Normal CI skips the two opt-in captures.
