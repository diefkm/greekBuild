//
//  WorkoutGeneratorView.swift
//  greekBuild
//
//  Created by Dief Myoma on 9/10/26.
//

import SwiftUI
import SwiftData
import Observation

struct WorkoutGeneratorView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allExercises: [Exercise]

    @State private var engine: RecommendationEngine = RecommendationEngine()
    @State private var selectedSplitOverride: SplitCategory? = nil
    @State private var showSplitPicker: Bool = false
    @State private var showActiveWorkout: Bool = false

    private var activeSplit: SplitCategory {
        selectedSplitOverride ?? engine.recommendNextSplit()
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                // Hero Graphic
                Image(systemName: "bolt.heart.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.tint)
                    .symbolEffect(.pulse)

                VStack(spacing: 8) {
                    Text("Ready to Train?")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("Based on your recovery, we recommend a **\(activeSplit.displayName)** split today.")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 32)
                }

                Spacer()

                // Action Buttons
                VStack(spacing: 16) {
                    Button {
                        showActiveWorkout = true
                    } label: {
                        Text("Start \(activeSplit.displayName) Workout")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }

                    Button {
                        showSplitPicker = true
                    } label: {
                        Text("Choose Different Split")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(Color.accentColor)
                            .padding()
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
            .navigationTitle("Generator")
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog("Choose Split", isPresented: $showSplitPicker, titleVisibility: .visible) {
                ForEach(SplitCategory.allCases) { split in
                    Button(split.displayName) {
                        selectedSplitOverride = split
                    }
                }
                Button("Use Recommended", role: .destructive) {
                    selectedSplitOverride = nil
                }
                Button("Cancel", role: .cancel) {}
            }
            .fullScreenCover(isPresented: $showActiveWorkout) {
                ActiveWorkoutView(engine: engine, overrideSplit: selectedSplitOverride)
            }
        }
    }
}

#Preview {
    WorkoutGeneratorView()
        .modelContainer(for: [Exercise.self, WorkoutSession.self, ExerciseSetLog.self], inMemory: true)
}
