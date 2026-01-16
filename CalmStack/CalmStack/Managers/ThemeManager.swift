//
//  ThemeManager.swift
//  CalmStack
//
//  Theme management with multiple visual themes including premium ones
//

import SwiftUI
import Combine

// MARK: - Theme Definition
struct AppTheme: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let isPremium: Bool
    
    // Colors stored as hex strings for Codable
    let primaryHex: String
    let secondaryHex: String
    let backgroundHex: String
    let backgroundDarkHex: String
    let accentHex: String
    let textHex: String
    let textDarkHex: String
    
    // Computed colors
    var primaryColor: Color { Color(hex: primaryHex) }
    var secondaryColor: Color { Color(hex: secondaryHex) }
    var backgroundColor: Color { Color(hex: backgroundHex) }
    var backgroundDarkColor: Color { Color(hex: backgroundDarkHex) }
    var accentColor: Color { Color(hex: accentHex) }
    var textColor: Color { Color(hex: textHex) }
    var textDarkColor: Color { Color(hex: textDarkHex) }
    
    static func == (lhs: AppTheme, rhs: AppTheme) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Predefined Themes
extension AppTheme {
    static let defaultTheme = AppTheme(
        id: "default",
        name: "Default",
        isPremium: false,
        primaryHex: "6366F1",
        secondaryHex: "8B5CF6",
        backgroundHex: "F8FAFC",
        backgroundDarkHex: "0F172A",
        accentHex: "10B981",
        textHex: "1E293B",
        textDarkHex: "F1F5F9"
    )
    
    static let night = AppTheme(
        id: "night",
        name: "Night Mode",
        isPremium: false,
        primaryHex: "3B82F6",
        secondaryHex: "1D4ED8",
        backgroundHex: "1E293B",
        backgroundDarkHex: "0F172A",
        accentHex: "60A5FA",
        textHex: "E2E8F0",
        textDarkHex: "F1F5F9"
    )
    
    static let sunset = AppTheme(
        id: "sunset",
        name: "Sunset",
        isPremium: false,
        primaryHex: "F97316",
        secondaryHex: "EA580C",
        backgroundHex: "FFF7ED",
        backgroundDarkHex: "431407",
        accentHex: "FB923C",
        textHex: "7C2D12",
        textDarkHex: "FED7AA"
    )
    
    static let neon = AppTheme(
        id: "neon",
        name: "Neon",
        isPremium: true,
        primaryHex: "06B6D4",
        secondaryHex: "22D3EE",
        backgroundHex: "0A0A0A",
        backgroundDarkHex: "000000",
        accentHex: "E879F9",
        textHex: "22D3EE",
        textDarkHex: "F0FDFA"
    )
    
    static let pastel = AppTheme(
        id: "pastel",
        name: "Pastel Dream",
        isPremium: true,
        primaryHex: "F9A8D4",
        secondaryHex: "C4B5FD",
        backgroundHex: "FDF4FF",
        backgroundDarkHex: "3B0764",
        accentHex: "A5F3FC",
        textHex: "6B21A8",
        textDarkHex: "E9D5FF"
    )
    
    static let ocean = AppTheme(
        id: "ocean",
        name: "Ocean Breeze",
        isPremium: true,
        primaryHex: "0EA5E9",
        secondaryHex: "0284C7",
        backgroundHex: "F0F9FF",
        backgroundDarkHex: "0C4A6E",
        accentHex: "38BDF8",
        textHex: "075985",
        textDarkHex: "BAE6FD"
    )
    
    static let forest = AppTheme(
        id: "forest",
        name: "Forest",
        isPremium: true,
        primaryHex: "22C55E",
        secondaryHex: "16A34A",
        backgroundHex: "F0FDF4",
        backgroundDarkHex: "14532D",
        accentHex: "4ADE80",
        textHex: "166534",
        textDarkHex: "BBF7D0"
    )
    
