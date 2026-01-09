import SwiftUI

extension Color {
    static let lfBackground = Color(hex: "#4A6FA5")   // Azul grisáceo
    static let lfPrimary = Color(hex: "#3A5BA0")      // Azul profundo
    static let lfAccent = Color(hex: "#E8E8E3")       // Gris muy claro
    static let lfText = Color.white

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r, g, b: UInt64
        switch hex.count {
        case 6:
            r = (int >> 16) & 0xFF
            g = (int >> 8) & 0xFF
            b = int & 0xFF
        default:
            r = 0; g = 0; b = 0
        }

        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: 1)
    }
}
