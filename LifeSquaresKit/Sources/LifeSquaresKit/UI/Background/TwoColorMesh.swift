public import SwiftUI
public import TimeCore

public struct TwoColorMesh: View {
    public let color: GoalColor

    public init(color: GoalColor) {
        self.color = color
    }

    public var body: some View {
        let main = color.color
        let second = color.companion.color

        ZStack {
            Color(.systemBackground)
            MeshGradient(
                width: 5, height: 4,
                points: [
                    [0, 0],    [0.34, 0],    [0.68, 0],    [0.92, 0],    [1, 0],
                    [0, 0.33], [0.22, 0.33], [0.52, 0.33], [0.82, 0.33], [1, 0.33],
                    [0, 0.67], [0.10, 0.67], [0.32, 0.67], [0.66, 0.67], [1, 0.67],
                    [0, 1],    [0.08, 1],    [0.28, 1],    [0.62, 1],    [1, 1]
                ],
                colors: [
                    main.opacity(0.36), main.opacity(0.36), main.opacity(0.08),   second.opacity(0.28), second.opacity(0.46),
                    main.opacity(0.32), main.opacity(0.26), main.opacity(0.04),   second.opacity(0.20), second.opacity(0.36),
                    main.opacity(0.34), main.opacity(0.30), second.opacity(0.04), second.opacity(0.20), second.opacity(0.34),
                    main.opacity(0.40), main.opacity(0.38), second.opacity(0.06), second.opacity(0.28), second.opacity(0.46)
                ]
            )
        }
    }
}

#Preview {
    TwoColorMesh(color: .green)
        .colorScheme(.dark)
}
