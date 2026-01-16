//
//  OnboardingView.swift
//  CalmStack
//
//  Premium 4-screen onboarding with rich animations
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.colorScheme) var colorScheme
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            // Animated background
            OnboardingBackground(colorScheme: colorScheme)
            
            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    OnboardingPage1(colorScheme: colorScheme).tag(0)
                    OnboardingPage2(colorScheme: colorScheme).tag(1)
                    OnboardingPage3(colorScheme: colorScheme).tag(2)
                    OnboardingPage4(colorScheme: colorScheme, onComplete: completeOnboarding).tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.4), value: currentPage)
                
                // Page indicator and button
                VStack(spacing: AppSpacing.lg) {
                    // Animated page dots
                    HStack(spacing: 10) {
                        ForEach(0..<4, id: \.self) { index in
                            Capsule()
                                .fill(index == currentPage ? ThemeColors.primary : (colorScheme == .dark ? Color.white.opacity(0.3) : Color.gray.opacity(0.3)))
                                .frame(width: index == currentPage ? 24 : 8, height: 8)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentPage)
                        }
                    }
                    
                    // Continue button
                    if currentPage < 3 {
                        Button(L10n.shared.continueButton) {
                            SoundManager.shared.playWithHaptic(.pageSwipe, haptic: .light)
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                currentPage += 1
                            }
                        }
                        .buttonStyle(OnboardingButtonStyle())
                        .padding(.horizontal, AppSpacing.xl)
                    }
                }
                .padding(.bottom, AppSpacing.xxl)
            }
        }
    }
    
    private func completeOnboarding() {
        SoundManager.shared.playWithHaptic(.success, haptic: .success)
        appState.completeOnboarding()
    }
}

// MARK: - Premium Button Style
struct OnboardingButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                LinearGradient(
                    colors: [ThemeColors.primary, ThemeColors.secondary],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
            .shadow(color: ThemeColors.primary.opacity(0.4), radius: 12, y: 6)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Animated Background
struct OnboardingBackground: View {
    let colorScheme: ColorScheme
    @State private var animate = false
    
    var body: some View {
        ZStack {
            // Base gradient
            LinearGradient(
                colors: colorScheme == .dark
                    ? [Color(red: 0.08, green: 0.1, blue: 0.18), Color(red: 0.12, green: 0.08, blue: 0.16)]
                    : [Color(red: 0.95, green: 0.97, blue: 1.0), Color(red: 0.92, green: 0.95, blue: 0.98)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Floating orbs
            GeometryReader { geo in
                ForEach(0..<6, id: \.self) { index in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    orbColor(for: index).opacity(0.3),
                                    orbColor(for: index).opacity(0.0)
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: orbSize(for: index) / 2
                            )
                        )
                        .frame(width: orbSize(for: index), height: orbSize(for: index))
                        .offset(x: orbOffset(for: index, in: geo.size).x,
                                y: orbOffset(for: index, in: geo.size).y + (animate ? 20 : -20))
                        .animation(
                            .easeInOut(duration: Double.random(in: 3...5))
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.3),
                            value: animate
                        )
                }
            }
        }
        .onAppear { animate = true }
    }
    
    private func orbColor(for index: Int) -> Color {
        let colors: [Color] = [ThemeColors.primary, AppColors.calmMode, AppColors.gameMode, .purple.opacity(0.6), .cyan.opacity(0.6), .pink.opacity(0.5)]
        return colors[index % colors.count]
    }
    
    private func orbSize(for index: Int) -> CGFloat {
        [120, 180, 100, 150, 90, 200][index % 6]
    }
    
    private func orbOffset(for index: Int, in size: CGSize) -> CGPoint {
        let positions: [(CGFloat, CGFloat)] = [
            (0.1, 0.15), (0.85, 0.1), (0.15, 0.5),
            (0.9, 0.45), (0.3, 0.85), (0.75, 0.8)
        ]
        let pos = positions[index % positions.count]
        return CGPoint(x: size.width * pos.0, y: size.height * pos.1)
    }
}

// MARK: - Page 1: Welcome
struct OnboardingPage1: View {
    let colorScheme: ColorScheme
    @State private var animateRings = false
    @State private var showContent = false
    
    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            Spacer()
            
