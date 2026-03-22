import SwiftUI
import SwiftData

struct SummaryCardView: View {
    let habits: [Habit]

    private var completedCount: Int {
        habits.filter(\.isCompletedToday).count
    }

    private var allDone: Bool {
        !habits.isEmpty && completedCount == habits.count
    }

    private var summaryMessage: String {
        if habits.isEmpty { return "Add your first habit below!" }
        if allDone { return "Amazing! All habits done today 🎉" }
        if completedCount == 0 { return "Start your streak today!" }
        return "Keep going, you're doing great!"
    }

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(summaryMessage)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(2)

                Text("\(completedCount) of \(habits.count) done today")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.5))
            }

            Spacer()

            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.1), lineWidth: 4)
                    .frame(width: 54, height: 54)

                if !habits.isEmpty {
                    Circle()
                        .trim(from: 0, to: Double(completedCount) / Double(habits.count))
                        .stroke(
                            allDone
                                ? LinearGradient(colors: [.green, .mint], startPoint: .topLeading, endPoint: .bottomTrailing)
                                : LinearGradient(colors: [Color(hex: "FF6B35") ?? .orange, Color(hex: "FFD93D") ?? .yellow], startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: 4, lineCap: .round)
                        )
                        .frame(width: 54, height: 54)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: completedCount)
                }

                Text("\(completedCount)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(
            LinearGradient(
                colors: [Color(hex: "1A1A28") ?? .black, Color(hex: "141420") ?? .black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}

struct MainView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query var habits: [Habit]

    @State private var viewModel = HabitViewModel()
    @State private var showingAddHabit = false
    @State private var habitToDelete: Habit?
    @State private var selectedHabit: Habit?
    @State private var fabPressed = false

    private let backgroundColor = Color(hex: "0A0A0F") ?? .black

    private var sortedHabits: [Habit] {
        viewModel.sorted(habits)
    }

    private var todayString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: Date())
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                backgroundColor.ignoresSafeArea()

                ScrollView {
                    LazyVStack(spacing: 0) {
                        // Header
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("My Habits")
                                    .font(.system(size: 34, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)

                                Text(todayString)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.4))
                            }

                            Spacer()

                            Menu {
                                Picker("Sort by", selection: $viewModel.sortOption) {
                                    ForEach(SortOption.allCases) { option in
                                        Text(option.rawValue).tag(option)
                                    }
                                }
                            } label: {
                                Image(systemName: "arrow.up.arrow.down.circle.fill")
                                    .font(.system(size: 26))
                                    .foregroundColor(Color(hex: "FF6B35") ?? .orange)
                                    .shadow(color: (Color(hex: "FF6B35") ?? .orange).opacity(0.4), radius: 6)
                            }
                            .padding(.top, 6)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 16)

                        // Summary card
                        SummaryCardView(habits: Array(habits))
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)

                        // Habit list or empty state
                        if habits.isEmpty {
                            emptyStateView
                                .padding(.top, 60)
                        } else {
                            VStack(spacing: 10) {
                                ForEach(sortedHabits) { habit in
                                    HabitCardView(
                                        habit: habit,
                                        onComplete: {
                                            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                                viewModel.completeHabit(habit)
                                            }
                                        },
                                        onDelete: {
                                            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                                            habitToDelete = habit
                                        },
                                        onTap: {
                                            selectedHabit = habit
                                        }
                                    )
                                    .transition(.asymmetric(
                                        insertion: .move(edge: .trailing).combined(with: .opacity),
                                        removal: .move(edge: .leading).combined(with: .opacity)
                                    ))
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 100)
                        }
                    }
                }

                // FAB button
                Button(action: {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        fabPressed = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        fabPressed = false
                        showingAddHabit = true
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "FF6B35") ?? .orange, Color(hex: "FF4500") ?? .red],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 62, height: 62)
                            .shadow(color: (Color(hex: "FF6B35") ?? .orange).opacity(0.5), radius: 14)

                        Image(systemName: "plus")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .scaleEffect(fabPressed ? 0.88 : 1.0)
                .padding(.trailing, 24)
                .padding(.bottom, 40)

                // Milestone overlay
                if let milestone = viewModel.showingMilestone {
                    MilestoneOverlayView(
                        milestone: milestone.milestone,
                        habitName: milestone.habit.name,
                        emoji: milestone.habit.emoji,
                        onDismiss: {
                            withAnimation(.easeOut(duration: 0.3)) {
                                viewModel.dismissMilestone()
                            }
                        }
                    )
                    .transition(.opacity)
                    .zIndex(100)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView()
            }
            .sheet(item: $selectedHabit) { habit in
                HabitDetailView(habit: habit)
            }
            .alert("Delete Habit", isPresented: Binding(
                get: { habitToDelete != nil },
                set: { if !$0 { habitToDelete = nil } }
            )) {
                Button("Delete", role: .destructive) {
                    if let habit = habitToDelete {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            viewModel.deleteHabit(habit, context: modelContext)
                        }
                        habitToDelete = nil
                    }
                }
                Button("Cancel", role: .cancel) {
                    habitToDelete = nil
                }
            } message: {
                if let habit = habitToDelete {
                    Text("Are you sure you want to delete \"\(habit.name)\"? Your streak and all history will be lost.")
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            viewModel.resetBrokenStreaks(in: Array(habits))
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                viewModel.resetBrokenStreaks(in: Array(habits))
            }
        }
    }

    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Text("🔥")
                .font(.system(size: 72))

            Text("No habits yet.")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            Text("Start your streak today!")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.4))

            Button(action: { showingAddHabit = true }) {
                Text("Add First Habit")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "FF6B35") ?? .orange, Color(hex: "FF4500") ?? .red],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: (Color(hex: "FF6B35") ?? .orange).opacity(0.4), radius: 10)
            }
            .padding(.top, 8)
        }
        .padding(.horizontal, 40)
    }
}
