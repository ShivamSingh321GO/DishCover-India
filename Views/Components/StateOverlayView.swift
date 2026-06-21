import SwiftUI

struct StateOverlayView: View {
    let stateName: String
    let action: () -> Void

    @State private var animate = false

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.orange.opacity(0.12))

                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.orange.opacity(0.45), lineWidth: 1.4)

                Text(stateName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 6)
            }
            .shadow(color: Color.orange.opacity(0.26), radius: animate ? 10 : 6, x: 0, y: 0)
            .scaleEffect(animate ? 1.02 : 1.0)
            .opacity(animate ? 1.0 : 0.92)
            .animation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true), value: animate)
        }
        .buttonStyle(.plain)
        .onAppear {
            animate = true
        }
    }
}