    static let allThemes: [AppTheme] = [
        .defaultTheme, .night, .sunset, .neon, .pastel, .ocean, .forest
    ]
    
    static let freeThemes: [AppTheme] = [
        .defaultTheme, .night, .sunset
    ]
    
    static let premiumThemes: [AppTheme] = [
        .neon, .pastel, .ocean, .forest
    ]
}

// MARK: - Theme Manager
@MainActor
class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @Published var currentTheme: AppTheme {
        didSet {
            UserDefaults.standard.set(currentTheme.id, forKey: "selectedTheme")
        }
    }
    
    @Published var purchasedThemeIds: Set<String> {
        didSet {
            if let data = try? JSONEncoder().encode(Array(purchasedThemeIds)) {
                UserDefaults.standard.set(data, forKey: "purchasedThemes")
            }
        }
    }
    
    @Published var animatedBackgroundEnabled: Bool {
        didSet {
            UserDefaults.standard.set(animatedBackgroundEnabled, forKey: "animatedBackground")
        }
    }
    
    @Published var selectedBackgroundAnimation: BackgroundAnimation {
        didSet {
            UserDefaults.standard.set(selectedBackgroundAnimation.rawValue, forKey: "backgroundAnimation")
        }
    }
    
    // Computed property for color scheme override (for system integration)
    var colorSchemeOverride: ColorScheme? {
        // Return nil to follow system, or force a specific scheme based on current theme
        switch currentTheme.id {
        case "night", "neon":
            return .dark
        default:
            return nil // Follow system
        }
    }
    
    init() {
        // Load saved theme
        let savedThemeId = UserDefaults.standard.string(forKey: "selectedTheme") ?? "default"
        self.currentTheme = AppTheme.allThemes.first(where: { $0.id == savedThemeId }) ?? .defaultTheme
        
        // Load purchased themes
        if let data = UserDefaults.standard.data(forKey: "purchasedThemes"),
           let ids = try? JSONDecoder().decode([String].self, from: data) {
            self.purchasedThemeIds = Set(ids)
        } else {
            self.purchasedThemeIds = []
        }
        
        self.animatedBackgroundEnabled = UserDefaults.standard.bool(forKey: "animatedBackground")
        
        let animationRaw = UserDefaults.standard.string(forKey: "backgroundAnimation") ?? "none"
        self.selectedBackgroundAnimation = BackgroundAnimation(rawValue: animationRaw) ?? .none
    }
    
    func selectTheme(_ theme: AppTheme) {
        guard !theme.isPremium || isThemeUnlocked(theme) else { return }
        currentTheme = theme
    }
    
    func isThemeUnlocked(_ theme: AppTheme) -> Bool {
        !theme.isPremium || purchasedThemeIds.contains(theme.id) || PremiumManager.shared.isPremium
    }
    
    func purchaseTheme(_ theme: AppTheme) {
        purchasedThemeIds.insert(theme.id)
    }
}

// MARK: - Background Animations
enum BackgroundAnimation: String, CaseIterable {
    case none = "none"
    case rain = "rain"
    case snow = "snow"
    case particles = "particles"
    case stars = "stars"
    
    var displayName: String {
        switch self {
        case .none: return "None"
        case .rain: return "Rain Drops"
        case .snow: return "Snowflakes"
        case .particles: return "Floating Particles"
        case .stars: return "Twinkling Stars"
        }
    }
    
    var icon: String {
        switch self {
        case .none: return "circle.slash"
        case .rain: return "cloud.rain.fill"
        case .snow: return "snowflake"
        case .particles: return "sparkles"
        case .stars: return "star.fill"
        }
    }
}

// MARK: - Premium Animated Background View
struct AnimatedBackgroundView: View {
    let animation: BackgroundAnimation
    
    var body: some View {
        switch animation {
        case .rain:
            PremiumRainView()
        case .snow:
            PremiumSnowView()
        case .particles:
            PremiumParticlesView()
        case .stars:
            PremiumStarsView()
        case .none:
            EmptyView()
        }
    }
}

