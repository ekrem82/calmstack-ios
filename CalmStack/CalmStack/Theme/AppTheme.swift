//
//  AppTheme.swift
//  CalmStack
//
//  Premium design system with modern aesthetics
//

import SwiftUI

// MARK: - Color Palette
struct AppColors {
    // Primary - Premium Blues with vibrancy
    static let primary = Color(red: 0.36, green: 0.52, blue: 0.85)
    static let primaryLight = Color(red: 0.52, green: 0.68, blue: 0.95)
    static let primaryDark = Color(red: 0.22, green: 0.38, blue: 0.68)
    
    // Premium Gradients
    static let primaryGradient = LinearGradient(
        colors: [primary, primaryLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let premiumGradient = LinearGradient(
        colors: [Color(red: 0.4, green: 0.49, blue: 0.92), Color(red: 0.46, green: 0.29, blue: 0.64)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let goldGradient = LinearGradient(
        colors: [Color(red: 0.96, green: 0.69, blue: 0.1), Color(red: 0.95, green: 0.15, blue: 0.07)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Neutral - Refined backgrounds
    static let background = Color(red: 0.97, green: 0.97, blue: 0.99)
    static let backgroundDark = Color(red: 0.06, green: 0.07, blue: 0.10)
    static let surface = Color(red: 1.0, green: 1.0, blue: 1.0)
    static let surfaceDark = Color(red: 0.11, green: 0.12, blue: 0.15)
    
    // Glass effect
    static let glassLight = Color.white.opacity(0.7)
    static let glassDark = Color.white.opacity(0.08)
    
    // Text - Better contrast
    static let textPrimary = Color(red: 0.12, green: 0.12, blue: 0.18)
    static let textPrimaryDark = Color(red: 0.96, green: 0.96, blue: 0.98)
    static let textSecondary = Color(red: 0.42, green: 0.42, blue: 0.48)
    static let textSecondaryDark = Color(red: 0.62, green: 0.62, blue: 0.68)
    
    // Accent colors - More vibrant
    static let calmMode = Color(red: 0.32, green: 0.72, blue: 0.68)     // Vibrant Teal
    static let gameMode = Color(red: 0.58, green: 0.48, blue: 0.88)     // Rich Purple
    
    // Status - Modern tones
    static let success = Color(red: 0.30, green: 0.75, blue: 0.50)
    static let warning = Color(red: 0.95, green: 0.68, blue: 0.25)
    static let error = Color(red: 0.90, green: 0.32, blue: 0.38)
    
    // Streak/Fire colors
    static let streak = Color(red: 1.0, green: 0.55, blue: 0.25)
    static let streakGlow = Color(red: 1.0, green: 0.40, blue: 0.20)
}

// MARK: - Dynamic Theme Colors (reads from current theme)
@MainActor
struct ThemeColors {
    private static var themeManager: ThemeManager { ThemeManager.shared }
    
    // Primary colors from current theme
    static var primary: Color { themeManager.currentTheme.primaryColor }
    static var secondary: Color { themeManager.currentTheme.secondaryColor }
    static var accent: Color { themeManager.currentTheme.accentColor }
    
    // Background colors from current theme
    static var background: Color { themeManager.currentTheme.backgroundColor }
    static var backgroundDark: Color { themeManager.currentTheme.backgroundDarkColor }
    
    // Text colors from current theme
    static var text: Color { themeManager.currentTheme.textColor }
    static var textDark: Color { themeManager.currentTheme.textDarkColor }
    
    // Helper for dark/light mode
    static func background(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? backgroundDark : background
    }
    
    static func text(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? textDark : text
    }
    
    // Gradient using theme colors
    static var primaryGradient: LinearGradient {
        LinearGradient(
            colors: [primary, secondary],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Typography
struct AppTypography {
    static let largeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
    static let title1 = Font.system(size: 28, weight: .bold, design: .rounded)
    static let title2 = Font.system(size: 22, weight: .semibold, design: .rounded)
    static let title3 = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let headline = Font.system(size: 17, weight: .semibold, design: .rounded)
    static let body = Font.system(size: 17, weight: .regular, design: .default)
    static let callout = Font.system(size: 16, weight: .medium, design: .default)
    static let subheadline = Font.system(size: 15, weight: .regular, design: .default)
    static let footnote = Font.system(size: 13, weight: .regular, design: .default)
    static let caption = Font.system(size: 12, weight: .medium, design: .default)
    
    // Monospaced for scores/timers
    static let score = Font.system(size: 32, weight: .bold, design: .monospaced)
    static let timer = Font.system(size: 48, weight: .light, design: .monospaced)
    static let scoreSmall = Font.system(size: 24, weight: .bold, design: .monospaced)
}

// MARK: - Spacing
struct AppSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner Radius
struct AppRadius {
    static let small: CGFloat = 10
    static let medium: CGFloat = 14
    static let large: CGFloat = 20
    static let xlarge: CGFloat = 28
    static let pill: CGFloat = 50
}

// MARK: - Premium Button Style with Gradient
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) var colorScheme
    var color: Color = AppColors.primary
    var useGradient: Bool = false
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTypography.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                Group {
                    if useGradient {
                        RoundedRectangle(cornerRadius: AppRadius.medium)
                            .fill(AppColors.premiumGradient)
                    } else {
                        RoundedRectangle(cornerRadius: AppRadius.medium)
                            .fill(color)
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.medium)
                    .fill(Color.white.opacity(configuration.isPressed ? 0.2 : 0))
            )
            .shadow(color: color.opacity(colorScheme == .dark ? 0.4 : 0.35), radius: configuration.isPressed ? 4 : 12, y: configuration.isPressed ? 2 : 6)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) var colorScheme
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTypography.headline)
            .foregroundColor(AppColors.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.medium)
                    .fill(colorScheme == .dark ? AppColors.glassDark : AppColors.glassLight)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.medium)
                    .stroke(AppColors.primary.opacity(0.3), lineWidth: 1.5)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Glassmorphism Button
struct GlassButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) var colorScheme
    var tintColor: Color = AppColors.primary
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTypography.headline)
            .foregroundColor(colorScheme == .dark ? .white : tintColor)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.medium)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.medium)
                            .stroke(tintColor.opacity(0.2), lineWidth: 1)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Card Modifier with Premium Shadow
struct CardModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    var elevation: CGFloat = 1.0
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: AppRadius.large)
                    .fill(colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.large)
                    .stroke(
                        colorScheme == .dark ? Color.white.opacity(0.06) : Color.black.opacity(0.04),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: Color.black.opacity(colorScheme == .dark ? 0.4 : 0.08),
                radius: 16 * elevation,
                y: 6 * elevation
            )
    }
}

