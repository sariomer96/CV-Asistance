import SwiftUI

// MARK: - CV Analysis App Color Palette
extension Color {
    
    // MARK: - Primary Colors (Professional Blues)
    static let primaryBlue = Color(hex: "2563EB")      // Main brand color
    static let primaryBlueLight = Color(hex: "3B82F6") // Lighter variant
    static let primaryBlueDark = Color(hex: "1D4ED8")  // Darker variant
    
    // MARK: - Secondary Colors (Accent)
    static let secondaryTeal = Color(hex: "0D9488")    // Professional teal
    static let secondaryTealLight = Color(hex: "14B8A6") // Light teal
    
    // MARK: - Success Colors (Green)
    static let successGreen = Color(hex: "059669")     // Success green
    static let successGreenLight = Color(hex: "10B981") // Light success
    
    // MARK: - Warning Colors (Orange)
    static let warningOrange = Color(hex: "D97706")    // Warning orange
    static let warningOrangeLight = Color(hex: "F59E0B") // Light warning
    
    // MARK: - Error Colors (Red)
    static let errorRed = Color(hex: "DC2626")        // Error red
    static let errorRedLight = Color(hex: "EF4444")   // Light error
    
    // MARK: - Neutral Colors (Grays)
    static let neutralGray50 = Color(hex: "F9FAFB")   // Very light gray
    static let neutralGray100 = Color(hex: "F3F4F6")  // Light gray
    static let neutralGray200 = Color(hex: "E5E7EB")  // Medium light gray
    static let neutralGray300 = Color(hex: "D1D5DB")  // Medium gray
    static let neutralGray400 = Color(hex: "9CA3AF")  // Medium dark gray
    static let neutralGray500 = Color(hex: "6B7280")  // Dark gray
    static let neutralGray600 = Color(hex: "4B5563")  // Darker gray
    static let neutralGray700 = Color(hex: "374151")  // Very dark gray
    static let neutralGray800 = Color(hex: "1F2937")  // Almost black
    static let neutralGray900 = Color(hex: "111827")  // Black
    
    // MARK: - Background Colors
    static let backgroundPrimary = Color(hex: "FFFFFF")    // White background
    static let backgroundSecondary = Color(hex: "F8FAFC")  // Light blue-gray background
    static let backgroundTertiary = Color(hex: "F1F5F9")  // Slightly darker background
    
    // MARK: - Surface Colors
    static let surfacePrimary = Color(hex: "FFFFFF")       // White surface
    static let surfaceSecondary = Color(hex: "F8FAFC")    // Light surface
    static let surfaceTertiary = Color(hex: "F1F5F9")    // Darker surface
    
    // MARK: - Text Colors
    static let textPrimary = Color(hex: "111827")         // Primary text
    static let textSecondary = Color(hex: "4B5563")       // Secondary text
    static let textTertiary = Color(hex: "9CA3AF")        // Tertiary text
    static let textInverse = Color(hex: "FFFFFF")         // Inverse text (on dark backgrounds)
    
    // MARK: - Border Colors
    static let borderPrimary = Color(hex: "E5E7EB")       // Primary border
    static let borderSecondary = Color(hex: "D1D5DB")     // Secondary border
    static let borderAccent = Color(hex: "3B82F6")        // Accent border
    
    // MARK: - Shadow Colors
    static let shadowLight = Color(hex: "000000").opacity(0.05)   // Light shadow
    static let shadowMedium = Color(hex: "000000").opacity(0.1)   // Medium shadow
    static let shadowHeavy = Color(hex: "000000").opacity(0.15)  // Heavy shadow
    
    // MARK: - Gradient Colors
    static let gradientPrimary = LinearGradient(
        colors: [primaryBlue, primaryBlueLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let gradientSecondary = LinearGradient(
        colors: [secondaryTeal, secondaryTealLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let gradientSuccess = LinearGradient(
        colors: [successGreen, successGreenLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let gradientBackground = LinearGradient(
        colors: [backgroundPrimary, backgroundSecondary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Color Hex Initializer
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
