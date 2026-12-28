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

    var goldText: Color {
        switch self {
        case .roseGold:      return Color(red: 143/255, green: 106/255, blue: 30/255) // #8F6A1E
        case .nudeChampagne: return Color(red: 138/255, green: 99/255, blue: 41/255)
        case .lavender:      return Color(red: 122/255, green: 87/255, blue: 153/255)
        case .peach:         return Color(red: 150/255, green: 102/255, blue: 34/255)
        case .sage:          return Color(red: 128/255, green: 99/255, blue: 34/255)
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
    static let appTextSecondary = Color(red: 100/255, green: 91/255, blue: 97/255)    // #645B61 (stronger AA+ contrast)
    static var appAccentPink: Color { ThemeManager.shared.current.accent }
    static var appAccentPinkSoft: Color { ThemeManager.shared.current.accentSoft }
    static var appAccentGold: Color { ThemeManager.shared.current.gold }
    static var appAccentGoldText: Color { ThemeManager.shared.current.goldText }
    static var appAccentGoldSoft: Color { ThemeManager.shared.current.goldSoft }
    static let appGreen = Color(red: 27/255, green: 139/255, blue: 92/255)            // #1B8B5C (stronger AA contrast)
    static let appOchre = Color(red: 216/255, green: 170/255, blue: 72/255)           // #D8AA48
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
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(isGold ? Color.appAccentGoldSoft.opacity(0.85) : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(isGold ? Color.appAccentGold.opacity(0.75) : Color.cardBorder, lineWidth: isGold ? 1.4 : 1)
            )
            .shadow(color: Color.black.opacity(0.045), radius: 10, x: 0, y: 4)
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

// MARK: - ThemeManager (Dark Burgundy default & Pastel)
enum AppTheme: String, CaseIterable, Identifiable {
    case burgundy = "Бордова (Основна)"
    case pastel = "Ніжно-рожева (Світла)"
    
    var id: String { rawValue }
    
    var background: Color {
        switch self {
        case .burgundy: return Color(red: 0.11, green: 0.05, blue: 0.07)
        case .pastel: return Color(red: 0.99, green: 0.95, blue: 0.96)
        }
    }
    
    var cardBackground: Color {
        switch self {
        case .burgundy: return Color(red: 0.18, green: 0.09, blue: 0.12)
        case .pastel: return Color.white
        }
    }
    
    var accent: Color {
        switch self {
        case .burgundy: return Color(red: 0.91, green: 0.54, blue: 0.65)
        case .pastel: return Color(red: 0.93, green: 0.36, blue: 0.54)
        }
    }
    
    var goldAccent: Color {
        switch self {
        case .burgundy: return Color(red: 0.90, green: 0.75, blue: 0.48)
        case .pastel: return Color(red: 0.85, green: 0.68, blue: 0.35)
        }
    }
    
    var textPrimary: Color {
        switch self {
        case .burgundy: return .white
        case .pastel: return Color(red: 0.15, green: 0.12, blue: 0.14)
        }
    }
    
    var textSecondary: Color {
        switch self {
        case .burgundy: return Color(white: 0.75)
        case .pastel: return .gray
        }
    }
    
    var colorScheme: ColorScheme {
        switch self {
        case .burgundy: return .dark
        case .pastel: return .light
        }
    }
}

final class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    @AppStorage("selected_app_theme") var currentThemeRaw: String = AppTheme.burgundy.rawValue
    
    var current: AppTheme {
        get { AppTheme(rawValue: currentThemeRaw) ?? .burgundy }
        set {
            currentThemeRaw = newValue.rawValue
            objectWillChange.send()
        }
    }
}
