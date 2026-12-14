import Foundation

/// Defines the muscle groups mapped exactly to free-exercise-db strings
/// and assigns them to standard workout splits.
public enum Muscle: String, CaseIterable, Codable, Hashable {
    case abdominals = "abdominals"
    case abductors = "abductors"
    case adductors = "adductors"
    case biceps = "biceps"
    case calves = "calves"
    case chest = "chest"
    case forearms = "forearms"
    case glutes = "glutes"
    case hamstrings = "hamstrings"
    case lats = "lats"
    case lowerBack = "lower back"
    case middleBack = "middle back"
    case neck = "neck"
    case quadriceps = "quadriceps"
    case shoulders = "shoulders"
    case traps = "traps"
    case triceps = "triceps"

    /// Standardized Split Mapping (Push / Pull / Legs)
    public var splitCategory: SplitCategory {
        switch self {
        case .chest, .shoulders, .triceps:
            return .push
        case .lats, .middleBack, .lowerBack, .biceps, .forearms, .traps, .neck:
            return .pull
        case .quadriceps, .hamstrings, .calves, .glutes, .abductors, .adductors:
            return .legs
        case .abdominals:
            return .core
        }
    }

    /// Estimated recovery time in hours.
    /// Used as the base metric for the Recommendation Engine.
    public var baseRecoveryTimeHours: Double {
        switch self {
        case .quadriceps, .hamstrings, .lats, .chest, .middleBack, .lowerBack, .glutes:
            return 48.0 // Large muscle groups require more recovery
        case .shoulders, .triceps, .biceps, .calves, .traps:
            return 36.0 // Medium muscle groups
        case .abdominals, .forearms, .neck, .abductors, .adductors:
            return 24.0 // Smaller/endurance muscle groups recover faster
        }
    }
}

public enum SplitCategory: String, Codable, Hashable, CaseIterable, Identifiable {
    case push, pull, legs, core, fullBody, upperBody, lowerBody

    public var id: String { rawValue }

    /// Human-readable display label (handles multi-word cases like "Full Body").
    public var displayName: String {
        switch self {
        case .push: return "Push"
        case .pull: return "Pull"
        case .legs: return "Legs"
        case .core: return "Core"
        case .fullBody: return "Full Body"
        case .upperBody: return "Upper Body"
        case .lowerBody: return "Lower Body"
        }
    }

    /// Returns whether the given muscle belongs to this split category.
    public func includes(_ muscle: Muscle) -> Bool {
        switch self {
        case .push:
            return muscle.splitCategory == .push
        case .pull:
            return muscle.splitCategory == .pull
        case .legs, .lowerBody:
            return muscle.splitCategory == .legs
        case .core:
            return muscle.splitCategory == .core
        case .upperBody:
            return muscle.splitCategory == .push || muscle.splitCategory == .pull
        case .fullBody:
            return true
        }
    }
}
