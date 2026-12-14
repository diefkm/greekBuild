import SwiftUI

struct TrainingFormatView: View {
    var showsDoneButton: Bool = false

    @AppStorage("exerciseVariabilityEnabled") private var variabilityEnabled: Bool = true
    @AppStorage("focusExercisesEnabled") private var focusExercisesEnabled: Bool = false
    @AppStorage("warmupSetsEnabled") private var warmupSetsEnabled: Bool = true
    @AppStorage("circuitsEnabled") private var circuitsEnabled: Bool = false
    @AppStorage("circuitRestSeconds") private var circuitRestSeconds: Int = 20
    @AppStorage("timedIntervalsEnabled") private var timedIntervalsEnabled: Bool = false
    @AppStorage("intervalWorkSeconds") private var intervalWorkSeconds: Int = 40
    @AppStorage("intervalRestSeconds") private var intervalRestSeconds: Int = 20
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section("Routine Behavior") {
                Toggle("Exercise Variability", isOn: $variabilityEnabled)
                Toggle("Prioritize Favorite Exercises", isOn: $focusExercisesEnabled)
            }

            Section("Session Structure") {
                Toggle("Warm-up Sets", isOn: $warmupSetsEnabled)

                Toggle("Circuits & Supersets", isOn: $circuitsEnabled)
                if circuitsEnabled {
                    Stepper("Rest between exercises: \(circuitRestSeconds)s", value: $circuitRestSeconds, in: 10...60, step: 5)
                }

                Toggle("Timed Intervals", isOn: $timedIntervalsEnabled)
                if timedIntervalsEnabled {
                    Stepper("Work interval: \(intervalWorkSeconds)s", value: $intervalWorkSeconds, in: 10...120, step: 5)
                    Stepper("Rest interval: \(intervalRestSeconds)s", value: $intervalRestSeconds, in: 5...60, step: 5)
                }
            }
        }
        .navigationTitle("Training Format")
        .toolbar {
            if showsDoneButton {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        TrainingFormatView(showsDoneButton: true)
    }
}
