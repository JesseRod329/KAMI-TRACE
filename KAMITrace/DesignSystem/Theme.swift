import SwiftUI

enum Theme {
    static let accent = Color(red: 0.08, green: 0.82, blue: 0.66)
    static let accentMuted = Color(red: 0.15, green: 0.32, blue: 0.38)
    static let panelBackground = Color.black.opacity(0.34)
    static let panelStroke = Color.white.opacity(0.18)
    static let labelPrimary = Color.white
    static let labelSecondary = Color.white.opacity(0.74)

    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.03, green: 0.05, blue: 0.11),
            Color(red: 0.04, green: 0.12, blue: 0.17),
            Color(red: 0.06, green: 0.07, blue: 0.12)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
