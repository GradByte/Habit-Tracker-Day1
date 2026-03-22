import SwiftUI
import SwiftData

// MARK: - Heatmap Calendar

struct HeatmapCalendarView: View {
    let habit: Habit
    private let columns = 13
    private let rows = 7
    private let cellSize: CGFloat = 14
    private let spacing: CGFloat = 3

    private var cells: [(date: Date, completed: Bool)] {
        let calendar = Calendar.current
        let today = Date()
        // Align to start of current week's Sunday
        let weekday = calendar.component(.weekday, from: today)
        let daysToSunday = weekday - 1
        guard let lastSunday = calendar.date(byAdding: .day, value: -daysToSunday, to: today) else { return [] }

        var result: [(Date, Bool)] = []
        let totalDays = columns * rows
        guard let startDate = calendar.date(byAdding: .day, value: -(totalDays - 1), to: lastSunday) else { return [] }

        for i in 0..<totalDays {
            if let date = calendar.date(byAdding: .day, value: i, to: startDate) {
                let completed = habit.isCompleted(on: date)
                let isFuture = date > today
                result.append((date, completed && !isFuture))
            }
        }
        return result
    }

    private var monthLabels: [String] {
        let calendar = Calendar.current
        let today = Date()
        var seen = Set<Int>()
        var labels: [String] = []
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"

        for col in 0..<columns {
            let dayOffset = -(columns - 1 - col) * 7
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: today) {
                let month = calendar.component(.month, from: date)
                if !seen.contains(month) {
                    seen.insert(month)
                    labels.append(formatter.string(from: date))
                } else {
                    labels.append("")
                }
            }
        }
        return labels
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Month labels
            HStack(spacing: spacing) {
                ForEach(0..<columns, id: \.self) { col in
                    Text(col < monthLabels.count ? monthLabels[col] : "")
                        .font(.system(size: 9, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.4))
                        .frame(width: cellSize)
                }
            }

            // Grid
            HStack(alignment: .top, spacing: spacing) {
                ForEach(0..<columns, id: \.self) { col in
                    VStack(spacing: spacing) {
                        ForEach(0..<rows, id: \.self) { row in
                            let index = col * rows + row
                            if index < cells.count {
                                let cell = cells[index]
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(cell.completed
                                          ? habit.color.opacity(0.85)
                                          : Color.white.opacity(0.07))
                                    .frame(width: cellSize, height: cellSize)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 3)
                                            .stroke(
                                                Calendar.current.isDateInToday(cell.date)
                                                    ? habit.color
                                                    : Color.clear,
                                                lineWidth: 1.5
                                            )
                                    )
                            } else {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.clear)
                                    .frame(width: cellSize, height: cellSize)
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Stats Card

struct StatItemView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)

            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            Text(title)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.45))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Main Detail View

struct HabitDetailView: View {
    @Bindable var habit: Habit
    @Environment(\.dismiss) private var dismiss

    @State private var isEditing = false
    @State private var editName: String = ""
    @State private var editEmoji: String = ""
    @State private var editColorHex: String = ""

    private let cardBackground = Color(hex: "12121A") ?? Color(.systemGray6)
    private let backgroundColor = Color(hex: "0A0A0F") ?? .black

    private let habitEmojis: [String] = [
        "🏃", "💪", "🧘", "🚴", "🏊", "🎯", "🏆", "⚽", "🏋️", "🤸",
        "🥗", "💧", "😴", "📚", "✍️", "💻", "🎨", "🎵", "📝", "🧠",
        "🌿", "☀️", "🌊", "🕯️", "🙏", "🦋", "🌱", "🍎", "❤️", "⭐"
    ]