// MARK: - Premium Rain Animation
struct PremiumRainView: View {
    @State private var drops: [RainDrop] = []
    let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                for drop in drops {
                    let rect = CGRect(x: drop.x, y: drop.y, width: 1.5, height: drop.length)
                    context.fill(
                        Path(roundedRect: rect, cornerRadius: 1),
                        with: .linearGradient(
                            Gradient(colors: [
                                Color.cyan.opacity(0.6),
                                Color.blue.opacity(0.3),
                                Color.clear
                            ]),
                            startPoint: CGPoint(x: 0, y: 0),
                            endPoint: CGPoint(x: 0, y: drop.length)
                        )
                    )
                }
            }
            .onAppear {
                initializeDrops(in: geo.size)
            }
            .onReceive(timer) { _ in
                updateDrops(in: geo.size)
            }
        }
    }
    
    private func initializeDrops(in size: CGSize) {
        drops = (0..<100).map { _ in
            RainDrop(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: -size.height...size.height),
                speed: CGFloat.random(in: 15...25),
                length: CGFloat.random(in: 20...40)
            )
        }
    }
    
    private func updateDrops(in size: CGSize) {
        for i in drops.indices {
            drops[i].y += drops[i].speed
            if drops[i].y > size.height + 50 {
                drops[i].y = -50
                drops[i].x = CGFloat.random(in: 0...size.width)
            }
        }
    }
}

struct RainDrop: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var speed: CGFloat
    var length: CGFloat
}

// MARK: - Premium Snow Animation
struct PremiumSnowView: View {
    @State private var flakes: [Snowflake] = []
    let timer = Timer.publish(every: 0.03, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                for flake in flakes {
                    let center = CGPoint(x: flake.x, y: flake.y)
                    let gradient = RadialGradient(
                        colors: [.white.opacity(flake.opacity), .white.opacity(0.1), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: flake.size
                    )
                    context.fill(
                        Circle().path(in: CGRect(x: center.x - flake.size, y: center.y - flake.size, width: flake.size * 2, height: flake.size * 2)),
                        with: .radialGradient(
                            Gradient(colors: [.white.opacity(flake.opacity), .white.opacity(0.1), .clear]),
                            center: center,
                            startRadius: 0,
                            endRadius: flake.size
                        )
                    )
                }
            }
            .blur(radius: 0.5)
            .onAppear {
                initializeFlakes(in: geo.size)
            }
            .onReceive(timer) { _ in
                updateFlakes(in: geo.size)
            }
        }
    }
    
    private func initializeFlakes(in size: CGSize) {
        flakes = (0..<80).map { _ in
            Snowflake(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: CGFloat.random(in: 2...6),
                speed: CGFloat.random(in: 1...3),
                wobbleSpeed: Double.random(in: 0.5...2),
                wobbleAmount: CGFloat.random(in: 10...30),
                phase: Double.random(in: 0...(.pi * 2)),
                opacity: Double.random(in: 0.4...0.9)
            )
        }
    }
    
    private func updateFlakes(in size: CGSize) {
        let time = Date().timeIntervalSinceReferenceDate
        for i in flakes.indices {
            flakes[i].y += flakes[i].speed
            flakes[i].x += sin(time * flakes[i].wobbleSpeed + flakes[i].phase) * 0.5
            
            if flakes[i].y > size.height + 20 {
                flakes[i].y = -20
                flakes[i].x = CGFloat.random(in: 0...size.width)
            }
            if flakes[i].x < -10 { flakes[i].x = size.width + 10 }
            if flakes[i].x > size.width + 10 { flakes[i].x = -10 }
        }
    }
}

struct Snowflake: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var speed: CGFloat
    var wobbleSpeed: Double
    var wobbleAmount: CGFloat
    var phase: Double
    var opacity: Double
}

