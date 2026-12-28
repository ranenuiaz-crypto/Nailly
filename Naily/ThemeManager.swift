import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case burgundy = "Бордова (Основна)"
    case pastel = "Ніжно-рожева (Світла)"
    
    var id: String { rawValue }
    
    var background: Color {
        switch self {
        case .burgundy: return Color(red: 0.11, green: 0.05, blue: 0.07) // #1C0D12
        case .pastel: return Color(red: 0.99, green: 0.95, blue: 0.96)
        }
    }
    
    var cardBackground: Color {
        switch self {
        case .burgundy: return Color(red: 0.18, green: 0.09, blue: 0.12) // #2E171F
        case .pastel: return Color.white
        }
    }
    
    var accent: Color {
        switch self {
        case .burgundy: return Color(red: 0.91, green: 0.54, blue: 0.65) // рожево-золотий
        case .pastel: return Color(red: 0.93, green: 0.36, blue: 0.54)
        }
    }
    
    var goldAccent: Color {
        switch self {
        case .burgundy: return Color(red: 0.90, green: 0.75, blue: 0.48) // золото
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