// MARK: - Glassmorphism Card
struct GlassCard: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: AppRadius.large)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.large)
                    .stroke(Color.white.opacity(colorScheme == .dark ? 0.1 : 0.3), lineWidth: 1)
            )
    }
}

// MARK: - Shimmer Effect
struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    LinearGradient(
                        colors: [
                            .clear,
                            Color.white.opacity(0.3),
                            .clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 2)
                    .offset(x: phase * geometry.size.width * 2 - geometry.size.width)
                }
                .mask(content)
            )
            .onAppear {
                withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

// MARK: - Pulse Animation
struct PulseModifier: ViewModifier {
    @State private var isPulsing = false
    var color: Color = AppColors.primary
    
    func body(content: Content) -> some View {
        content
            .overlay(
                Circle()
                    .stroke(color.opacity(isPulsing ? 0 : 0.6), lineWidth: 4)
                    .scaleEffect(isPulsing ? 1.5 : 1.0)
            )
            .onAppear {
                withAnimation(.easeOut(duration: 1.2).repeatForever(autoreverses: false)) {
                    isPulsing = true
                }
            }
    }
}

// MARK: - Extensions
extension View {
    func cardStyle(elevation: CGFloat = 1.0) -> some View {
        modifier(CardModifier(elevation: elevation))
    }
    
    func glassCard() -> some View {
        modifier(GlassCard())
    }
    
    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }
    
    func pulse(color: Color = AppColors.primary) -> some View {
        modifier(PulseModifier(color: color))
    }
}


