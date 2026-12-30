import SwiftUI
import UIKit
import UserNotifications

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        NotificationManager.shared.configure()
        NotificationManager.shared.requestAuthorization()
        return true
    }
}

@main
struct NailyApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView().environment(\.locale, Locale(identifier: "uk_UA")).tint(ThemeManager.shared.current.accent)
                .preferredColorScheme(ThemeManager.shared.current == .burgundy ? .dark : .light)
                .onChange(of: scenePhase) { newPhase in
                    if newPhase == .active {
                        UIApplication.shared.applicationIconBadgeNumber = 0
                        NotificationManager.shared.refreshAuthorizationStatus()
                    }
                }
        }
    }
}