    private let presetColors: [(String, String)] = [
        ("Red",    "C0392B"), ("Orange", "FF6B35"), ("Amber",  "E67E22"),
        ("Yellow", "F1C40F"), ("Green",  "27AE60"), ("Teal",   "16A085"),
        ("Blue",   "3498DB"), ("Indigo", "2980B9"), ("Purple", "8E44AD"), ("Pink", "E91E8C")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                backgroundColor.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Header card
                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(habit.color.opacity(0.25))
                                    .frame(width: 64, height: 64)
                                Text(habit.emoji)
                                    .font(.system(size: 34))
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(habit.name)
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                Text("Since \(habit.createdAt.shortFormatted)")
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.4))
                            }
                            Spacer()
                            FlameView(streak: habit.streak)
                                .frame(width: 44)
                        }
                        .padding(20)
                        .background(cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 18))

                        // Stats grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            StatItemView(
                                title: "Current\nStreak",
                                value: "\(habit.streak)",
                                icon: "flame.fill",
                                color: habit.streak >= 30 ? .purple : .orange
                            )
                            StatItemView(
                                title: "Longest\nStreak",
                                value: "\(habit.longestStreak)",
                                icon: "trophy.fill",
                                color: .yellow
                            )
                            StatItemView(
                                title: "Total\nCompletions",
                                value: "\(habit.totalCompletions)",
                                icon: "checkmark.circle.fill",
                                color: .green
                            )
                        }

                        // Heatmap
                        VStack(alignment: .leading, spacing: 14) {
                            Text("ACTIVITY")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .tracking(1.5)
                                .foregroundColor(.white.opacity(0.4))

                            HeatmapCalendarView(habit: habit)
                                .frame(maxWidth: .infinity, alignment: .center)

                            HStack(spacing: 6) {
                                Spacer()
                                Text("Less")
                                    .font(.system(size: 10, design: .rounded))
                                    .foregroundColor(.white.opacity(0.3))
                                ForEach([0.1, 0.3, 0.6, 0.85], id: \.self) { opacity in
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(habit.color.opacity(opacity))
                                        .frame(width: 12, height: 12)
                                }
                                Text("More")
                                    .font(.system(size: 10, design: .rounded))
                                    .foregroundColor(.white.opacity(0.3))
                            }
                        }
                        .padding(20)
                        .background(cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 18))

                        // Edit section
                        if isEditing {
                            editSection
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle(habit.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.white.opacity(0.7))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(isEditing ? "Save" : "Edit") {
                        if isEditing {
                            saveEdits()
                        } else {
                            startEditing()
                        }
                    }
                    .foregroundColor(habit.color)
                    .fontWeight(.semibold)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var editSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("EDIT HABIT")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .tracking(1.5)
                .foregroundColor(.white.opacity(0.4))

            // Name field
            TextField("Habit name", text: $editName)
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke((Color(hex: editColorHex) ?? .orange).opacity(0.4), lineWidth: 1)
                )
                .onChange(of: editName) { _, val in
                    if val.count > 40 { editName = String(val.prefix(40)) }
                }

            // Emoji
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(habitEmojis, id: \.self) { emoji in
                        Button(action: { editEmoji = emoji }) {
                            Text(emoji)
                                .font(.system(size: 24))
                                .frame(width: 46, height: 46)
                                .background(
                                    Circle().fill(editEmoji == emoji
                                                  ? (Color(hex: editColorHex) ?? .orange).opacity(0.25)
                                                  : Color.white.opacity(0.06))
                                )
                                .overlay(
                                    Circle().stroke(editEmoji == emoji
                                                    ? (Color(hex: editColorHex) ?? .orange)
                                                    : Color.clear, lineWidth: 2)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Color swatches
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(presetColors, id: \.1) { _, hex in
                        Button(action: { editColorHex = hex }) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: hex) ?? .orange)
                                    .frame(width: 36, height: 36)
                                if editColorHex == hex {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(20)
        .background(Color(hex: "12121A") ?? .black)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func startEditing() {
        editName = habit.name
        editEmoji = habit.emoji
        editColorHex = habit.colorHex
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isEditing = true
        }
    }

    private func saveEdits() {
        let trimmed = editName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        habit.name = trimmed
        habit.emoji = editEmoji
        habit.colorHex = editColorHex
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isEditing = false
        }
    }
}
