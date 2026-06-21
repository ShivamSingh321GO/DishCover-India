import SwiftUI

struct StateTapIndicator: View {
    let color: Color
    let size: CGFloat
    let isActive: Bool
    var action: (() -> Void)?
    
    @State private var isPulsing = false
    
    var body: some View {
        Button(action: { action?() }) {
            ZStack {
                // Dark background underlay for contrast
                Circle()
                    .fill(Color.black.opacity(0.3))
                    .frame(width: size * 1.8, height: size * 1.8)
                    .blur(radius: 2)

                // Outer pulsing glow
                Circle()
                    .fill(color.opacity(0.6))
                    .frame(width: size * 1.6, height: size * 1.6)
                    .scaleEffect(isPulsing ? 1.3 : 1.0)
                    .opacity(isPulsing ? 0.3 : 0.7) // Adjusted range
                    .animation(
                        isActive ? .easeInOut(duration: 1.2).repeatForever(autoreverses: true) : .default,
                        value: isPulsing
                    )
                
                // Inner filled circle
                Circle()
                    .fill(color)
                    .frame(width: size, height: size)
                    .shadow(color: .black.opacity(0.4), radius: 2, x: 0, y: 1)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            }
        }
        .buttonStyle(.plain)
        .onAppear {
            if isActive {
                isPulsing = true
            }
        }
        .onChange(of: isActive) { _, newValue in
            isPulsing = newValue
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        StateTapIndicator(
            color: Color(hex: "E9C46A") ?? .orange,
            size: 30,
            isActive: true,
            action: { print("Tapped") }
        )
    }
}

// Helper for Hex Color if not already available, otherwise I'll use standard Color init or just .orange in preview
extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0

        var r: CGFloat = 0.0
        var g: CGFloat = 0.0
        var b: CGFloat = 0.0
        var a: CGFloat = 1.0

        let length = hexSanitized.count

        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }

        if length == 6 {
            r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
            g = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
            b = CGFloat(rgb & 0x0000FF) / 255.0

        } else if length == 8 {
            r = CGFloat((rgb & 0xFF000000) >> 24) / 255.0
            g = CGFloat((rgb & 0x00FF0000) >> 16) / 255.0
            b = CGFloat((rgb & 0x0000FF00) >> 8) / 255.0
            a = CGFloat(rgb & 0x000000FF) / 255.0

        } else {
            return nil
        }

        self.init(red: r, green: g, blue: b, opacity: a)
    }
}
