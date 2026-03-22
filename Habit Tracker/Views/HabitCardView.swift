import SwiftUI

struct WeeklyProgressRing: View {
    let completedDays: Int
    let color: Color
    let size: CGFloat

    private var progress: Double {
        Double(completedDays) / 7.0
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: 3)
                .frame(width: size, height: size)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: 3, lineCap: .round)
                )
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-90))

            Text("\(completedDays)")
                .font(.system(size: size * 0.32, weight: .bold, design: .rounded))
                .foregroundColor(color)
        }
    }
}

struct FlameView: View {
    let streak: Int
    @State private var glowScale: CGFloat = 1.0

    private var flameColor: LinearGradient {
        if streak == 0 {
            return LinearGradient(colors: [.gray.opacity(0.4), .gray.opacity(0.2)], startPoint: .bottom, endPoint: .top)
        } else if streak >= 30 {
            return LinearGradient(colors: [Color(hex: "7B2FBE") ?? .purple, Color(hex: "3D9BE9") ?? .blue], startPoint: .bottom, endPoint: .top)
        } else {
            return LinearGradient(colors: [Color(hex: "FF6B35") ?? .orange, Color(hex: "FFD93D") ?? .yellow], startPoint: .bottom, endPoint: .top)
        }
    }

    private var shadowColor: Color {
        if streak == 0 { return .clear }
        if streak >= 30 { return .purple }
        return .orange
    }

    private var flameSize: CGFloat {
        if streak >= 7 { return 28 } else { return 22 }
    }

    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "flame.fill")
                .font(.system(size: flameSize))
                .foregroundStyle(flameColor)
                .shadow(color: shadowColor.opacity(streak >= 7 ? 0.8 : 0), radius: streak >= 30 ? 12 : 8)
                .scaleEffect(streak >= 7 ? glowScale : 1.0)

            if streak > 0 {
                Text("\(streak)")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
            }
        }
        .onAppear {
            if streak >= 7 {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    glowScale = 1.15
                }
            }
        }
        .onChange(of: streak) { _, newStreak in
            glowScale = 1.0
            if newStreak >= 7 {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    glowScale = 1.15
                }
            }
        }
    }
}

struct HabitCardView: View {
    let habit: Habit
    let onComplete: () -> Void
    let onDelete: () -> Void
    let onTap: () -> Void

    @State private var checkmarkScale: CGFloat = 1.0
    @State private var cardBounce: CGFloat = 0

    private var cardGradient: LinearGradient {
        let base = habit.color
        return LinearGradient(
            colors: [base.darkened(by: 0.45), base.darkened(by: 0.3)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        HStack(spacing: 14) {
            // Emoji circle
            ZStack {
                Circle()
                    .fill(habit.color.opacity(0.25))
                    .frame(width: 50, height: 50)
                Text(habit.emoji)
                    .font(.system(size: 26))
            }

            // Name + stats
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)

                Text("Best: \(habit.longestStreak) days")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.45))
            }

            Spacer()

            // Weekly ring
            WeeklyProgressRing(
                completedDays: habit.weeklyCompletionCount(),
                color: habit.color,
                size: 38
            )

            // Flame streak
            FlameView(streak: habit.streak)
                .frame(width: 36)

            // Checkmark button
            Button(action: {
                guard !habit.isCompletedToday else { return }
                withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) {
                    checkmarkScale = 1.4
                }
                withAnimation(.spring(response: 0.35, dampingFraction: 0.55).delay(0.15)) {
                    checkmarkScale = 1.0
                }
                onComplete()
            }) {
                ZStack {
                    Circle()
                        .fill(habit.isCompletedToday ? Color.green.opacity(0.25) : Color.white.opacity(0.1))
                        .frame(width: 38, height: 38)

                    Image(systemName: habit.isCompletedToday ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(habit.isCompletedToday ? .green : .white.opacity(0.5))
                }
            }
            .scaleEffect(checkmarkScale)
            .buttonStyle(.plain)
            .disabled(habit.isCompletedToday)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(cardGradient)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(habit.color.opacity(0.3), lineWidth: 1)
        )
        .offset(y: cardBounce)
        .contentShape(Rectangle())
        .onTapGesture {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onTap()
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash.fill")
            }
        }
    }
}
