import SwiftUI

struct ExerciseModal: View {
    let exercise: Exercise
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // MARK: - Header Meta Data
                    FlowLayout(spacing: 8) {
                        TagView(text: exercise.category.rawValue.capitalized, icon: "figure.run")
                        TagView(text: exercise.level.rawValue.capitalized, icon: "chart.bar.fill")
                        if let equip = exercise.equipment {
                            TagView(text: equip.rawValue.capitalized, icon: "dumbbell.fill")
                        }
                    }
                    .padding(.horizontal)

                    // MARK: - Muscles Targeted
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Target Muscles")
                            .font(.headline)
                            .fontWeight(.semibold)

                        FlowLayout(spacing: 8) {
                            ForEach(exercise.primaryMuscles, id: \.self) { muscle in
                                MusclePill(muscle: muscle, isPrimary: true)
                            }
                            ForEach(exercise.secondaryMuscles, id: \.self) { muscle in
                                MusclePill(muscle: muscle, isPrimary: false)
                            }
                        }
                    }
                    .padding(.horizontal)

                    Divider()
                        .padding(.horizontal)

                    // MARK: - Instructions
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Instructions")
                            .font(.title2)
                            .fontWeight(.bold)

                        if exercise.instructions.isEmpty {
                            Text("No instructions available for this exercise.")
                                .font(.body)
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { index, step in
                                HStack(alignment: .top, spacing: 16) {
                                    Circle()
                                        .fill(Color.accentColor.opacity(0.2))
                                        .frame(width: 28, height: 28)
                                        .overlay(
                                            Text("\(index + 1)")
                                                .font(.caption)
                                                .fontWeight(.bold)
                                                .foregroundStyle(Color.accentColor)
                                        )

                                    Text(step)
                                        .font(.body)
                                        .foregroundStyle(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle(exercise.name.capitalized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.secondary)
                            .font(.title2)
                    }
                }
            }
        }
    }
}

// MARK: - Subcomponents

private struct TagView: View {
    let text: String
    let icon: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
            Text(text)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color(UIColor.secondarySystemBackground))
        .clipShape(Capsule())
    }
}

private struct MusclePill: View {
    let muscle: String
    let isPrimary: Bool

    var body: some View {
        Text(muscle.capitalized)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isPrimary ? Color.accentColor : Color(UIColor.tertiarySystemFill))
            .foregroundStyle(isPrimary ? .white : .primary)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

/// Simple wrapping layout for tag and muscle pills so they never clip off-screen.
private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0
        var totalWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth, currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            totalWidth = max(totalWidth, currentX + size.width)
            currentX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }

        return CGSize(width: totalWidth, height: currentY + lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > bounds.maxX, currentX > bounds.minX {
                currentX = bounds.minX
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            subview.place(at: CGPoint(x: currentX, y: currentY), proposal: ProposedViewSize(size))
            currentX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}

#Preview {
    ExerciseModal(
        exercise: Exercise(
            id: "barbell-bench-press",
            name: "Barbell Bench Press",
            force: .push,
            level: .intermediate,
            mechanic: .compound,
            equipment: .barbell,
            primaryMuscles: ["chest"],
            secondaryMuscles: ["shoulders", "triceps", "forearms"],
            instructions: [
                "Lie back on a flat bench with your feet firmly planted.",
                "Grip the barbell slightly wider than shoulder-width and lower it to your mid-chest.",
                "Press the bar back up to the starting position."
            ],
            category: .strength,
            images: []
        )
    )
}
