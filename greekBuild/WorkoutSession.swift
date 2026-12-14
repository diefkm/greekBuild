//
//  WorkoutSession.swift
//  greekBuild
//
//  Created by Dief Myoma on 9/4/26.
//

import Foundation
import SwiftData

@Model
final class WorkoutSession {
    @Attribute(.unique) var id: UUID
    var timestamp: Date
    @Relationship(deleteRule: .cascade, inverse: \ExerciseSetLog.session)
    var completedSets: [ExerciseSetLog]

    init(id: UUID = UUID(), timestamp: Date = Date(), completedSets: [ExerciseSetLog] = []) {
        self.id = id
        self.timestamp = timestamp
        self.completedSets = completedSets
    }
}
