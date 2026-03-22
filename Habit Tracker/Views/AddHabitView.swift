import SwiftUI
import SwiftData

private let habitEmojis: [String] = [
    "🏃", "💪", "🧘", "🚴", "🏊", "🎯", "🏆", "⚽", "🏋️", "🤸",
    "🥗", "💧", "😴", "📚", "✍️", "💻", "🎨", "🎵", "📝", "🧠",
    "🌿", "☀️", "🌊", "🕯️", "🙏", "🦋", "🌱", "🍎", "❤️", "⭐"
]

private let presetColors: [(name: String, hex: String)] = [
    ("Red",    "C0392B"), ("Orange", "FF6B35"), ("Amber",  "E67E22"),
    ("Yellow", "F1C40F"), ("Green",  "27AE60"), ("Teal",   "16A085"),
    ("Blue",   "3498DB"), ("Indigo", "2980B9"), ("Purple", "8E44AD"),
    ("Pink",   "E91E8C")
]

struct AddHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var selectedEmoji: String = "🏃"
    @State private var selectedColorHex: String = "FF6B35"
    @State private var reminderEnabled: Bool = false
    @State private var reminderTime: Date = Calendar.current.date(
        bySettingHour: 8, minute: 0, second: 0, of: Date()
    ) ?? Date()
    @State private var showPermissionDeniedAlert: Bool = false

    private let backgroundColor = Color(hex: "0A0A0F") ?? .black
    private let cardBackground = Color(hex: "12121A") ?? Color(.systemGray6)

    private var selectedColor: Color {
        Color(hex: selectedColorHex) ?? .orange
    }

    private var saveDisabled: Bool {
        name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ZStack {
                backgroundColor.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        nameSection
                        emojiSection
                        colorSection
                        reminderSection
                        saveButton
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .alert("Notifications Disabled", isPresented: $showPermissionDeniedAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Enable notifications in Settings to use daily reminders.")
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Sections

    @ViewBuilder
    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("HABIT NAME")
            ZStack(alignment: .trailing) {
                TextField("e.g. Morning Run", text: $name)
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(selectedColor.opacity(0.4), lineWidth: 1)
                    )
                    .onChange(of: name) { _, newValue in
                        if newValue.count > 40 { name = String(newValue.prefix(40)) }
                    }

                Text("\(name.count)/40")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.3))
                    .padding(.trailing, 12)
                    .allowsHitTesting(false)
            }
        }
    }

    @ViewBuilder
    private var emojiSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("CHOOSE EMOJI")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(habitEmojis, id: \.self) { emoji in
                        emojiButton(emoji)
                            .padding(.vertical, 10)
                    }
                }
                .padding(.horizontal, 2)
            }
            .padding(.vertical, 10)
        }
    }

    @ViewBuilder
    private func emojiButton(_ emoji: String) -> some View {
        let isSelected = selectedEmoji == emoji
        Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                selectedEmoji = emoji
            }
        }) {
            Text(emoji)
                .font(.system(size: 26))
                .frame(width: 52, height: 52)
                .background(
                    Circle().fill(isSelected ? selectedColor.opacity(0.25) : cardBackground)
                )
                .overlay(
                    Circle().stroke(isSelected ? selectedColor : Color.clear, lineWidth: 2.5)
                )
                .scaleEffect(isSelected ? 1.0 : 0.9)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var colorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("CHOOSE COLOR")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(presetColors, id: \.hex) { preset in
                        colorSwatchButton(preset)
                            .padding(.vertical, 10)
                    }
                }
                .padding(.horizontal, 2)
            }
            .padding(.vertical, 10)
        }
    }

    @ViewBuilder
    private func colorSwatchButton(_ preset: (name: String, hex: String)) -> some View {
        let isSelected = selectedColorHex == preset.hex
        let swatchColor = Color(hex: preset.hex) ?? .orange
        Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                selectedColorHex = preset.hex
            }
        }) {
            ZStack {
                Circle()
                    .fill(swatchColor)
                    .frame(width: 42, height: 42)
                    .shadow(color: swatchColor.opacity(0.5), radius: isSelected ? 8 : 0)
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .scaleEffect(isSelected ? 1.0 : 0.9)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("DAILY REMINDER")
            VStack(spacing: 0) {
                reminderToggleRow
                if reminderEnabled {
                    Divider()
                        .background(Color.white.opacity(0.08))
                        .padding(.horizontal, 16)
                    reminderTimePicker
                }
            }
            .background(cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
    }

    @ViewBuilder
    private var reminderToggleRow: some View {
        Toggle(isOn: $reminderEnabled.animation()) {
            HStack(spacing: 12) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 16))
                    .foregroundColor(selectedColor)
                    .frame(width: 28, height: 28)
                    .background(selectedColor.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                Text("Daily Reminder")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
            }
        }
        .tint(selectedColor)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .onChange(of: reminderEnabled) { _, enabled in
            guard enabled else { return }
            Task {
                let granted = await NotificationManager.shared.requestPermission()
                if !granted {
                    reminderEnabled = false
                    showPermissionDeniedAlert = true
                }
            }
        }
    }

    @ViewBuilder
    private var reminderTimePicker: some View {
        DatePicker("Remind me at", selection: $reminderTime, displayedComponents: .hourAndMinute)
            .datePickerStyle(.compact)
            .foregroundColor(.white)
            .tint(selectedColor)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .colorScheme(.dark)
    }

    @ViewBuilder
    private var saveButton: some View {
        Button(action: saveHabit) {
            Text("Create Habit")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(saveDisabled ? .white.opacity(0.4) : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(saveButtonBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: saveDisabled ? .clear : selectedColor.opacity(0.4), radius: 12)
        }
        .disabled(saveDisabled)
        .padding(.top, 8)
    }

    private var saveButtonBackground: some View {
        Group {
            if saveDisabled {
                RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.1))
            } else {
                RoundedRectangle(cornerRadius: 16).fill(
                    LinearGradient(
                        colors: [selectedColor, selectedColor.darkened(by: -0.1)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            }
        }
    }

    // MARK: - Helpers

    @ViewBuilder
    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .tracking(1.5)
            .foregroundColor(.white.opacity(0.4))
    }

    private func saveHabit() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let habit = Habit(name: trimmed, emoji: selectedEmoji, colorHex: selectedColorHex)
        habit.reminderEnabled = reminderEnabled
        habit.reminderTime = reminderEnabled ? reminderTime : nil
        modelContext.insert(habit)

        if reminderEnabled {
            Task {
                await NotificationManager.shared.scheduleHabitReminder(
                    habitID: habit.id.uuidString,
                    habitName: habit.name,
                    emoji: habit.emoji,
                    time: reminderTime
                )
            }
        }

        dismiss()
    }
}