            // Animated multi-ring breathing visual
            ZStack {
                ForEach(0..<4, id: \.self) { ring in
                    Circle()
                        .stroke(
                            ThemeColors.primary.opacity(0.15 + Double(ring) * 0.1),
                            lineWidth: 2
                        )
                        .frame(width: CGFloat(180 - ring * 35), height: CGFloat(180 - ring * 35))
                        .scaleEffect(animateRings ? 1.15 - CGFloat(ring) * 0.03 : 0.95 + CGFloat(ring) * 0.03)
                }
                
                // Center icon with glow
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [ThemeColors.primary.opacity(0.3), ThemeColors.primary.opacity(0)],
                                center: .center,
                                startRadius: 20,
                                endRadius: 60
                            )
                        )
                        .frame(width: 120, height: 120)
                        .scaleEffect(animateRings ? 1.2 : 0.9)
                    
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 50, weight: .light))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [ThemeColors.primary, ThemeColors.secondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                    animateRings = true
                }
                withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                    showContent = true
                }
            }
            
            VStack(spacing: AppSpacing.md) {
                Text(L10n.shared.tagline)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                    .multilineTextAlignment(.center)
                    .opacity(showContent ? 1 : 0)
                    .offset(y: showContent ? 0 : 20)
                
                Text(L10n.shared.shortCognitiveExercises)
                    .font(.system(size: 16))
                    .foregroundColor(colorScheme == .dark ? AppColors.textSecondaryDark : AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppSpacing.xl)
                    .opacity(showContent ? 1 : 0)
                    .offset(y: showContent ? 0 : 15)
            }
            
            Spacer()
            Spacer()
        }
        .padding()
    }
}

// MARK: - Page 2: Two Modes
struct OnboardingPage2: View {
    let colorScheme: ColorScheme
    @State private var showCards = false
    @State private var animateIcons = false
    
    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            Spacer()
            
            Text(L10n.shared.twoModesOneGoal)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
            
            VStack(spacing: AppSpacing.md) {
                PremiumModeCard(
                    icon: "leaf.fill",
                    title: L10n.shared.calmMode,
                    description: L10n.shared.mentalReset,
                    color: AppColors.calmMode,
                    colorScheme: colorScheme,
                    delay: 0,
                    showCard: showCards,
                    animateIcon: animateIcons
                )
                
                PremiumModeCard(
                    icon: "bolt.fill",
                    title: L10n.shared.gameMode,
                    description: L10n.shared.focusChallenges,
                    color: AppColors.gameMode,
                    colorScheme: colorScheme,
                    delay: 0.15,
                    showCard: showCards,
                    animateIcon: animateIcons
                )
            }
            .padding(.horizontal, AppSpacing.lg)
            
            // Feature badges
            HStack(spacing: AppSpacing.lg) {
                FeatureBadge(icon: "checkmark.seal.fill", text: L10n.shared.noSubscriptions, colorScheme: colorScheme)
                FeatureBadge(icon: "bell.slash.fill", text: L10n.shared.noForcedAds, colorScheme: colorScheme)
            }
            .opacity(showCards ? 1 : 0)
            .offset(y: showCards ? 0 : 20)
            .animation(.easeOut(duration: 0.5).delay(0.4), value: showCards)
            
            Spacer()
            Spacer()
        }
        .padding()
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                showCards = true
            }
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true).delay(0.5)) {
                animateIcons = true
            }
        }
    }
}

struct PremiumModeCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    let colorScheme: ColorScheme
    let delay: Double
    let showCard: Bool
    let animateIcon: Bool
    
    var body: some View {
        HStack(spacing: AppSpacing.md) {
            // Animated icon container
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 56, height: 56)
                    .scaleEffect(animateIcon ? 1.1 : 1.0)
                
                Image(systemName: icon)
                    .font(.system(size: 26))
                    .foregroundColor(color)
                    .rotationEffect(.degrees(animateIcon ? 5 : -5))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(colorScheme == .dark ? AppColors.textSecondaryDark : AppColors.textSecondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color.opacity(0.6))
        }
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.white)
                .shadow(color: color.opacity(colorScheme == .dark ? 0.2 : 0.15), radius: 12, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
        .opacity(showCard ? 1 : 0)
        .offset(y: showCard ? 0 : 30)
        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(delay), value: showCard)
    }
}

struct FeatureBadge: View {
    let icon: String
    let text: String
    let colorScheme: ColorScheme
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(AppColors.success)
            
