import SwiftUI

extension Color {
    static let appBackground = Color(red: 255/255, green: 249/255, blue: 250/255)      // #FFF9FA
    static let appTextPrimary = Color(red: 31/255, green: 26/255, blue: 29/255)        // #1F1A1D
    static let appTextSecondary = Color(red: 110/255, green: 101/255, blue: 107/255)   // #6E656B
    static let appAccentPink = Color(red: 216/255, green: 90/255, blue: 139/255)       // #D85A8B
    static let appAccentPinkSoft = Color(red: 252/255, green: 235/255, blue: 242/255)  // #FCEBF2
    static let appAccentGold = Color(red: 201/255, green: 162/255, blue: 75/255)       // #C9A24B
    static let appAccentGoldSoft = Color(red: 253/255, green: 248/255, blue: 233/255)  // #FDF8E9
    static let appGreen = Color(red: 31/255, green: 157/255, blue: 104/255)            // #1F9D68
    static let appOchre = Color(red: 224/255, green: 184/255, blue: 90/255)            // #E0B85A
    static let cardBorder = Color(red: 241/255, green: 228/255, blue: 232/255)         // #F1E4E8

    static let avatarPalette: [Color] = [
        Color(red: 252/255, green: 228/255, blue: 236/255),
        Color(red: 253/255, green: 243/255, blue: 215/255),
        Color(red: 232/255, green: 245/255, blue: 238/255),
        Color(red: 237/255, green: 231/255, blue: 246/255),
        Color(red: 227/255, green: 242/255, blue: 253/255)
    ]
}

struct AppCardStyle: ViewModifier {
    var isGold: Bool = false
    var cornerRadius: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(isGold ? Color.appAccentGoldSoft.opacity(0.65) : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(isGold ? Color.appAccentGold.opacity(0.85) : Color.cardBorder, lineWidth: isGold ? 1.5 : 1)
            )
            .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)
    }
}

extension View {
    func appCard(isGold: Bool = false, cornerRadius: CGFloat = 20) -> some View {
        modifier(AppCardStyle(isGold: isGold, cornerRadius: cornerRadius))
    }
}

extension Double {
    var uahString: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        formatter.maximumFractionDigits = 0
        let formatted = formatter.string(from: NSNumber(value: self.rounded())) ?? "\(Int(self.rounded()))"
        return "\(formatted) ₴"
    }
}
