import SwiftUI
import SwiftData

enum SortOption: String, CaseIterable, Identifiable {
    case created = "Date Added"
    case name = "Name"
    case streak = "Streak"
    case completion = "Completion"

    var id: String { rawValue }
}

@Observable
final class HabitViewModel {
    var sortOption: SortOption = .created
    var showingMilestone: (habit: Habit, milestone: Int)?

    func sorted(_ habits: [Habit]) -> [Habit] {
        switch sortOption {
        case .created:
            return habits.sorted { $0.createdAt < $1.createdAt }
        case .name:
            return habits.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .streak:
            return habits.sorted { $0.streak > $1.streak }
        case .completion:
            return habits.sorted { !$0.isCompletedToday && $1.isCompletedToday }
        }
    }

    func resetBrokenStreaks(in habits: [Habit]) {
        for habit in habits {
            habit.checkAndResetStreakIfNeeded()
        }
    }

    func completeHabit(_ habit: Habit) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        habit.markCompleteToday()

        if let milestone = habit.pendingMilestone {
            showingMilestone = (habit, milestone)
        }
    }

    func dismissMilestone() {
        if let (habit, milestone) = showingMilestone {
            habit.markMilestoneShown(milestone)
        }
        showingMilestone = nil
    }

    func deleteHabit(_ habit: Habit, context: ModelContext) {
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        NotificationManager.shared.cancelHabitReminder(habitID: habit.id.uuidString)
        context.delete(habit)
    }
}
