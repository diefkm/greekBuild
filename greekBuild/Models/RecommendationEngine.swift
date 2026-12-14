import Foundation
import Observation

/// Tracks muscle fatigue and recommends exercises based on recovery.
/// Uses the iOS 17 @Observable macro so SwiftUI views react instantly to changes.
@Observable
public class RecommendationEngine {

    /// Tracks the effective Date a muscle was last worked.
    public var muscleLastWorked: [Muscle: Date] = [:]

    public init() {}

    /// Reconstructs muscle fatigue state from persisted set logs.
    internal func hydrateRecovery(from logs: [ExerciseSetLog], exercises: [Exercise]) {
        guard !logs.isEmpty, !exercises.isEmpty else { return }
        let exercisesById = Dictionary(uniqueKeysWithValues: exercises.map { ($0.id, $0) })

        for log in logs {
            guard let exercise = exercisesById[log.exerciseId] else { continue }
            recordFatigue(for: exercise, at: log.timestamp)
        }
    }

    /// Calculates the recovery percentage (0.0 to 1.0) for a specific muscle.
    public func recoveryPercentage(for muscle: Muscle, currentTime: Date = Date()) -> Double {
        guard let lastWorked = muscleLastWorked[muscle] else {
            return 1.0 // 100% recovered if never worked
        }

        let hoursSinceWorked = currentTime.timeIntervalSince(lastWorked) / 3600.0
        let recoveryRatio = hoursSinceWorked / muscle.baseRecoveryTimeHours

        return min(max(recoveryRatio, 0.0), 1.0)
    }

    /// Analyzes overall fatigue and recommends the most recovered split using average recovery.
    public func recommendNextSplit(currentTime: Date = Date()) -> SplitCategory {
        let candidateSplits: [SplitCategory] = [.push, .pull, .legs]
        var bestSplit: SplitCategory = .push
        var bestAverage = -1.0

        for split in candidateSplits {
            let muscles = Muscle.allCases.filter { split.includes($0) }
            guard !muscles.isEmpty else { continue }
            let average = muscles
                .map { recoveryPercentage(for: $0, currentTime: currentTime) }
                .reduce(0.0, +) / Double(muscles.count)

            if average > bestAverage {
                bestAverage = average
                bestSplit = split
            }
        }

        return bestSplit
    }

    /// Filters a list of exercises to those matching the split, user profile, equipment, and recovery.
    public func recommendExercises(
        from database: [Exercise],
        split: SplitCategory? = nil,
        allowedEquipment: Set<Exercise.Equipment>? = nil,
        allowedLevels: Set<String>? = nil,
        preferredCategories: [String]? = nil,
        minimumRecoveryThreshold: Double = 0.8,
        currentTime: Date = Date()
    ) -> [Exercise] {
        func matchesBaseCriteria(_ exercise: Exercise, enforceRecovery: Bool, enforceCategory: Bool) -> Bool {
            if let split {
                let primaryMuscles = exercise.primaryMuscles.compactMap(Muscle.init(rawValue:))
                guard !primaryMuscles.isEmpty, primaryMuscles.contains(where: { split.includes($0) }) else {
                    return false
                }
            }

            if let allowedEquipment, !allowedEquipment.isEmpty {
                let effectiveEquipment = exercise.equipment ?? .bodyOnly
                guard allowedEquipment.contains(effectiveEquipment) else {
                    return false
                }
            }

            if let allowedLevels, !allowedLevels.isEmpty {
                guard allowedLevels.contains(exercise.level.rawValue) else {
                    return false
                }
            }

            if enforceCategory, let preferredCategories, !preferredCategories.isEmpty {
                guard preferredCategories.contains(exercise.category.rawValue) else {
                    return false
                }
            }

            if enforceRecovery {
                let primaryReady = exercise.primaryMuscles.allSatisfy { muscleName in
                    guard let muscle = Muscle(rawValue: muscleName) else { return true }
                    return recoveryPercentage(for: muscle, currentTime: currentTime) >= minimumRecoveryThreshold
                }
                guard primaryReady else { return false }
            }

            return true
        }

        // Strict pass: split + equipment + level + preferred category + recovery threshold
        let strict = database.filter { matchesBaseCriteria($0, enforceRecovery: true, enforceCategory: true) }
        if !strict.isEmpty { return strict }

        // Fallback 1: relax preferred category
        let relaxedCategory = database.filter { matchesBaseCriteria($0, enforceRecovery: true, enforceCategory: false) }
        if !relaxedCategory.isEmpty { return relaxedCategory }

        // Fallback 2: relax recovery threshold (e.g. if user trains consecutively)
        let relaxedRecovery = database.filter { matchesBaseCriteria($0, enforceRecovery: false, enforceCategory: true) }
        if !relaxedRecovery.isEmpty { return relaxedRecovery }

        return database.filter { matchesBaseCriteria($0, enforceRecovery: false, enforceCategory: false) }
    }

    /// Logs a completed workout, updating the fatigue state for targeted muscles.
    public func logWorkout(completedExercises: [Exercise], timestamp: Date = Date()) {
        for exercise in completedExercises {
            recordFatigue(for: exercise, at: timestamp)
        }
    }

    private func recordFatigue(for exercise: Exercise, at timestamp: Date) {
        // Primary muscles take full fatigue (0% recovered immediately after)
        for muscleName in exercise.primaryMuscles {
            guard let muscle = Muscle(rawValue: muscleName) else { continue }
            updateLastWorked(muscle: muscle, effectiveTimestamp: timestamp)
        }

        // Secondary muscles take partial fatigue (50% recovered immediately after)
        for muscleName in exercise.secondaryMuscles {
            guard let muscle = Muscle(rawValue: muscleName) else { continue }
            let halfRecoverySeconds = muscle.baseRecoveryTimeHours * 3600.0 * 0.5
            let secondaryTimestamp = timestamp.addingTimeInterval(-halfRecoverySeconds)
            updateLastWorked(muscle: muscle, effectiveTimestamp: secondaryTimestamp)
        }
    }

    private func updateLastWorked(muscle: Muscle, effectiveTimestamp: Date) {
        if let existing = muscleLastWorked[muscle], existing >= effectiveTimestamp {
            return
        }
        muscleLastWorked[muscle] = effectiveTimestamp
    }

    /// Estimates 1-rep max using the Epley formula.
    public static func calculateOneRepMax(weight: Double, reps: Int) -> Double {
        guard weight > 0, reps > 0 else { return 0 }
        guard reps > 1 else { return weight }
        return weight * (1.0 + (Double(reps) / 30.0))
    }
}
