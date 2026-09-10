//
//  EquipmentPickerView.swift
//  greekBuild
//
//  Created by Dief Myoma on 9/7/26.
//

import Foundation
import SwiftUI
import SwiftData

enum EquipmentPreset: String, CaseIterable, Identifiable {
    case home = "Home"
    case commercialGym = "Commercial Gym"
    case bodyweightOnly = "Bodyweight Only"

    var id: String { rawValue }

    var equipmentSet: Set<String> {
        switch self {
        case .home:
            return ["dumbbell", "barbell", "bodyweight", "bands", "kettlebells"]
        case .commercialGym:
            return ["dumbbell", "barbell", "bodyweight", "cable", "machine", "kettlebells", "e-z curl bar", "exercise ball", "medicine ball"]
        case .bodyweightOnly:
            return ["bodyweight"]
        }
    }
}

struct EquipmentPickerView: View {
    @Query private var exercises: [Exercise]
    @AppStorage("selectedEquipment") private var selectedEquipmentRaw: String = "dumbbell,barbell,bodyweight"
    @Environment(\.dismiss) private var dismiss

    private let commonEquipment = ["dumbbell", "barbell", "bodyweight", "cable", "machine", "kettlebells"]

    private var allEquipmentTypes: [String] {
        Set(exercises.map { $0.equipmentRequired }).sorted()
    }

    private var otherEquipment: [String] {
        allEquipmentTypes.filter { !commonEquipment.contains($0) }
    }

    private var selectedSet: Set<String> {
        Set(selectedEquipmentRaw.split(separator: ",").map(String.init))
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Quick Presets") {
                    ForEach(EquipmentPreset.allCases) { preset in
                        Button(preset.rawValue) {
                            selectedEquipmentRaw = preset.equipmentSet
                                .intersection(Set(allEquipmentTypes))
                                .sorted()
                                .joined(separator: ",")
                        }
                    }
                }

                Section("Equipment") {
                    ForEach(commonEquipment.filter { allEquipmentTypes.contains($0) }, id: \.self) { equipment in
                        equipmentRow(equipment)
                    }
                }

                if !otherEquipment.isEmpty {
                    DisclosureGroup("Other") {
                        ForEach(otherEquipment, id: \.self) { equipment in
                            equipmentRow(equipment)
                        }
                    }
                }
            }
            .navigationTitle("Available Equipment")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func equipmentRow(_ equipment: String) -> some View {
        Button {
            toggle(equipment)
        } label: {
            HStack {
                Text(equipment.capitalized)
                Spacer()
                Text("\(exerciseCount(for: equipment))")
                    .font(.caption)
                    .foregroundColor(.secondary)
                if selectedSet.contains(equipment) {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                }
            }
        }
        .foregroundColor(.primary)
    }

    private func exerciseCount(for equipment: String) -> Int {
        exercises.filter { $0.equipmentRequired == equipment }.count
    }

    private func toggle(_ equipment: String) {
        var current = selectedSet
        if current.contains(equipment) {
            current.remove(equipment)
        } else {
            current.insert(equipment)
        }
        selectedEquipmentRaw = current.sorted().joined(separator: ",")
    }
}
