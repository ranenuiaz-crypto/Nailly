import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case roseGold
    case nudeChampagne
    case lavender
    case peach
    case sage

    var id: String { rawValue }

    var title: String {
        switch self {
        case .roseGold: return "Рожеве золото"
        case .nudeChampagne: return "Нюд і шампань"
        case .lavender: return "Лаванда"
        case .peach: return "Персик"
        case .sage: return "Шавлія"
        }
    }

    var background: Color {
        switch self {
        case .roseGold:      return Color(red: 255/255, green: 249/255, blue: 250/255) // #FFF9FA
        case .nudeChampagne: return Color(red: 252/255, green: 248/255, blue: 243/255) // #FCF8F3
        case .lavender:      return Color(red: 249/255, green: 247/255, blue: 253/255) // #F9F7FD
        case .peach:         return Color(red: 255/255, green: 248/255, blue: 244/255) // #FFF8F4
        case .sage:          return Color(red: 246/255, green: 250/255, blue: 247/255) // #F6FAF7
        }
    }

    var accent: Color {
        switch self {
        case .roseGold:      return Color(red: 216/255, green: 90/255, blue: 139/255)  // #D85A8B
        case .nudeChampagne: return Color(red: 186/255, green: 134/255, blue: 108/255) // #BA866C
        case .lavender:      return Color(red: 146/255, green: 112/255, blue: 196/255) // #9270C4
        case .peach:         return Color(red: 224/255, green: 122/255, blue: 95/255)  // #E07A5F
        case .sage:          return Color(red: 95/255, green: 148/255, blue: 122/255)  // #5F947A
        }
    }

    var accentSoft: Color {
        switch self {
        case .roseGold:      return Color(red: 252/255, green: 235/255, blue: 242/255)
        case .nudeChampagne: return Color(red: 246/255, green: 236/255, blue: 228/255)
        case .lavender:      return Color(red: 239/255, green: 232/255, blue: 249/255)
        case .peach:         return Color(red: 253/255, green: 236/255, blue: 228/255)
        case .sage:          return Color(red: 230/255, green: 243/255, blue: 236/255)
        }
    }

    var gold: Color {
        switch self {
        case .roseGold:      return Color(red: 201/255, green: 162/255, blue: 75/255)
        case .nudeChampagne: return Color(red: 194/255, green: 152/255, blue: 86/255)
        case .lavender:      return Color(red: 178/255, green: 148/255, blue: 198/255)
        case .peach:         return Color(red: 214/255, green: 164/255, blue: 92/255)
        case .sage:          return Color(red: 196/255, green: 166/255, blue: 94/255)
        }
    }

    var goldSoft: Color {
        switch self {
        case .roseGold:      return Color(red: 253/255, green: 248/255, blue: 233/255)
        case .nudeChampagne: return Color(red: 251/255, green: 245/255, blue: 234/255)
        case .lavender:      return Color(red: 245/255, green: 240/255, blue: 250/255)
        case .peach:         return Color(red: 254/255, green: 247/255, blue: 232/255)
        case .sage:          return Color(red: 250/255, green: 247/255, blue: 236/255)
        }
    }

    var cardBorder: Color {
        switch self {
        case .roseGold:      return Color(red: 241/255, green: 228/255, blue: 232/255)
        case .nudeChampagne: return Color(red: 236/255, green: 226/255, blue: 215/255)
        case .lavender:      return Color(red: 229/255, green: 222/255, blue: 240/255)
        case .peach:         return Color(red: 242/255, green: 225/255, blue: 216/255)
        case .sage:          return Color(red: 219/255, green: 232/255, blue: 224/255)
        }
    }
}

final class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @Published var current: AppTheme {
        didSet {
            UserDefaults.standard.set(current.rawValue, forKey: "nailly_theme")
        }
    }

    private init() {
        let saved = UserDefaults.standard.string(forKey: "nailly_theme") ?? ""
        self.current = AppTheme(rawValue: saved) ?? .roseGold
    }
}

extension Color {
    static var appBackground: Color { ThemeManager.shared.current.background }
    static let appTextPrimary = Color(red: 31/255, green: 26/255, blue: 29/255)        // #1F1A1D
    static let appTextSecondary = Color(red: 110/255, green: 101/255, blue: 107/255)   // #6E656B
    static var appAccentPink: Color { ThemeManager.shared.current.accent }
    static var appAccentPinkSoft: Color { ThemeManager.shared.current.accentSoft }
    static var appAccentGold: Color { ThemeManager.shared.current.gold }
    static var appAccentGoldSoft: Color { ThemeManager.shared.current.goldSoft }
    static let appGreen = Color(red: 31/255, green: 157/255, blue: 104/255)            // #1F9D68
    static let appOchre = Color(red: 224/255, green: 184/255, blue: 90/255)            // #E0B85A
    static var cardBorder: Color { ThemeManager.shared.current.cardBorder }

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
                    .fill(isGold ? Color.appAccentGoldSoft.opacity(0.75) : Color.white)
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
