import SwiftUI

extension Animation {
    static let notchSpring = Animation.spring(response: 0.5, dampingFraction: 0.7, blendDuration: 0)
    static let notchEaseInOut = Animation.easeInOut(duration: 0.3)
    static let notchQuick = Animation.easeInOut(duration: 0.2)
}

struct NotchColors {
    static func background(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Color.black.opacity(0.8) : Color.white.opacity(0.9)
    }

    static func foreground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Color.white : Color.black
    }

    static func secondaryForeground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Color.white.opacity(0.7) : Color.black.opacity(0.6)
    }
}

struct NotchDimensions {
    static let idleWidth: CGFloat = 160
    static let idleHeight: CGFloat = 37
    static let expandedWidth: CGFloat = 400
    static let musicHeight: CGFloat = 120
    static let calendarHeight: CGFloat = 200
    static let notificationHeight: CGFloat = 80
    static let cornerRadius: CGFloat = 18
}
