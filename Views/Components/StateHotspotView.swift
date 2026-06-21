import SwiftUI

struct StateHotspotView: View {
    let label: String
    let onTap: () -> Void

    @State private var pulse = false

    var body: some View {
        Button(action: onTap) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.primary)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.thinMaterial, in: Capsule())
                .overlay {
                    Circle()
                        .stroke(Color.orange.opacity(0.45), lineWidth: 8)
                        .scaleEffect(pulse ? 1.6 : 1.05)
                        .opacity(pulse ? 0 : 1)
                        .animation(
                            .easeOut(duration: 1.4)
                            .repeatForever(autoreverses: false),
                            value: pulse
                        )
                }
        }
        .buttonStyle(.plain)
        .onAppear {
            pulse = true
        }
    }
}