// MARK: - Premium Particles Animation
struct PremiumParticlesView: View {
    @State private var particles: [FloatingParticle] = []
    let timer = Timer.publish(every: 0.03, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                for particle in particles {
                    let center = CGPoint(x: particle.x, y: particle.y)
                    context.fill(
                        Circle().path(in: CGRect(
                            x: center.x - particle.size,
                            y: center.y - particle.size,
                            width: particle.size * 2,
                            height: particle.size * 2
                        )),
                        with: .radialGradient(
                            Gradient(colors: [
                                particle.color.opacity(particle.opacity),
                                particle.color.opacity(0.2),
                                .clear
                            ]),
                            center: center,
                            startRadius: 0,
                            endRadius: particle.size
                        )
                    )
                }
            }
            .blur(radius: 1)
            .onAppear {
                initializeParticles(in: geo.size)
            }
            .onReceive(timer) { _ in
                updateParticles(in: geo.size)
            }
        }
    }
    
    private func initializeParticles(in size: CGSize) {
        let colors: [Color] = [.cyan, .purple, .pink, .blue, .indigo]
        particles = (0..<60).map { _ in
            FloatingParticle(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: CGFloat.random(in: 3...10),
                speedX: CGFloat.random(in: -0.5...0.5),
                speedY: CGFloat.random(in: -1...(-0.3)),
                opacity: Double.random(in: 0.3...0.8),
                color: colors.randomElement() ?? .cyan
            )
        }
    }
    
    private func updateParticles(in size: CGSize) {
        for i in particles.indices {
            particles[i].x += particles[i].speedX
            particles[i].y += particles[i].speedY
            
            if particles[i].y < -20 {
                particles[i].y = size.height + 20
                particles[i].x = CGFloat.random(in: 0...size.width)
            }
            if particles[i].x < -10 { particles[i].x = size.width + 10 }
            if particles[i].x > size.width + 10 { particles[i].x = -10 }
        }
    }
}

struct FloatingParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var speedX: CGFloat
    var speedY: CGFloat
    var opacity: Double
    var color: Color
}

