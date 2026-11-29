# Open Habit

This context describes personal and shared habits and the daily record a person builds by practising them.

For screen and interface component names, see the [illustrated UI glossary](docs/ui-glossary.md).

## Language

**Habit**:
A positive behaviour a person intends to practise regularly. A Habit has a name, emoji, color, one-sentence Habit Description, Daily Target, and optional Streak Goal, and remains active until it is archived or deleted.
_Avoid_: Goal, task, avoidance habit

**Shared Habit**:
A previously personal Habit opened in place to an invited group of at most ten Members using one common definition, rather than copied into a second Habit. Each Member has separate Habit Days and records only their own Completions.
_Avoid_: Dashboard, challenge, shared progress

**Member**:
A person participating in a Shared Habit who can see the other Members' Completion counts and derived progress. Every Member records only their own progress; Day Notes remain private and there are no passive observers.
_Avoid_: Subscriber, follower, observer

**Member Name**:
A short name a Member chooses for one Shared Habit and may change only for themselves. It identifies them within that Shared Habit rather than forming a global profile.
_Avoid_: Account name, username

**Member Color**:
A color from a fixed ten-color palette that reinforces a Member's identity within one Shared Habit, assigned automatically on joining and editable only by that Member. Member Name and position remain visible so identity never depends on color alone.
_Avoid_: Habit color, global profile color

**Owner**:
The Member who controls a Shared Habit's common definition. Owner changes apply to every Member, while other Members may record their own progress but cannot change the definition.
_Avoid_: Creator, administrator

**Shared History**:
The portion of a Member's Habit Days visible to every current and future Member of a Shared Habit. The Owner chooses full history or a fresh start when sharing; a joining Member shares full history by connecting an existing Habit or starts fresh with a new Habit, and stops sharing only by leaving.
_Avoid_: Public history, copied history

**Invitation**:
A private, single-use offer that reserves one Member place until it is accepted or cancelled and does not expire automatically. The first person to accept becomes a Member immediately, without further Owner approval.
_Avoid_: Public link, reusable invitation, membership request

**Stop Sharing**:
The Owner's action that ends a Shared Habit for everyone while preserving every Member's Habit and personal history as a Private Habit. If the Owner later wants to delete their Habit, they use the ordinary Habit deletion flow.
_Avoid_: Shared Habit deletion, archive, ownership transfer

**Private Habit**:
A Habit practised by one person and not visible to other people. A Member who leaves or is removed, or an Owner who stops sharing, keeps their Habit and personal history as a Private Habit.
_Avoid_: Local Habit, unshared copy

**Habit Description**:
A one-sentence explanation of a Habit.
_Avoid_: Instructions, long description

**Completion**:
One recorded occurrence of performing a Habit. A Habit may have multiple Completions on the same day, but quick logging stops when the Daily Target is reached.
_Avoid_: Check-in, tick

**Daily Target**:
The current Habit-level threshold used to interpret every Habit Day and cap new Completions. Changing it re-evaluates all past and present Habit Days.
_Avoid_: Historical target, streak goal

**Counter Habit**:
A Habit that records an amount, such as pushups, glasses, kilometres or minutes, instead of checking off. Each quick log adds the Habit's step (1 by default), there is no Daily Target, and any amount completes the Habit Day. History tiles show the amount, shaded against the Habit's own 90th-percentile day.
_Avoid_: Quantity goal, numeric target

**Daily Progress**:
The comparison between a Habit Day's Completion count and the Habit’s current Daily Target: empty, in progress, or complete. It is derived from those values rather than recorded independently; there is no separate overachievement or failure state.
_Avoid_: Stored status, failed day

**Schedule**:
The weekdays a Habit is meant to be practised on: every day by default, or specific days such as weekdays. It is part of a Shared Habit's common definition. Changing it re-reads all past Habit Days, like the Daily Target.
_Avoid_: Frequency, recurrence rule

**Rest Day**:
A day outside a Habit's Schedule. The Habit appears under Rest today on the Overview with no Completion Button, and is not logged from widgets or the Watch. A Rest Day never breaks or extends a Current Streak; a Completion recorded on one in Habit Detail is a bonus day that still counts toward the Month Total.
_Avoid_: Skip day, off day, missed day

**Streak Goal**:
An optional rule for deriving a Current Streak. A Daily Streak Goal requires one completed Habit Day per scheduled day; a Weekly Streak Goal requires a chosen number of completed scheduled Habit Days, from one up to the days in the Schedule, in each calendar week, using one common first day of week for all Members of a Shared Habit. For a Counter Habit the goal is an amount instead: a Daily Streak Goal requires each day to reach it, and a Weekly Streak Goal requires the week's total to reach it. It starts at one step and the person can set any amount.
_Avoid_: Stored streak, Completion Target

**Current Streak**:
The number of consecutive days or weeks that satisfy a Habit's Streak Goal. It is derived from Habit Days using the current Daily Target and Streak Goal. An unfinished current day or week does not break it.
_Avoid_: Saved streak count

**Month Total**:
The sum of all Completions for a Habit in the calendar month currently visible in Habit Detail.
_Avoid_: Completed days, monthly streak

**Habit Day**:
One Habit on one local calendar date, including its Completion count and optional Day Note. Its date is fixed when recorded, and an empty Habit Day means only that no Completions were recorded.
_Avoid_: Entry, log

**Day Note**:
Optional plain-text commentary attached to one Habit Day. There is at most one Day Note per Habit Day, and it may contain up to 500 characters across multiple lines.
_Avoid_: Habit note, journal entry

**Archived Habit**:
A Private Habit preserved with its history but excluded from current tracking views and widgets. Shared Habits cannot be archived.
_Avoid_: Deleted habit, inactive habit

**Category**:
A person's private named grouping of Habits. A Habit may belong to multiple Categories, each Member organizes a Shared Habit independently, and a Category may have no Habits.
_Avoid_: Habit, schedule

**Data Import**:
Bringing Habits and their related data into Open Habit from a selected Open Habit backup or supported third-party export. Add New Habits preserves current data and adds only previously unseen Habit identifiers; Replace All Data restores the selected data in place of the current data.
_Avoid_: Merge existing Habits, refresh existing Habits