            Text(text)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(colorScheme == .dark ? AppColors.textSecondaryDark : AppColors.textSecondary)
        }
    }
}

// MARK: - Page 3: Fair Rewards
struct OnboardingPage3: View {
    let colorScheme: ColorScheme
    @State private var animateGift = false
    @State private var showItems = false
    
    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            Spacer()
            
            // Animated gift icon
            ZStack {
                // Glow effect
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [AppColors.warning.opacity(0.3), AppColors.warning.opacity(0)],
                            center: .center,
                            startRadius: 20,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                    .scaleEffect(animateGift ? 1.2 : 0.9)
                
                // Gift container
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [AppColors.warning.opacity(0.2), AppColors.warning.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: "gift.fill")
                        .font(.system(size: 45))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.warning, Color.orange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .scaleEffect(animateGift ? 1.1 : 1.0)
                        .rotationEffect(.degrees(animateGift ? 3 : -3))
                }
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    animateGift = true
                }
                withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
                    showItems = true
                }
            }
            
            Text(L10n.shared.fairOptionalRewards)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
            
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                ForEach(Array([
                    L10n.shared.adInfo1,
                    L10n.shared.adInfo2,
                    L10n.shared.adInfo3,
                    L10n.shared.adInfo4
                ].enumerated()), id: \.offset) { index, text in
                    PremiumAdInfoRow(text: text, colorScheme: colorScheme)
                        .opacity(showItems ? 1 : 0)
                        .offset(x: showItems ? 0 : -30)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * 0.1), value: showItems)
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            
            Spacer()
            Spacer()
        }
        .padding()
    }
}

struct PremiumAdInfoRow: View {
    let text: String
    let colorScheme: ColorScheme
    
    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            ZStack {
                Circle()
                    .fill(AppColors.success.opacity(0.15))
                    .frame(width: 24, height: 24)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(AppColors.success)
            }
            
            Text(text)
                .font(.system(size: 16))
                .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
        }
    }
}

// MARK: - Page 4: Get Started
struct OnboardingPage4: View {
    let colorScheme: ColorScheme
    let onComplete: () -> Void
    @State private var animateShield = false
    @State private var showContent = false
    
    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            Spacer()
            
            // Animated shield
            ZStack {
                // Outer glow rings
                ForEach(0..<3, id: \.self) { ring in
                    Circle()
                        .stroke(ThemeColors.primary.opacity(0.1 - Double(ring) * 0.03), lineWidth: 1.5)
                        .frame(width: CGFloat(140 + ring * 30), height: CGFloat(140 + ring * 30))
                        .scaleEffect(animateShield ? 1.05 : 0.95)
                        .animation(
                            .easeInOut(duration: 2)
                            .repeatForever(autoreverses: true)
                            .delay(Double(ring) * 0.2),
                            value: animateShield
                        )
                }
                
                // Shield icon container
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [ThemeColors.primary.opacity(0.2), ThemeColors.primary.opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 45))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [ThemeColors.primary, ThemeColors.secondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
            .onAppear {
                animateShield = true
                withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
                    showContent = true
                }
            }
            
            Text(L10n.shared.youreInControl)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                .opacity(showContent ? 1 : 0)
            
            VStack(spacing: AppSpacing.sm) {
                Text(L10n.shared.allDataStaysOnDevice)
                Text(L10n.shared.noTrackingNoPressure)
                Text(L10n.shared.useItWhenYouNeedIt)
            }
            .font(.system(size: 16))
            .foregroundColor(colorScheme == .dark ? AppColors.textSecondaryDark : AppColors.textSecondary)
            .multilineTextAlignment(.center)
            .opacity(showContent ? 1 : 0)
            .offset(y: showContent ? 0 : 15)
            
            Spacer()
            
            VStack(spacing: AppSpacing.md) {
                Button("Start CalmStack") {
                    onComplete()
                }
                .buttonStyle(OnboardingButtonStyle())
                
                Button("Privacy Policy") {
                    if let url = URL(string: "https://ekrem82.github.io/calmstack-privacy/privacy_policy.html") {
                        UIApplication.shared.open(url)
                    }
                }
                .font(.system(size: 13))
                .foregroundColor(colorScheme == .dark ? AppColors.textSecondaryDark : AppColors.textSecondary)
            }
            .padding(.horizontal, AppSpacing.xl)
            .opacity(showContent ? 1 : 0)
            
            Spacer()
        }
        .padding()
    }
}
