//
//  TrainingProfileView.swift
//  greekBuild
//
//  Created by Dief Myoma on 9/7/26.
//

import Foundation
import SwiftUI

struct TrainingProfileView: View {
    var showsDoneButton: Bool = false

    @AppStorage("fitnessGoal") private var goalRaw: String = FitnessGoal.improveFitness.rawValue
    @AppStorage("workoutsPerWeek") private var workoutsPerWeek: Int = 3
    @AppStorage("sessionDurationMinutes") private var sessionDuration: Int = 45
    @AppStorage("experienceLevel") private var experienceRaw: String = ExperienceLevel.beginner.rawValue
    @Environment(\.dismiss) private var dismiss

    private var selectedGoal: Binding<FitnessGoal> {
        Binding(
            get: { FitnessGoal(rawValue: goalRaw) ?? .improveFitness },
            set: { goalRaw = $0.rawValue }
        )
    }

    private var selectedExperience: Binding<ExperienceLevel> {
        Binding(
            get: { ExperienceLevel(rawValue: experienceRaw) ?? .beginner },
            set: { experienceRaw = $0.rawValue }
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Goal") {
                    Picker("Goal", selection: selectedGoal) {
                        ForEach(FitnessGoal.allCases) { goal in
                            Text(goal.rawValue).tag(goal)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }

                Section("Experience") {
                    Picker("Experience", selection: selectedExperience) {
                        ForEach(ExperienceLevel.allCases) { level in
                            Text(level.rawValue).tag(level)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Schedule") {
                    Stepper("Workouts per week: \(workoutsPerWeek)", value: $workoutsPerWeek, in: 1...7)
                    Stepper("Session length: \(sessionDuration) min", value: $sessionDuration, in: 15...120, step: 5)
                }

                Section("Preferences") {
                    NavigationLink("Training Format") {
                        TrainingFormatView()
                    }
                }
            }
            .navigationTitle("Training Profile")
            .toolbar {
                if showsDoneButton {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
            }
        }
    }
}

#Preview {
    TrainingProfileView()
}
