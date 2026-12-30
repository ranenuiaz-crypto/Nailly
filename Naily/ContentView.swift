import SwiftUI

struct ContentView: View {
    @StateObject private var store = NaillyStore()
    @ObservedObject private var themeManager = ThemeManager.shared
    @State private var selectedTab: Int = 0
    @State private var showNewAppointmentSheet = false

    init() {
        Self.configureTabBarAppearance(for: ThemeManager.shared.current)
    }

    private static func configureTabBarAppearance(for theme: AppTheme) {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        let isBurgundy = theme == .burgundy
        let barColor = isBurgundy
            ? UIColor(red: 24/255, green: 11/255, blue: 16/255, alpha: 1.0)
            : UIColor.white
        appearance.backgroundColor = barColor
        appearance.shadowColor = isBurgundy
            ? UIColor(red: 74/255, green: 43/255, blue: 54/255, alpha: 1.0)
            : UIColor(red: 241/255, green: 228/255, blue: 232/255, alpha: 1.0)
        let muted = isBurgundy
            ? UIColor(red: 170/255, green: 140/255, blue: 152/255, alpha: 1.0)
            : UIColor(red: 100/255, green: 91/255, blue: 97/255, alpha: 1.0)
        appearance.stackedLayoutAppearance.normal.iconColor = muted
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: muted]
        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                NaillyHeaderView(
                    store: store,
                    onTapBell: { store.testSound() },
                    onTapAdd: { showNewAppointmentSheet = true }
                )

                TabView(selection: $selectedTab) {
                    AppointmentsView(store: store, showAddSheet: $showNewAppointmentSheet)
                        .tabItem { Label("Записи", systemImage: "calendar") }
                        .tag(0)

                    ClientsView(store: store, onBookClient: {
                        selectedTab = 0
                        showNewAppointmentSheet = true
                    })
                    .tabItem { Label("Клієнти", systemImage: "person.2") }
                    .tag(1)

                    IncomeView(store: store)
                        .tabItem { Label("Дохід", systemImage: "wallet.pass") }
                        .tag(2)

                    SettingsView(store: store)
                        .tabItem { Label("Ще", systemImage: "gearshape") }
                        .tag(3)
                }
                .accentColor(themeManager.current.accent)
            }
            .background(themeManager.current.background.ignoresSafeArea())
            .id(themeManager.current.rawValue)

            if let toast = store.toastMessage {
                Text(toast)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.appTextPrimary.opacity(0.92)))
                    .shadow(color: Color.black.opacity(0.15), radius: 8, y: 4)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(100)
            }
        }
        .preferredColorScheme(themeManager.current.colorScheme)
        .environment(\.locale, Locale(identifier: "uk_UA"))
        .tint(themeManager.current.accent)
        .onChange(of: themeManager.current) { newTheme in
            Self.configureTabBarAppearance(for: newTheme)
        }
        .sheet(isPresented: $showNewAppointmentSheet) {
            AddAppointmentSheet(store: store, defaultDate: store.selectedDate)
        }
    }
}

struct NaillyHeaderView: View {
    @ObservedObject var store: NaillyStore
    var onTapBell: () -> Void
    var onTapAdd: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.appAccentPink, Color.appAccentPink.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)
                Image(systemName: "sparkles")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 1) {
                Text(store.masterName.isEmpty ? "Nailly Studio" : store.masterName)
                    .font(.system(size: 18, weight: .semibold, design: .serif))
                    .foregroundColor(.appTextPrimary)
                    .lineLimit(1)
                if !store.masterInstagram.isEmpty {
                    Text("@\(store.masterInstagram)")
                        .font(.caption.weight(.medium))
                        .foregroundColor(.appAccentGoldText)
                        .lineLimit(1)
                }
            }

            Spacer()

            Button(action: onTapBell) {
                ZStack {
                    Circle()
                        .fill(Color.appAccentGoldSoft)
                        .frame(width: 38, height: 38)
                        .overlay(Circle().stroke(Color.appAccentGold.opacity(0.6), lineWidth: 1))
                    Image(systemName: "bell")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.appAccentGoldText)
                }
            }

            Button(action: onTapAdd) {
                HStack(spacing: 4) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .bold))
                    Text("Запис")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(Capsule().fill(Color.appAccentPink))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.appCardSurface)
        .overlay(
            Rectangle()
                .fill(Color.appAccentGold.opacity(0.35))
                .frame(height: 1),
            alignment: .bottom
        )
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
