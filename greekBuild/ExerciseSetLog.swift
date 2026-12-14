//
//  ExerciseSetLog.swift
//  greekBuild
//
//  Created by Dief Myoma on 9/4/26.
//

import Foundation
import SwiftData

@Model
final class ExerciseSetLog {
    @Attribute(.unique) var id: UUID
    var exerciseId: String
    var weightLbs: Double
    var repsCompleted: Int
    var timestamp: Date
    @Relationship var session: WorkoutSession?

    init(
        id: UUID = UUID(),
        exerciseId: String,
        weightLbs: Double,
        repsCompleted: Int,
        timestamp: Date = Date(),
        session: WorkoutSession? = nil
    ) {
        self.id = id
        self.exerciseId = exerciseId
        self.weightLbs = weightLbs
        self.repsCompleted = repsCompleted
        self.timestamp = timestamp
        self.session = session
    }
}
