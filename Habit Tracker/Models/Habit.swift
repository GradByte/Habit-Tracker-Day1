import Foundation
import SwiftData
import SwiftUI

@Model
final class Habit {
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

    init(name: String, emoji: String, colorHex: String) {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
        self.colorHex = colorHex
        self.createdAt = Date()
        self.streak = 0
        self.longestStreak = 0
        self.completedDates = []
        self.lastCompletedDate = nil
        self.shownMilestones = []
        self.reminderEnabled = false
        self.reminderTime = nil
    }

    // MARK: - Computed Properties

    var isCompletedToday: Bool {
        completedDates.contains { Calendar.current.isDateInToday($0) }
    }

    var streakBroken: Bool {
        guard let last = lastCompletedDate else { return false }
        return !Calendar.current.isDateInToday(last) && !Calendar.current.isDateInYesterday(last)
    }

    var color: Color {
        Color(hex: colorHex) ?? .orange
    }

    var totalCompletions: Int {
        completedDates.count
    }

    var pendingMilestone: Int? {
        let milestones = [7, 14, 30, 50, 100]
        return milestones.first { milestone in
            streak >= milestone && !shownMilestones.contains(milestone)
        }
    }

    // MARK: - Streak Management

    func checkAndResetStreakIfNeeded() {
        if streakBroken {
            streak = 0
        }
    }

    func markCompleteToday() {
        guard !isCompletedToday else { return }
        let today = Date()

        if let last = lastCompletedDate {
            if Calendar.current.isDateInYesterday(last) {
                streak += 1
            } else {
                streak = 1
            }
        } else {
            streak = 1
        }

        completedDates.append(today)
        lastCompletedDate = today

        if streak > longestStreak {
            longestStreak = streak
        }
    }

    func markMilestoneShown(_ milestone: Int) {
        if !shownMilestones.contains(milestone) {
            shownMilestones.append(milestone)
        }
    }

    // MARK: - Helpers

    func isCompleted(on date: Date) -> Bool {
        completedDates.contains { Calendar.current.isDate($0, inSameDayAs: date) }
    }

    func weeklyCompletionCount() -> Int {
        let calendar = Calendar.current
        let today = Date()
        return (0..<7).filter { offset in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return false }
            return completedDates.contains { calendar.isDate($0, inSameDayAs: date) }
        }.count
    }
}
