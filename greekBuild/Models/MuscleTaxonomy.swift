//
//  MuscleTaxonomy.swift
//  greekBuild
//
//  Created by Dief Myoma on 9/7/26.
//

import Foundation

enum SplitCategory: String, CaseIterable {
    case push, pull, legs, core, other
}

enum BodyRegion: String, CaseIterable {
    case upper, lower, core, other
}

enum WorkoutFocus: String, CaseIterable, Identifiable {
    case push = "Push"
    case pull = "Pull"
    case legs = "Legs"
    case upperBody = "Upper Body"
    case lowerBody = "Lower Body"
    case fullBody = "Full Body"

    var id: String { rawValue }
}

enum MuscleTaxonomy {
    // Maps free-exercise-db's primaryMuscle strings into a push/pull/legs split
    static func splitCategory(for muscle: String) -> SplitCategory {
        switch muscle.lowercased() {
        case "chest", "shoulders", "triceps":
            return .push
        case "lats", "middle back", "lower back", "traps", "biceps", "forearms":
            return .pull
        case "quadriceps", "hamstrings", "glutes", "calves", "abductors", "adductors":
            return .legs
        case "abdominals", "neck":
            return .core
        default:
            return .other
        }
    }

    static func bodyRegion(for muscle: String) -> BodyRegion {
        switch muscle.lowercased() {
        case "chest", "shoulders", "triceps", "lats", "middle back", "lower back",
             "traps", "biceps", "forearms", "neck":
            return .upper
        case "quadriceps", "hamstrings", "glutes", "calves", "abductors", "adductors":
            return .lower
        case "abdominals":
            return .core
        default:
            return .other
        }
    }

    static func matches(_ muscle: String, focus: WorkoutFocus) -> Bool {
        switch focus {
        case .push: return splitCategory(for: muscle) == .push
        case .pull: return splitCategory(for: muscle) == .pull
        case .legs: return splitCategory(for: muscle) == .legs
        case .upperBody: return bodyRegion(for: muscle) == .upper
        case .lowerBody: return bodyRegion(for: muscle) == .lower
        case .fullBody: return true
        }
    }
}

extension Exercise {
    var splitCategory: SplitCategory { MuscleTaxonomy.splitCategory(for: primaryMuscle) }
    var bodyRegion: BodyRegion { MuscleTaxonomy.bodyRegion(for: primaryMuscle) }
}
