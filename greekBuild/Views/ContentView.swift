import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ActiveWorkoutView()
                .tabItem { Label("Workout", systemImage: "figure.run.circle.fill") }
                .tag(0)

            ExerciseProgressView()
                .tabItem { Label("Progress", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(1)

            EquipmentPickerView()
                .tabItem { Label("Equipment", systemImage: "dumbbell.fill") }
                .tag(2)

            TrainingProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }
                .tag(3)
        }
        .tint(.accentColor)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Exercise.self, WorkoutSession.self, ExerciseSetLog.self], inMemory: true)
}
