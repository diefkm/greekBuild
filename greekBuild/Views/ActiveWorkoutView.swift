import SwiftUI
import SwiftData
import Observation

// Data model for tracking individual sets in an active workout
struct WorkoutSet: Identifiable {
    let id = UUID()
    var weight: Double?
    var reps: Int?
    var isCompleted: Bool = false
}

struct ActiveWorkoutView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allExercises: [Exercise]
    @Query(sort: \ExerciseSetLog.timestamp) private var allLogs: [ExerciseSetLog]

    @AppStorage("savedEquipmentList") private var savedEquipmentList: String = "body only,dumbbell,barbell"
    @AppStorage("fitnessGoal") private var goalRaw: String = FitnessGoal.improveFitness.rawValue
    @AppStorage("experienceLevel") private var experienceRaw: String = ExperienceLevel.beginner.rawValue

    @State private var engine: RecommendationEngine
    private let overrideSplit: SplitCategory?

    @State private var currentRoutine: [Exercise] = []
    @State private var setsByExercise: [String: [WorkoutSet]] = [:]
    @State private var selectedExercise: Exercise? = nil
    @State private var hasHydratedRecovery: Bool = false

    @State private var showRestTimer: Bool = false
    @State private var showFinishAlert: Bool = false
    @State private var showNoCompletedSetsAlert: Bool = false
    @State private var currentSplit: SplitCategory = .push

    init(engine: RecommendationEngine = RecommendationEngine(), overrideSplit: SplitCategory? = nil) {
        self._engine = State(initialValue: engine)
        self.overrideSplit = overrideSplit
    }

    private var fitnessGoal: FitnessGoal {
        FitnessGoal(rawValue: goalRaw) ?? .improveFitness
    }

    private var experienceLevel: ExperienceLevel {
        ExperienceLevel(rawValue: experienceRaw) ?? .beginner
    }

    private var allowedEquipment: Set<Exercise.Equipment> {
        let rawValues = savedEquipmentList.split(separator: ",").map(String.init)
        return Set(rawValues.compactMap { Exercise.Equipment(rawValue: $0) })
    }

    var body: some View {
        NavigationStack {
            ZStack {
                List {
                    if currentRoutine.isEmpty {
                        ContentUnavailableView(
                            allExercises.isEmpty ? "Loading..." : "No Matching Exercises",
                            systemImage: "dumbbell",
                            description: Text(
                                allExercises.isEmpty
                                    ? "Preparing your exercise library."
                                    : "Adjust your equipment or profile settings, then refresh."
                            )
                        )
                    } else {
                        // Fitbod-style Header
                        VStack(alignment: .leading, spacing: 4) {
                            Text("TODAY'S WORKOUT")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundStyle(.secondary)
                            Text("\(currentSplit.displayName) Split")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                        .padding(.bottom, 8)

                        // Exercise List with Inline Sets
                        ForEach(currentRoutine) { exercise in
                            Section {
                                FitbodExerciseRow(
                                    exercise: exercise,
                                    sets: bindingForSets(of: exercise),
                                    onInfoTapped: { selectedExercise = exercise }
                                )
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollDismissesKeyboard(.interactively)
                .safeAreaInset(edge: .bottom) {
                    if !showRestTimer && !currentRoutine.isEmpty {
                        Button {
                            NotificationManager.requestAuthorization()
                            withAnimation { showRestTimer = true }
                        } label: {
                            HStack {
                                Image(systemName: "timer")
                                Text("Rest Timer")
                            }
                            .font(.headline)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .foregroundStyle(Color.accentColor)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: -2)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }

                // Rest Timer Overlay Presentation
                if showRestTimer {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture {
                            NotificationManager.cancelRestTimer()
                            withAnimation { showRestTimer = false }
                        }
                        .zIndex(1)

                    VStack {
                        Spacer()
                        RestTimerOverlay(
                            initialSeconds: fitnessGoal.restSeconds,
                            onDismiss: { withAnimation { showRestTimer = false } }
                        )
                        .padding(.horizontal)
                        .padding(.bottom, 32)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    .zIndex(2)
                }
            }
            .navigationTitle("Workout")
            .onAppear {
                hydrateAndInitializeIfNeeded()
            }
            .onChange(of: allExercises.count) { _, _ in
                hydrateAndInitializeIfNeeded()
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: generateRoutine) {
                        Image(systemName: "arrow.clockwise")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Finish") {
                        finishWorkout()
                    }
                    .fontWeight(.bold)
                    .disabled(currentRoutine.isEmpty)
                }
            }
            .alert("Workout Complete!", isPresented: $showFinishAlert) {
                Button("Done", role: .cancel) { generateRoutine() }
            } message: {
                Text("Great job! Your workout and muscle recovery data have been saved.")
            }
            .alert("No Completed Sets", isPresented: $showNoCompletedSetsAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Check off at least one completed set before finishing your workout.")
            }
            .sheet(item: $selectedExercise) { exercise in
                ExerciseModal(exercise: exercise)
                    .presentationDetents([.medium, .large])
            }
        }
    }

    private func bindingForSets(of exercise: Exercise) -> Binding<[WorkoutSet]> {
        Binding(
            get: { setsByExercise[exercise.id] ?? [WorkoutSet(), WorkoutSet(), WorkoutSet()] },
            set: { setsByExercise[exercise.id] = $0 }
        )
    }

    private func hydrateAndInitializeIfNeeded() {
        guard !allExercises.isEmpty else { return }
        if !hasHydratedRecovery {
            engine.hydrateRecovery(from: allLogs, exercises: allExercises)
            hasHydratedRecovery = true
        }
        if currentRoutine.isEmpty {
            generateRoutine()
        }
    }

    private func generateRoutine() {
        guard !allExercises.isEmpty else { return }
        let split = overrideSplit ?? engine.recommendNextSplit()
        currentSplit = split

        let availableExercises = engine.recommendExercises(
            from: allExercises,
            split: split,
            allowedEquipment: allowedEquipment.isEmpty ? nil : allowedEquipment,
            allowedLevels: experienceLevel.allowedExerciseLevels,
            preferredCategories: fitnessGoal.preferredCategories
        )

        let routine = Array(availableExercises.shuffled().prefix(5))
        currentRoutine = routine
        setsByExercise = Dictionary(
            uniqueKeysWithValues: routine.map { ($0.id, [WorkoutSet(), WorkoutSet(), WorkoutSet()]) }
        )
    }

    private func finishWorkout() {
        let now = Date()
        var completedExercises: [Exercise] = []
        var createdLogs: [ExerciseSetLog] = []

        for exercise in currentRoutine {
            let sets = setsByExercise[exercise.id] ?? []
            let completedSets = sets.filter(\.isCompleted)
            guard !completedSets.isEmpty else { continue }

            completedExercises.append(exercise)
            for set in completedSets {
                let log = ExerciseSetLog(
                    exerciseId: exercise.id,
                    weightLbs: set.weight ?? 0,
                    repsCompleted: set.reps ?? 0,
                    timestamp: now
                )
                createdLogs.append(log)
            }
        }

        guard !completedExercises.isEmpty else {
            showNoCompletedSetsAlert = true
            return
        }

        let session = WorkoutSession(timestamp: now, completedSets: createdLogs)
        for log in createdLogs {
            log.session = session
        }
        modelContext.insert(session)
        do {
            try modelContext.save()
        } catch {
            print("Failed to save workout session: \(error.localizedDescription)")
        }

        engine.logWorkout(completedExercises: completedExercises, timestamp: now)
        showFinishAlert = true
    }
}

// MARK: - Fitbod-Style Inline Row
private struct FitbodExerciseRow: View {
    let exercise: Exercise
    @Binding var sets: [WorkoutSet]
    var onInfoTapped: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Header: Image, Name, and Info Button
            HStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(UIColor.secondarySystemFill))
                    .frame(width: 44, height: 44)
                    .overlay(Image(systemName: "dumbbell.fill").foregroundStyle(.secondary))

                VStack(alignment: .leading) {
                    Text(exercise.name.capitalized)
                        .font(.headline)
                    if let primary = exercise.primaryMuscles.first {
                        Text(primary.capitalized)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()

                Button(action: onInfoTapped) {
                    Image(systemName: "info.circle")
                        .foregroundStyle(Color.accentColor)
                        .font(.title3)
                }
                .buttonStyle(.borderless)
            }
            .padding(.bottom, 12)

            Divider()

            // Set Headers
            HStack {
                Text("SET").frame(width: 40, alignment: .leading)
                Spacer()
                Text("LBS").frame(width: 60, alignment: .center)
                Spacer()
                Text("REPS").frame(width: 60, alignment: .center)
                Spacer()
                Image(systemName: "checkmark").frame(width: 40, alignment: .trailing)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.vertical, 8)

            // Inline Set Logging
            ForEach(Array($sets.enumerated()), id: \.element.id) { index, $set in
                HStack {
                    Text("\(index + 1)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .frame(width: 40, alignment: .leading)
                        .foregroundStyle(set.isCompleted ? .secondary : .primary)

                    Spacer()

                    TextField("-", value: $set.weight, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.center)
                        .frame(width: 60)
                        .padding(.vertical, 6)
                        .background(Color(UIColor.secondarySystemFill))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .disabled(set.isCompleted)

                    Spacer()

                    TextField("-", value: $set.reps, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .frame(width: 60)
                        .padding(.vertical, 6)
                        .background(Color(UIColor.secondarySystemFill))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .disabled(set.isCompleted)

                    Spacer()

                    Button {
                        withAnimation { set.isCompleted.toggle() }
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(set.isCompleted ? .white : .clear)
                            .frame(width: 28, height: 28)
                            .background(set.isCompleted ? Color.green : Color(UIColor.tertiarySystemFill))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.borderless)
                    .frame(width: 40, alignment: .trailing)
                }
                .padding(.vertical, 4)
            }

            // Add Set Button
            Button {
                withAnimation { sets.append(WorkoutSet()) }
            } label: {
                Text("+ Add Set")
                    .font(.footnote)
                    .fontWeight(.medium)
                    .foregroundStyle(Color.accentColor)
                    .padding(.top, 12)
            }
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Rest Timer Overlay
private struct RestTimerOverlay: View {
    let initialSeconds: Int
    var onDismiss: () -> Void

    @State private var endDate: Date

    init(initialSeconds: Int = 90, onDismiss: @escaping () -> Void) {
        self.initialSeconds = max(1, initialSeconds)
        self.onDismiss = onDismiss
        self._endDate = State(initialValue: Date().addingTimeInterval(TimeInterval(max(1, initialSeconds))))
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0)) { context in
            let remaining = max(0, Int(ceil(endDate.timeIntervalSince(context.date))))

            VStack(spacing: 16) {
                Text("Rest")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                Text(timeString(from: remaining))
                    .font(.system(size: 54, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())

                HStack(spacing: 24) {
                    Button {
                        adjustTimer(by: -15)
                    } label: {
                        Image(systemName: "gobackward.15").font(.title2)
                    }

                    Button {
                        NotificationManager.cancelRestTimer()
                        onDismiss()
                    } label: {
                        Text("Skip Rest")
                            .fontWeight(.semibold)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(Color.accentColor.opacity(0.15))
                            .foregroundStyle(Color.accentColor)
                            .clipShape(Capsule())
                    }

                    Button {
                        adjustTimer(by: 15)
                    } label: {
                        Image(systemName: "goforward.15").font(.title2)
                    }
                }
            }
            .padding(32)
            .frame(maxWidth: .infinity)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 10)
            .onChange(of: remaining) { _, newValue in
                if newValue == 0 {
                    NotificationManager.cancelRestTimer()
                    onDismiss()
                }
            }
        }
        .onAppear {
            endDate = Date().addingTimeInterval(TimeInterval(initialSeconds))
            NotificationManager.scheduleRestTimer(seconds: TimeInterval(initialSeconds))
        }
        .onDisappear {
            NotificationManager.cancelRestTimer()
        }
    }

    private func adjustTimer(by deltaSeconds: TimeInterval) {
        let now = Date()
        let currentRemaining = max(0, endDate.timeIntervalSince(now))
        let newRemaining = max(0, currentRemaining + deltaSeconds)
        endDate = now.addingTimeInterval(newRemaining)

        if newRemaining <= 0 {
            NotificationManager.cancelRestTimer()
            onDismiss()
        } else {
            NotificationManager.scheduleRestTimer(seconds: newRemaining)
        }
    }

    private func timeString(from seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Exercise.self, WorkoutSession.self, ExerciseSetLog.self, configurations: config)
    let context = container.mainContext
    context.insert(
        Exercise(
            id: "barbell-bench-press",
            name: "Barbell Bench Press",
            force: .push,
            level: .beginner,
            mechanic: .compound,
            equipment: .barbell,
            primaryMuscles: ["chest"],
            secondaryMuscles: ["triceps", "shoulders"],
            instructions: ["Lie back on a flat bench.", "Lower bar to chest.", "Press up."],
            category: .strength,
            images: []
        )
    )
    context.insert(
        Exercise(
            id: "dumbbell-shoulder-press",
            name: "Dumbbell Shoulder Press",
            force: .push,
            level: .beginner,
            mechanic: .compound,
            equipment: .dumbbell,
            primaryMuscles: ["shoulders"],
            secondaryMuscles: ["triceps"],
            instructions: ["Hold dumbbells at shoulder height.", "Press overhead."],
            category: .strength,
            images: []
        )
    )
    return ActiveWorkoutView()
        .modelContainer(container)
}
