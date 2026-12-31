import SwiftUI
import WidgetKit

struct WidgetGlassChip: ViewModifier {
    @Environment(\.widgetRenderingMode) var mode
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                .primary.opacity(mode == .fullColor ? 0.08 : 0.15),
                in: .rect(cornerRadius: 10, style: .continuous)
            )
    }
}

extension View {
    func widgetGlassChip() -> some View { modifier(WidgetGlassChip()) }
}
