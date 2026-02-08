import SwiftUI

// MARK: - Color Extensions
extension Color {
    // Primary gradient colors
    static let accentGradientStart = Color(red: 0.58, green: 0.29, blue: 0.98) // Purple
    static let accentGradientMid = Color(red: 0.93, green: 0.35, blue: 0.58)   // Pink
    static let accentGradientEnd = Color(red: 1.0, green: 0.55, blue: 0.35)    // Orange
    
    // Background colors
    static let cardBackground = Color(white: 0.12)
    static let surfaceBackground = Color(white: 0.08)
    
    // Text colors
    static let textPrimary = Color.white
    static let textSecondary = Color(white: 0.65)
    static let textTertiary = Color(white: 0.45)
}

// MARK: - ShapeStyle Extensions
extension ShapeStyle where Self == Color {
    static var accentGradientStart: Color { .accentGradientStart }
    static var accentGradientMid: Color { .accentGradientMid }
    static var accentGradientEnd: Color { .accentGradientEnd }
    static var cardBackground: Color { .cardBackground }
    static var surfaceBackground: Color { .surfaceBackground }
    static var textPrimary: Color { .textPrimary }
    static var textSecondary: Color { .textSecondary }
    static var textTertiary: Color { .textTertiary }
}

// MARK: - Gradient Extensions
extension LinearGradient {
    static let accent = LinearGradient(
        colors: [.accentGradientStart, .accentGradientMid, .accentGradientEnd],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let cardGlow = LinearGradient(
        colors: [.accentGradientStart.opacity(0.3), .clear],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - View Modifiers
struct GlassmorphicCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.2), .white.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
    }
}

struct ShimmerEffect: ViewModifier {
    @State private var phase: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    LinearGradient(
                        colors: [
                            .clear,
                            .white.opacity(0.2),
                            .clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 0.6)
                    .offset(x: phase * geometry.size.width * 1.6 - geometry.size.width * 0.3)
                }
            )
            .mask(content)
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

extension View {
    func glassmorphic() -> some View {
        modifier(GlassmorphicCard())
    }
    
    func shimmer() -> some View {
        modifier(ShimmerEffect())
    }
}

// MARK: - Date Extensions
extension Date {
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }
    
    var isTomorrow: Bool {
        Calendar.current.isDateInTomorrow(self)
    }
    
    var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
    
    var shortDateString: String {
        if isToday {
            return "Today"
        } else if isTomorrow {
            return "Tomorrow"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEE, MMM d"
            return formatter.string(from: self)
        }
    }
}

// MARK: - Double Extensions
extension Double {
    var distanceString: String {
        if self < 0.1 {
            return "Nearby"
        } else if self < 1 {
            return String(format: "%.0f ft", self * 5280)
        } else {
            return String(format: "%.1f mi", self)
        }
    }
}
