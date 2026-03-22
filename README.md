# 🔥 Habit Tracker

A beautiful, feature-rich habit tracking app for iOS built with SwiftUI and SwiftData. Track your daily habits, maintain streaks, and celebrate milestones — all with a premium dark-themed UI.

## Features

### Core
- **Persistent storage** via SwiftData — habits and history survive app restarts with zero configuration
- **Streak tracking** — consecutive day streaks with automatic reset detection when a day is missed
- **One-tap completion** — mark a habit done for today with a satisfying spring animation and haptic feedback
- **Swipe to delete** with confirmation alert to prevent accidental removal

### Visuals
- **Animated splash screen** with a pulsing flame, orbital sparkle particles (Canvas + TimelineView), and a fade-in tagline
- **Per-habit color theming** — each card uses a gradient derived from the habit's chosen color
- **Flame streak indicator** with three visual states:
  - Grey flame — no active streak
  - Orange/yellow flame — active streak (1–29 days), glowing aura at 7+ days
  - Blue/purple flame — legendary streak (30+ days) with intense glow
- **Weekly progress ring** — a thin Canvas arc showing completions out of the last 7 days

### Add Habit
- Scrollable emoji picker (30 curated emojis across fitness, wellness, learning, and mindfulness)
- 10 preset color swatches with checkmark overlay on selection
- Daily reminder toggle with time picker — schedules a local `UNUserNotification` with the habit's unique ID

### Habit Detail
- **Activity heatmap** — GitHub-style 13-week grid rendered with SwiftUI views, colored by the habit's theme
- **Stats grid** — current streak, longest streak, total completions, join date
- **Inline editing** — tap Edit to update the name, emoji, and color without leaving the sheet

### Milestone Celebrations
- Full-screen confetti overlay (Canvas + TimelineView) when a streak hits 7, 14, 30, 50, or 100 days
- Each milestone has a unique title, subtitle, and gradient badge
- Milestones are tracked per-habit so they never repeat

### Sort & Filter
- Toolbar sort menu: Date Added, Name, Streak (highest first), Completion (incomplete first)

---

## Tech Stack

| Layer | Technology |
|---|---|
| UI | SwiftUI |
| Persistence | SwiftData |
| Notifications | UserNotifications (UNUserNotificationCenter) |
| Animations | SwiftUI spring animations, Canvas, TimelineView |
| Architecture | `@Observable` ViewModel + `@Query` / `@Environment(\.modelContext)` |
| Dependencies | **None** — zero third-party packages |

---

## Requirements

| | Minimum |
|---|---|
| iOS | 26.0 |
| Xcode | 26.0 |
| Swift | 5.10 |

---

## Getting Started

1. **Clone the repo**
   ```bash
   git clone https://github.com/your-username/habit-tracker.git
   cd habit-tracker
   ```

2. **Open in Xcode**
   ```bash
   open "Habit Tracker.xcodeproj"
   ```

3. **Select a simulator or device** — iOS 26 simulator recommended.

4. **Run** (`⌘R`) — no additional setup, no package resolution needed.

> **Note:** To test local notifications, run on a **physical device**. The iOS Simulator does not deliver scheduled `UNCalendarNotificationTrigger` notifications by default.

---

## Project Structure

```
Habit Tracker/
├── Habit_TrackerApp.swift          # App entry point, SwiftData container, splash → main transition
├── Models/
│   └── Habit.swift                 # @Model: all properties, streak logic, milestone detection
├── Views/
│   ├── SplashView.swift            # Animated flame + particle splash screen
│   ├── MainView.swift              # Habit list, summary card, sort menu, FAB
│   ├── HabitCardView.swift         # Gradient card, FlameView, WeeklyProgressRing, checkmark
│   ├── AddHabitView.swift          # New habit form: emoji picker, color swatches, reminder
│   ├── HabitDetailView.swift       # Heatmap calendar, stats grid, inline edit
│   └── MilestoneOverlayView.swift  # Full-screen confetti + milestone badge
├── ViewModels/
│   └── HabitViewModel.swift        # @Observable: sort/filter, streak reset, milestone trigger
├── Utilities/
│   └── NotificationManager.swift   # UNUserNotificationCenter async wrapper
└── Extensions/
    ├── Color+Hex.swift             # Color(hex:) initializer + darkened() helper
    └── Date+Helpers.swift          # isToday, isSameDay, formatting helpers
```

---

## Data Model

```swift
@Model final class Habit {
    var id: UUID
    var name: String
    var emoji: String
    var colorHex: String
    var createdAt: Date
    var streak: Int
    var longestStreak: Int
    var completedDates: [Date]
    var lastCompletedDate: Date?
    var shownMilestones: [Int]
    var reminderEnabled: Bool
    var reminderTime: Date?
}
```

Streak logic is handled entirely inside the model:
- `isCompletedToday` — checks `completedDates` against today using `Calendar.current.isDateInToday`
- `streakBroken` — true if `lastCompletedDate` is before yesterday
- `markCompleteToday()` — appends today, increments streak (or resets to 1 on a gap), updates `longestStreak`
- `pendingMilestone` — returns the next unshown milestone (7 / 14 / 30 / 50 / 100) if the current streak qualifies

---

## Accent Color

The global accent color is set to `#FF6B35` (warm orange) via `AccentColor.colorset` in the asset catalog, applied system-wide through `ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME`.

---

## License

This project is available under the [MIT License](LICENSE).
