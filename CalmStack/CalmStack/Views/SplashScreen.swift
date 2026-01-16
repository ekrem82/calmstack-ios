//
//  SplashScreen.swift
//  CalmStack
//
//  Premium animated splash screen
//

import SwiftUI

struct SplashScreen: View {
    @State private var isAnimating = false
    @State private var showTagline = false
    @State private var ringScale: [CGFloat] = [0.8, 0.8, 0.8]
    @State private var ringOpacity: [Double] = [0, 0, 0]
    
    let onComplete: () -> Void
    
    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.15, blue: 0.25),
                    Color(red: 0.08, green: 0.1, blue: 0.18)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                // Animated logo
                ZStack {
                    // Outer rings
                    ForEach(0..<3, id: \.self) { index in
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        ThemeColors.primary.opacity(0.6 - Double(index) * 0.15),
                                        AppColors.calmMode.opacity(0.4 - Double(index) * 0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                            .frame(width: CGFloat(140 - index * 30), height: CGFloat(140 - index * 30))
                            .scaleEffect(ringScale[index])
                            .opacity(ringOpacity[index])
                    }
                    
                    // Center icon
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [ThemeColors.primary, ThemeColors.secondary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 70, height: 70)
                            .shadow(color: ThemeColors.primary.opacity(0.5), radius: 20)
                        
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 32, weight: .light))
                            .foregroundColor(.white)
                            .scaleEffect(isAnimating ? 1.0 : 0.8)
                    }
                }
                
                // App name
                VStack(spacing: 8) {
                    Text("CalmStack")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .opacity(isAnimating ? 1 : 0)
                        .offset(y: isAnimating ? 0 : 10)
                    
                    // Tagline
                    Text(L10n.shared.tagline)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                        .opacity(showTagline ? 1 : 0)
                        .offset(y: showTagline ? 0 : 5)
                }
                
                Spacer()
                Spacer()
            }
        }
        .onAppear {
            startAnimation()
        }
    }
    
    private func startAnimation() {
        // Animate rings sequentially
        for i in 0..<3 {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(i) * 0.15)) {
                ringScale[i] = 1.0
                ringOpacity[i] = 1.0
            }
        }
        
        // Animate icon and text
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.3)) {
            isAnimating = true
        }
        
        withAnimation(.easeOut(duration: 0.4).delay(0.6)) {
            showTagline = true
        }
        
        // Complete after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            onComplete()
        }
    }
}

// MARK: - Motivational Quotes
struct MotivationalQuoteView: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var currentQuoteIndex = 0
    
    private var quotes: [(String, String)] {
        L10n.shared.motivationalQuotes
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Text(quotes[currentQuoteIndex].1)
                .font(.system(size: 24))
            
            Text(quotes[currentQuoteIndex].0)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : AppColors.textPrimary)
                .lineLimit(1)
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : ThemeColors.primary.opacity(0.08))
        )
        .onAppear {
            currentQuoteIndex = Int.random(in: 0..<quotes.count)
        }
    }
}

// MARK: - Streak Celebration
struct StreakCelebrationView: View {
    let streakDays: Int
    let onDismiss: () -> Void
    
    @State private var showContent = false
    @State private var showConfetti = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
            
            VStack(spacing: 24) {
                // Confetti particles
                if showConfetti {
                    ConfettiView()
                }
                
                // Streak badge
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.orange, .yellow],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 100, height: 100)
                        .shadow(color: .orange.opacity(0.5), radius: 20)
                    
                    VStack(spacing: 2) {
                        Text("\(streakDays)")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                        Text(L10n.shared.days)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(.white)
                }
                .scaleEffect(showContent ? 1 : 0.5)
                .opacity(showContent ? 1 : 0)
                
                Text(L10n.shared.streakMilestone)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .opacity(showContent ? 1 : 0)
                
                Text(L10n.shared.streakConsistentMessage(streakDays))
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .opacity(showContent ? 1 : 0)
                
                Button("Continue") {
                    onDismiss()
                }
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.orange)
                .padding(.horizontal, 40)
                .padding(.vertical, 14)
                .background(Color.white)
                .cornerRadius(14)
                .opacity(showContent ? 1 : 0)
            }
            .padding(32)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.2)) {
                showContent = true
            }
            withAnimation(.easeOut(duration: 0.3).delay(0.4)) {
                showConfetti = true
            }
        }
    }
}

// MARK: - Simple Confetti
struct ConfettiView: View {
    @State private var particles: [(offset: CGSize, rotation: Double, color: Color)] = []
    
    let colors: [Color] = [.orange, .yellow, .pink, .purple, .blue, .green]
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<30, id: \.self) { i in
                    Circle()
                        .fill(colors[i % colors.count])
                        .frame(width: CGFloat.random(in: 6...12))
                        .offset(x: CGFloat.random(in: -geo.size.width/2...geo.size.width/2),
                                y: CGFloat.random(in: -200...geo.size.height))
                        .animation(
                            .easeOut(duration: Double.random(in: 1.5...3))
                            .repeatForever(autoreverses: false),
                            value: particles.count
                        )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            particles = (0..<30).map { _ in
                (CGSize(width: CGFloat.random(in: -100...100), height: CGFloat.random(in: 200...400)),
                 Double.random(in: 0...360),
                 colors.randomElement()!)
            }
        }
    }
}

// MARK: - Premium Card Style
struct PremiumCard<Content: View>: View {
    let content: Content
    @Environment(\.colorScheme) var colorScheme
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface)
                    .shadow(
                        color: colorScheme == .dark ? .black.opacity(0.3) : .black.opacity(0.08),
                        radius: 16,
                        y: 6
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        colorScheme == .dark ? Color.white.opacity(0.05) : Color.clear,
                        lineWidth: 1
                    )
            )
    }
}
