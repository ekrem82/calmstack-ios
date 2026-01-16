//
//  CalmStackApp.swift
//  CalmStack
//
//  Main app entry point with all managers
//

import SwiftUI
import AppTrackingTransparency

@main
struct CalmStackApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var adManager = AdManager.shared
    @StateObject private var livesManager = LivesManager.shared
    @StateObject private var themeManager = ThemeManager.shared
    @StateObject private var profileManager = UserProfileManager.shared
    @StateObject private var ambientManager = AmbientSoundManager.shared
    @StateObject private var localization = L10n.shared
    @StateObject private var notificationManager = NotificationManager.shared
    @StateObject private var premiumManager = PremiumManager.shared
    
    init() {
        AdManager.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(adManager)
                .environmentObject(livesManager)
                .environmentObject(themeManager)
                .environmentObject(profileManager)
                .environmentObject(ambientManager)
                .environmentObject(localization)
                .environmentObject(notificationManager)
                .environmentObject(premiumManager)
                .preferredColorScheme(themeManager.colorSchemeOverride)
                .animation(.easeInOut(duration: 0.3), value: themeManager.currentTheme.id)
                .id(localization.currentLanguage)
                .onAppear {
                    notificationManager.clearBadge()
                    requestTrackingPermission()
                }
        }
    }
    
    private func requestTrackingPermission() {
        // Delay to ensure app is fully loaded
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            ATTrackingManager.requestTrackingAuthorization { status in
                // AdMob will handle based on authorization status
                print("ATT Status: \(status.rawValue)")
            }
        }
    }
}
