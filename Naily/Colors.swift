import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case burgundy
    case roseGold
    case nudeChampagne
    case lavender
    case peach
    case sage

    var id: String { rawValue }
    var colorScheme: ColorScheme { self == .burgundy ? .dark : .light }

    var title: String {
        switch self {
        case .roseGold: return "Рожеве золото"
        case .nudeChampagne: return "Нюд і шампань"
        case .lavender: return "Лаванда"
        case .peach: return "Персик"
        case .sage: return "Шавлія"
        case .burgundy: return "Бургунді (Темна)"
        }
    }

    var background: Color {
        switch self {
        case .roseGold:      return Color(red: 255/255, green: 249/255, blue: 250/255) // #FFF9FA
        case .nudeChampagne: return Color(red: 252/255, green: 248/255, blue: 243/255) // #FCF8F3
        case .lavender:      return Color(red: 249/255, green: 247/255, blue: 253/255) // #F9F7FD
        case .peach:         return Color(red: 255/255, green: 248/255, blue: 244/255) // #FFF8F4
        case .sage:          return Color(red: 246/255, green: 250/255, blue: 247/255) // #F6FAF7
        case .burgundy:      return Color(red: 24/255, green: 11/255, blue: 16/255)    // #180B10
        }
    }

    var backgroundGradient: [Color] {
        switch self {
        case .burgundy: return [Color(red: 24/255, green: 11/255, blue: 16/255), Color(red: 36/255, green: 16/255, blue: 24/255)]
        default: return [background, background]
        }
    }

    var accent: Color {
        switch self {
        case .burgundy:      return Color(red: 194/255, green: 141/255, blue: 148/255) // #C28D94
        case .roseGold:      return Color(red: 201/255, green: 75/255, blue: 124/255)  // #C94B7C
        case .nudeChampagne: return Color(red: 164/255, green: 108/255, blue: 82/255)  // #A46C52
        case .lavender:      return Color(red: 125/255, green: 90/255, blue: 176/255)  // #7D5AB0
        case .peach:         return Color(red: 201/255, green: 94/255, blue: 66/255)   // #C95E42
        case .sage:          return Color(red: 73/255, green: 126/255, blue: 101/255)  // #497E65
        }
    }

    var accentSoft: Color {
        switch self {
        case .roseGold:      return Color(red: 252/255, green: 235/255, blue: 242/255)
        case .nudeChampagne: return Color(red: 246/255, green: 236/255, blue: 228/255)
        case .lavender:      return Color(red: 239/255, green: 232/255, blue: 249/255)
        case .peach:         return Color(red: 253/255, green: 236/255, blue: 228/255)
        case .sage:          return Color(red: 230/255, green: 243/255, blue: 236/255)
        case .burgundy:      return Color(red: 68/255, green: 28/255, blue: 45/255)
        }
    }

    var gold: Color {
        switch self {
        case .roseGold:      return Color(red: 201/255, green: 162/255, blue: 75/255)
        case .nudeChampagne: return Color(red: 194/255, green: 152/255, blue: 86/255)
        case .lavender:      return Color(red: 178/255, green: 148/255, blue: 198/255)
        case .peach:         return Color(red: 214/255, green: 164/255, blue: 92/255)
        case .sage:          return Color(red: 196/255, green: 166/255, blue: 94/255)
        case .burgundy:      return Color(red: 229/255, green: 194/255, blue: 125/255) // #E5C27D
        }
    }

    var goldText: Color {
        switch self {
        case .roseGold:      return Color(red: 143/255, green: 106/255, blue: 30/255) // #8F6A1E
        case .nudeChampagne: return Color(red: 138/255, green: 99/255, blue: 41/255)
        case .lavender:      return Color(red: 122/255, green: 87/255, blue: 153/255)
        case .peach:         return Color(red: 150/255, green: 102/255, blue: 34/255)
        case .sage:          return Color(red: 128/255, green: 99/255, blue: 34/255)
        case .burgundy:      return Color(red: 242/255, green: 210/255, blue: 145/255)
        }
    }

    var goldSoft: Color {
        switch self {
        case .roseGold:      return Color(red: 253/255, green: 248/255, blue: 233/255)
        case .nudeChampagne: return Color(red: 251/255, green: 245/255, blue: 234/255)
        case .lavender:      return Color(red: 245/255, green: 240/255, blue: 250/255)
        case .peach:         return Color(red: 254/255, green: 247/255, blue: 232/255)
        case .sage:          return Color(red: 250/255, green: 247/255, blue: 236/255)
        case .burgundy:      return Color(red: 58/255, green: 42/255, blue: 28/255)
        }
    }

    var cardBorder: Color {
        switch self {
        case .roseGold:      return Color(red: 241/255, green: 228/255, blue: 232/255)
        case .nudeChampagne: return Color(red: 236/255, green: 226/255, blue: 215/255)
        case .lavender:      return Color(red: 229/255, green: 222/255, blue: 240/255)
        case .peach:         return Color(red: 242/255, green: 225/255, blue: 216/255)
        case .sage:          return Color(red: 219/255, green: 232/255, blue: 224/255)
        case .burgundy:      return Color(red: 74/255, green: 43/255, blue: 54/255) // #4A2B36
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
    static var appTextPrimary: Color { ThemeManager.shared.current == .burgundy ? Color(red: 248/255, green: 238/255, blue: 240/255) : Color(red: 31/255, green: 26/255, blue: 29/255) }
    static var appTextSecondary: Color { ThemeManager.shared.current == .burgundy ? Color(red: 210/255, green: 188/255, blue: 196/255) : Color(red: 100/255, green: 91/255, blue: 97/255) }
    static var appAccentPink: Color { ThemeManager.shared.current.accent }
    static var appAccentPinkSoft: Color { ThemeManager.shared.current.accentSoft }
    static var appAccentGold: Color { ThemeManager.shared.current.gold }
    static var appAccentGoldText: Color { ThemeManager.shared.current.goldText }
    static var appAccentGoldSoft: Color { ThemeManager.shared.current.goldSoft }
    static let appGreen = Color(red: 27/255, green: 139/255, blue: 92/255)            // #1B8B5C (stronger AA contrast)
    static var appGreenText: Color { ThemeManager.shared.current == .burgundy ? Color(red: 92/255, green: 214/255, blue: 156/255) : appGreen }
    static let appOchre = Color(red: 216/255, green: 170/255, blue: 72/255)           // #D8AA48
    static var cardBorder: Color { ThemeManager.shared.current.cardBorder }
    static let appOverlapRed = Color(red: 255/255, green: 77/255, blue: 77/255) // #FF4D4D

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
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(isGold ? Color.appAccentGoldSoft.opacity(0.85) : (ThemeManager.shared.current == .burgundy ? Color(red: 38/255, green: 20/255, blue: 27/255).opacity(0.85) : Color.white))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(isGold ? Color.appAccentGold.opacity(0.75) : Color.cardBorder, lineWidth: isGold ? 1.4 : 1)
            )
            .shadow(
                color: ThemeManager.shared.current == .burgundy ? Color.black.opacity(0.45) : Color.black.opacity(0.045),
                radius: ThemeManager.shared.current == .burgundy ? 12 : 10,
                x: 0,
                y: 5
            )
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

extension Color {
    static var appCardSurface: Color { ThemeManager.shared.current == .burgundy ? Color(red: 36/255, green: 16/255, blue: 24/255) : Color.white }
}