// MARK: - Premium Stars Animation
struct PremiumStarsView: View {
    @State private var stars: [Star] = []
    let timer = Timer.publish(every: 0.04, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background ambient glow layer
                Canvas { context, size in
                    for star in stars.prefix(30) {
                        let center = CGPoint(x: star.x, y: star.y)
                        // Large ambient glow
                        context.fill(
                            Circle().path(in: CGRect(
                                x: center.x - star.size * 8,
                                y: center.y - star.size * 8,
                                width: star.size * 16,
                                height: star.size * 16
                            )),
                            with: .radialGradient(
                                Gradient(colors: [
                                    star.color.opacity(star.opacity * 0.15),
                                    star.color.opacity(star.opacity * 0.05),
                                    .clear
                                ]),
                                center: center,
                                startRadius: 0,
                                endRadius: star.size * 8
                            )
                        )
                    }
                }
                .blur(radius: 8)
                
                // Main stars layer
                Canvas { context, size in
                    for star in stars {
                        let center = CGPoint(x: star.x, y: star.y)
                        
                        // Outer glow
                        context.fill(
                            Circle().path(in: CGRect(
                                x: center.x - star.size * 4,
                                y: center.y - star.size * 4,
                                width: star.size * 8,
                                height: star.size * 8
                            )),
                            with: .radialGradient(
                                Gradient(colors: [
                                    star.color.opacity(star.opacity * 0.5),
                                    star.color.opacity(star.opacity * 0.2),
                                    .clear
                                ]),
                                center: center,
                                startRadius: 0,
                                endRadius: star.size * 4
                            )
                        )
                        
                        // Middle glow
                        context.fill(
                            Circle().path(in: CGRect(
                                x: center.x - star.size * 2,
                                y: center.y - star.size * 2,
                                width: star.size * 4,
                                height: star.size * 4
                            )),
                            with: .radialGradient(
                                Gradient(colors: [
                                    .white.opacity(star.opacity * 0.8),
                                    star.color.opacity(star.opacity * 0.6),
                                    .clear
                                ]),
                                center: center,
                                startRadius: 0,
                                endRadius: star.size * 2
                            )
                        )
                        
                        // Bright core
                        context.fill(
                            Circle().path(in: CGRect(
                                x: center.x - star.size,
                                y: center.y - star.size,
                                width: star.size * 2,
                                height: star.size * 2
                            )),
                            with: .radialGradient(
                                Gradient(colors: [
                                    .white.opacity(star.opacity),
                                    star.color.opacity(star.opacity * 0.9),
                                    .clear
                                ]),
                                center: center,
                                startRadius: 0,
                                endRadius: star.size
                            )
                        )
                    }
                }
            }
            .onAppear {
                initializeStars(in: geo.size)
            }
            .onReceive(timer) { _ in
                updateStars(in: geo.size)
            }
        }
    }
    
    private func initializeStars(in size: CGSize) {
        let colors: [Color] = [.yellow, .white, .cyan, .orange, Color(red: 1, green: 0.9, blue: 0.7)]
        stars = (0..<120).map { i in
            // Some big stars, mostly small
            let isLarge = i < 15
            let isMedium = i >= 15 && i < 40
            let baseSize: CGFloat = isLarge ? CGFloat.random(in: 5...8) : (isMedium ? CGFloat.random(in: 3...5) : CGFloat.random(in: 1.5...3))
            
            return Star(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: baseSize,
                opacity: Double.random(in: 0.3...1.0),
                targetOpacity: Double.random(in: 0.2...1.0),
                twinkleSpeed: Double.random(in: 0.02...0.08),
                color: colors.randomElement() ?? .white,
                driftX: CGFloat.random(in: -0.1...0.1),
                driftY: CGFloat.random(in: -0.05...0.05)
            )
        }
    }
    
    private func updateStars(in size: CGSize) {
        for i in stars.indices {
            // Twinkle effect
            if abs(stars[i].opacity - stars[i].targetOpacity) < 0.02 {
                stars[i].targetOpacity = Double.random(in: 0.2...1.0)
            }
            
            if stars[i].opacity < stars[i].targetOpacity {
                stars[i].opacity += stars[i].twinkleSpeed
            } else {
                stars[i].opacity -= stars[i].twinkleSpeed
            }
            stars[i].opacity = max(0.15, min(1.0, stars[i].opacity))
            
            // Slow drift
            stars[i].x += stars[i].driftX
            stars[i].y += stars[i].driftY
            
            // Wrap around screen
            if stars[i].x < -20 { stars[i].x = size.width + 20 }
            if stars[i].x > size.width + 20 { stars[i].x = -20 }
            if stars[i].y < -20 { stars[i].y = size.height + 20 }
            if stars[i].y > size.height + 20 { stars[i].y = -20 }
        }
    }
}

struct Star: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
    var targetOpacity: Double
    var twinkleSpeed: Double
    var color: Color
    var driftX: CGFloat = 0
    var driftY: CGFloat = 0
}

// MARK: - Theme Picker View
struct ThemePickerView: View {
    @ObservedObject var themeManager: ThemeManager
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Free Themes
                themeSection(title: "Free Themes", themes: AppTheme.freeThemes)
                
                // Premium Themes
                themeSection(title: "Premium Themes", themes: AppTheme.premiumThemes)
                
