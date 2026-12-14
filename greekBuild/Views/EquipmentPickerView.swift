import SwiftUI

struct EquipmentPickerView: View {
    // Saves selected equipment to UserDefaults as a comma-separated string.
    // Default applies only until the user customizes their selection.
    @AppStorage("savedEquipmentList") private var savedEquipmentList: String = "body only,dumbbell,barbell"

    @State private var selectedEquipment: Set<Exercise.Equipment> = []

    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("Available at your gym")) {
                    ForEach(Exercise.Equipment.allCases, id: \.self) { equipment in
                        Button {
                            toggle(equipment)
                        } label: {
                            HStack {
                                Text(equipment.rawValue.capitalized)
                                    .foregroundStyle(.primary)

                                Spacer()

                                if selectedEquipment.contains(equipment) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(Color.accentColor)
                                        .font(.title3)
                                } else {
                                    Image(systemName: "circle")
                                        .foregroundStyle(.tertiary)
                                        .font(.title3)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Equipment")
            .onAppear(perform: loadSavedEquipment)
            .onChange(of: selectedEquipment) { _, _ in
                saveEquipment()
            }
        }
    }

    // MARK: - Logic

    private func toggle(_ equipment: Exercise.Equipment) {
        if selectedEquipment.contains(equipment) {
            selectedEquipment.remove(equipment)
        } else {
            selectedEquipment.insert(equipment)
        }
    }

    private func loadSavedEquipment() {
        let rawValues = savedEquipmentList.split(separator: ",").map(String.init)
        selectedEquipment = Set(rawValues.compactMap { Exercise.Equipment(rawValue: $0) })
    }

    private func saveEquipment() {
        savedEquipmentList = selectedEquipment
            .map(\.rawValue)
            .sorted()
            .joined(separator: ",")
    }
}

#Preview {
    EquipmentPickerView()
}
