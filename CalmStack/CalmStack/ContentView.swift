//
//  ContentView.swift
//  CalmStack
//
//  Main entry point with splash screen
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var adManager: AdManager
    @EnvironmentObject var themeManager: ThemeManager
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            // Main content
            Group {
                if appState.hasCompletedOnboarding {
                    DashboardView()
                } else {
                    OnboardingView()
                }
            }
            .opacity(showSplash ? 0 : 1)
            
            // Animated background (snow, rain, particles, stars) - OVERLAY
            if themeManager.animatedBackgroundEnabled && themeManager.selectedBackgroundAnimation != .none {
                AnimatedBackgroundView(animation: themeManager.selectedBackgroundAnimation)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .id(themeManager.selectedBackgroundAnimation)
            }
            
            // Splash screen overlay
            if showSplash {
                SplashScreen {
                    withAnimation(.easeOut(duration: 0.5)) {
                        showSplash = false
                    }
                }
                .transition(.opacity)
            }
        }
        .id(themeManager.animatedBackgroundEnabled)
    }
}


