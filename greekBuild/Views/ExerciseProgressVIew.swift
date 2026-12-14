//
//  ExerciseProgressVIew.swift
//  greekBuild
//
//  Created by Dief Myoma on 9/7/26.
//

import Foundation
import SwiftUI
import Charts
import SwiftData

struct ExerciseProgressView: View {
    @Query(sort: \Exercise.name) private var exercises: [Exercise]
    @Query(sort: \ExerciseSetLog.timestamp) private var allLogs: [ExerciseSetLog]

    @State private var selectedExercise: Exercise?

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Exercise", selection: $selectedExercise) {
                    Text("Select an exercise").tag(Exercise?.none)
                    ForEach(exercises) { exercise in
                        Text(exercise.name).tag(Exercise?.some(exercise))
                    }
                }
                .pickerStyle(.menu)
                .padding()

                if let selected = selectedExercise {
                    let points = dataPoints(for: selected)

                    if points.isEmpty {
                        ContentUnavailableView(
                            "No Data Yet",
                            systemImage: "chart.line.uptrend.xyaxis",
                            description: Text("Log a few sets of \(selected.name) to see progress.")
                        )
                    } else {
                        Chart(points) { point in
                            LineMark(
                                x: .value("Date", point.date),
                                y: .value("Est. 1RM", point.oneRepMax)
                            )
                            .symbol(.circle)
                            .interpolationMethod(.catmullRom)
                        }
                        .frame(height: 250)
                        .padding()

                        Text("Latest: \(Int(points.last?.oneRepMax ?? 0)) lbs")
                            .font(.headline)
                    }
                } else {
                    ContentUnavailableView(
                        "Pick an Exercise",
                        systemImage: "hand.tap",
                        description: Text("Choose one above to see its progress over time.")
                    )
                }

                Spacer()
            }
            .navigationTitle("Progress")
        }
    }

    private struct DataPoint: Identifiable {
        let id = UUID()
        let date: Date
        let oneRepMax: Double
    }

    private func dataPoints(for exercise: Exercise) -> [DataPoint] {
        allLogs
            .filter { $0.exerciseId == exercise.id }
            .map { log in
                DataPoint(
                    date: log.timestamp,
                    oneRepMax: RecommendationEngine.calculateOneRepMax(weight: log.weightLbs, reps: log.repsCompleted)
                )
            }
    }
}

#Preview {
    ExerciseProgressView()
        .modelContainer(for: [Exercise.self, WorkoutSession.self, ExerciseSetLog.self], inMemory: true)
}