                // Background Animation Picker
                animationSection
            }
            .padding()
        }
        .background(colorScheme == .dark ? Color.black : Color(.systemGroupedBackground))
        .navigationTitle("Themes")
        .navigationBarTitleDisplayMode(.large)
    }
    
    private func themeSection(title: String, themes: [AppTheme]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            
            ForEach(themes) { theme in
                ThemeCardView(
                    theme: theme,
                    isSelected: themeManager.currentTheme.id == theme.id,
                    isUnlocked: themeManager.isThemeUnlocked(theme)
                ) {
                    themeManager.selectTheme(theme)
                }
            }
        }
    }
    
    private var animationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Background Animation")
                .font(.headline)
            
            Toggle("Enable Animation", isOn: $themeManager.animatedBackgroundEnabled)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.white)
                )
            
            if themeManager.animatedBackgroundEnabled {
                ForEach(BackgroundAnimation.allCases, id: \.self) { anim in
                    HStack {
                        Image(systemName: anim.icon)
                            .foregroundColor(.blue)
                            .frame(width: 30)
                        
                        Text(anim.displayName)
                        
                        Spacer()
                        
                        if themeManager.selectedBackgroundAnimation == anim {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.white)
                    )
                    .onTapGesture {
                        themeManager.selectedBackgroundAnimation = anim
                    }
                }
            }
        }
    }
}

struct ThemeCardView: View {
    let theme: AppTheme
    let isSelected: Bool
    let isUnlocked: Bool
    let onSelect: () -> Void
    @Environment(\.colorScheme) var colorScheme
    
    var themeDescription: String {
        switch theme.id {
        case "default": return L10n.shared.currentLanguage == .turkish ? "Klasik mor ve yeşil" : "Classic purple and green"
        case "night": return L10n.shared.currentLanguage == .turkish ? "Koyu mavi tonları" : "Deep blue tones"
        case "sunset": return L10n.shared.currentLanguage == .turkish ? "Sıcak turuncu tonlar" : "Warm orange tones"
        case "neon": return L10n.shared.currentLanguage == .turkish ? "Parlak neon efekti" : "Bright neon effect"
        case "pastel": return L10n.shared.currentLanguage == .turkish ? "Yumuşak pastel renkler" : "Soft pastel colors"
        case "ocean": return L10n.shared.currentLanguage == .turkish ? "Okyanus mavisi" : "Ocean blue theme"
        case "forest": return L10n.shared.currentLanguage == .turkish ? "Doğal yeşil tonlar" : "Natural green shades"
        default: return ""
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Theme preview mini-card
            ZStack {
                // Background gradient preview
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [theme.primaryColor, theme.secondaryColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 60)
                
                // Accent color dots
                HStack(spacing: 12) {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .fill(i == 0 ? theme.accentColor : (i == 1 ? theme.primaryColor : theme.secondaryColor))
                            .frame(width: 24, height: 24)
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.5), lineWidth: 1)
                            )
                    }
                }
                
                // Premium badge
                if theme.isPremium {
                    VStack {
                        HStack {
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 10))
                                Text("PRO")
                                    .font(.system(size: 10, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                LinearGradient(
                                    colors: [.orange, .yellow],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(8)
                            .padding(8)
                        }
                        Spacer()
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            // Theme info
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(theme.name)
                            .font(.headline)
                        
                        if !isUnlocked && theme.isPremium {
                            Image(systemName: "lock.fill")
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                    }
                    
                    Text(themeDescription)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.green)
                } else if isUnlocked {
                    Button(L10n.shared.currentLanguage == .turkish ? "Seç" : "Select") {
                        onSelect()
                    }
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(theme.primaryColor)
                    .cornerRadius(20)
                } else {
                    HStack(spacing: 4) {
                        Image(systemName: "crown.fill")
                            .font(.caption)
                        Text(L10n.shared.currentLanguage == .turkish ? "Premium" : "Premium")
                            .font(.caption.bold())
                    }
                    .foregroundColor(.orange)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange.opacity(0.15))
                    .cornerRadius(12)
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isSelected ? Color.green : Color.clear, lineWidth: 2)
                )
                .shadow(color: isSelected ? .green.opacity(0.3) : .black.opacity(0.05), radius: isSelected ? 8 : 4, y: 2)
        )
    }
}


// Note: Color.init(hex:) extension is defined in AppColors.swift

