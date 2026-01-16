//
//  DashboardView.swift
//  CalmStack
//
//  Main dashboard with mode selection, stats, and features
//

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var adManager: AdManager
    @EnvironmentObject var livesManager: LivesManager
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var profileManager: UserProfileManager
    @Environment(\.colorScheme) var colorScheme
    
    @ObservedObject private var challengeManager = ChallengeManager.shared
    @StateObject private var achievementManager = AchievementManager()
    @StateObject private var boostManager = ScoreBoostManager()
    @StateObject private var reportManager = ReportManager()
    
    @State private var showingAchievements = false
    @State private var showingWeeklyReport = false
    @State private var showingProfileSetup = false
    @State private var navigateToCalmMode = false
    @State private var showingDailyBonus = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.lg) {
                    // Lives display at top
                    HStack {
                        LivesDisplayView(livesManager: livesManager)
                        Spacer()
                    }
                    .padding(.top, AppSpacing.sm)
                    
                    // Header with greeting and daily progress
                    headerSection
                    
                    // Hidden NavigationLink for programmatic navigation
                    NavigationLink(destination: CalmModeView(), isActive: $navigateToCalmMode) {
                        EmptyView()
                    }
                    .opacity(0)
                    .frame(height: 0)
                    
                    SessionRecommendationCard(
                        recommendation: profileManager.dailyRecommendation
                    ) {
                        navigateToCalmMode = true
                    }
                    .padding(.horizontal, AppSpacing.md)
                    
                    // Motivational quote
                    MotivationalQuoteView()
                        .padding(.horizontal, AppSpacing.md)
                    
                    // 2x Boost Card - only for non-premium users
                    if !PremiumManager.shared.isPremium {
                        ScoreBoostCard(boostManager: boostManager)
                            .padding(.horizontal, AppSpacing.md)
                    }
                    // Daily Challenges
                    DailyChallengesView(challengeManager: challengeManager)
                        .padding(.horizontal, AppSpacing.md)
                    
                    // Mode selection
                    modeSelectionSection
                    
                    // Quick stats
                    statsSection
                    
                    // Achievements preview
                    achievementsPreview
                    
                    // Recent activity
                    if !appState.sessionHistory.isEmpty {
                        recentActivitySection
                    }
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.bottom, AppSpacing.xxl)
            }
            .background(backgroundColor)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 6) {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 20))
                            .foregroundColor(themePrimaryColor)
                        Text("CS")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(textColor)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: AppSpacing.sm) {
                        Button(action: { showingWeeklyReport = true }) {
                            Image(systemName: "chart.bar.fill")
                                .foregroundColor(themePrimaryColor)
                        }
                        
                        NavigationLink(destination: SettingsView(themeManager: themeManager)) {
                            Image(systemName: "gearshape")
                                .foregroundColor(AppColors.textSecondary)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAchievements) {
                NavigationStack {
                    AchievementsView(achievementManager: achievementManager)
                        .navigationBarItems(trailing: Button("Done") { showingAchievements = false })
                }
            }
            .sheet(isPresented: $showingWeeklyReport) {
                NavigationStack {
                    if let report = reportManager.currentWeekReport {
                        WeeklyReportView(report: report)
                            .navigationBarItems(trailing: Button("Done") { showingWeeklyReport = false })
                    } else {
                        VStack {
                            Text(L10n.shared.noDataYet)
                                .font(AppTypography.headline)
                            Text(L10n.shared.completeSomeSessions)
                                .font(AppTypography.subheadline)
                                .foregroundColor(AppColors.textSecondary)
                        }
                    }
                }
            }
            .onAppear {
                reportManager.generateReport(from: appState.sessionHistory)
                // Check for daily bonus
                if livesManager.canClaimDailyBonus {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        showingDailyBonus = true
                    }
                }
            }
            .alert("🎁 \(L10n.shared.dailyChallenges)!", isPresented: $showingDailyBonus) {
                Button("+2 ❤️") {
                    _ = livesManager.claimDailyBonus()
                }
            } message: {
                Text(L10n.shared.dailyChallenges)
            }
            .sheet(isPresented: $showingProfileSetup) {
                ProfileSetupView(profileManager: profileManager, isPresented: $showingProfileSetup)
            }
            .environmentObject(challengeManager)
            .environmentObject(achievementManager)
            .environmentObject(boostManager)
        }
        .overlay {
            // Achievement unlock toast
            if let achievement = achievementManager.recentlyUnlocked {
                VStack {
                    AchievementUnlockToast(achievement: achievement)
                        .padding(.horizontal, AppSpacing.lg)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    Spacer()
                }
                .animation(.spring(), value: achievementManager.recentlyUnlocked != nil)
            }
        }
    }
    
    // MARK: - Header
    private var headerSection: some View {
        HStack {
            // Avatar (tappable for profile)
            Button(action: { showingProfileSetup = true }) {
                Text(profileManager.selectedAvatar)
                    .font(.system(size: 36))
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(ThemeColors.primary.opacity(0.15))
                    )
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(profileManager.greeting)
                    .font(AppTypography.title3)
                    .foregroundColor(textColor)
                
                Text(L10n.shared.readyForSession)
                    .font(AppTypography.subheadline)
                    .foregroundColor(AppColors.textSecondary)
            }
            
            Spacer()
            
            // Premium Streak badge
            HStack(spacing: 6) {
                Text("🔥")
                    .font(.system(size: 18))
                
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(appState.currentStreak)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(L10n.shared.dayStreak)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.85))
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                LinearGradient(
                    colors: [AppColors.streak, AppColors.streakGlow],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(AppRadius.medium)
            .shadow(color: AppColors.streak.opacity(0.4), radius: 8, y: 3)
        }
        .padding(.top, AppSpacing.md)
    }
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        // Night: 22:00 - 04:59
        if hour >= 22 || hour < 5 { return L10n.shared.goodNight }
        // Morning: 05:00 - 11:59
        if hour < 12 { return L10n.shared.goodMorning }
        // Afternoon: 12:00 - 16:59
        if hour < 17 { return L10n.shared.goodAfternoon }
        // Evening: 17:00 - 21:59
        return L10n.shared.goodEvening
    }
    
    // MARK: - Mode Selection
    private var modeSelectionSection: some View {
        VStack(spacing: AppSpacing.md) {
            NavigationLink(destination: CalmModeView()) {
                ModeSelectorCard(
                    icon: "leaf.fill",
                    title: L10n.shared.calmMode,
                    subtitle: L10n.shared.mentalReset,
                    color: AppColors.calmMode,
                    colorScheme: colorScheme
                )
            }
            .buttonStyle(.plain)
            
            NavigationLink(destination: GameModeView()) {
                ModeSelectorCard(
                    icon: "bolt.fill",
                    title: L10n.shared.gameMode,
                    subtitle: L10n.shared.focusChallenges,
                    color: AppColors.gameMode,
                    colorScheme: colorScheme
                )
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Stats
    private var statsSection: some View {
        HStack(spacing: AppSpacing.md) {
            StatCard(
                title: L10n.shared.today,
                value: "\(appState.todaysSessions)",
                subtitle: L10n.shared.sessions,
                colorScheme: colorScheme
            )
            
            StatCard(
                title: L10n.shared.thisWeek,
                value: "\(appState.thisWeekMinutes)",
                subtitle: L10n.shared.minutes,
                colorScheme: colorScheme
            )
        }
    }
    
    // MARK: - Achievements Preview
    private var achievementsPreview: some View {
        Button(action: { showingAchievements = true }) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.shared.achievements)
                        .font(AppTypography.headline)
                        .foregroundColor(textColor)
                    
                    Text("\(achievementManager.unlockedCount)/\(achievementManager.totalCount) \(L10n.shared.unlocked)")
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Spacer()
                
                // Show recent badges
                HStack(spacing: -8) {
                    ForEach(achievementManager.achievements.filter { $0.isUnlocked }.prefix(3)) { achievement in
                        ZStack {
                            Circle()
                                .fill(achievement.tier.color)
                                .frame(width: 32, height: 32)
                            
                            Image(systemName: achievement.icon)
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                        }
                    }
                }
                
                Image(systemName: "chevron.right")
                    .foregroundColor(AppColors.textSecondary)
            }
            .padding(AppSpacing.md)
            .background(cardBackground)
            .cornerRadius(AppRadius.large)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Recent Activity
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text(L10n.shared.recentActivity)
                .font(AppTypography.headline)
                .foregroundColor(textColor)
            
            ForEach(appState.sessionHistory.prefix(3)) { session in
                RecentSessionRow(session: session, colorScheme: colorScheme)
            }
        }
        .padding(AppSpacing.md)
        .background(cardBackground)
        .cornerRadius(AppRadius.large)
    }
    
    // MARK: - Colors (Theme-aware)
    private var backgroundColor: Color {
        colorScheme == .dark ? themeManager.currentTheme.backgroundDarkColor : themeManager.currentTheme.backgroundColor
    }
    
    private var textColor: Color {
        colorScheme == .dark ? themeManager.currentTheme.textDarkColor : themeManager.currentTheme.textColor
    }
    
    private var cardBackground: Color {
        colorScheme == .dark ? themeManager.currentTheme.backgroundDarkColor.opacity(0.8) : themeManager.currentTheme.backgroundColor.opacity(0.8)
    }
    
    private var themeAccentColor: Color {
        themeManager.currentTheme.accentColor
    }
    
    private var themePrimaryColor: Color {
        themeManager.currentTheme.primaryColor
    }
}

// MARK: - Mode Selector Card
struct ModeSelectorCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let colorScheme: ColorScheme
    
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: AppSpacing.md) {
            // Gradient icon background
            ZStack {
                RoundedRectangle(cornerRadius: AppRadius.medium)
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.2), color.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                
                Image(systemName: icon)
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [color, color.opacity(0.7)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(AppColors.textSecondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color.opacity(0.7))
        }
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.large)
                .fill(colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.large)
                .stroke(color.opacity(colorScheme == .dark ? 0.15 : 0.08), lineWidth: 1)
        )
        .shadow(color: color.opacity(colorScheme == .dark ? 0.2 : 0.12), radius: 16, y: 6)
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(AppTypography.caption)
                .foregroundColor(AppColors.textSecondary)
            
            Text(value)
                .font(AppTypography.score)
                .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
            
            Text(subtitle)
                .font(AppTypography.caption)
                .foregroundColor(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.md)
        .background(colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface)
        .cornerRadius(AppRadius.large)
        .shadow(color: .black.opacity(colorScheme == .dark ? 0.3 : 0.06), radius: 8, y: 2)
    }
}

// MARK: - Recent Session Row
struct RecentSessionRow: View {
    let session: SessionResult
    let colorScheme: ColorScheme
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.shared.localizedExerciseType(session.exerciseType))
                    .font(AppTypography.subheadline)
                    .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                
                Text(session.date, style: .relative)
                    .font(AppTypography.caption)
                    .foregroundColor(AppColors.textSecondary)
            }
            
            Spacer()
            
            Text("\(session.score)")
                .font(AppTypography.headline)
                .foregroundColor(ThemeColors.primary)
        }
        .padding(.vertical, AppSpacing.xs)
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var adManager: AdManager
    @ObservedObject var themeManager: ThemeManager
    @ObservedObject var premiumManager = PremiumManager.shared
    @State private var selectedLanguage: AppLanguage = L10n.shared.currentLanguage
    @State private var showingPremium = false
    
    var body: some View {
        List {
            // Premium section - show upgrade option OR current subscription status
            if !premiumManager.isPremium {
                Section {
                    Button(action: { showingPremium = true }) {
                        HStack {
                            Image(systemName: "crown.fill")
                                .font(.title2)
                                .foregroundStyle(LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(L10n.shared.premiumTitle)
                                    .font(AppTypography.headline)
                                    .foregroundColor(.primary)
                                Text(L10n.shared.premiumSubtitle)
                                    .font(AppTypography.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                }
            } else {
                // Show current subscription status for premium users
                Section {
                    HStack {
                        Image(systemName: "crown.fill")
                            .font(.title2)
                            .foregroundStyle(LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom))
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.shared.currentLanguage == .turkish ? "Premium Aktif" : "Premium Active")
                                .font(AppTypography.headline)
                                .foregroundColor(.primary)
                            Text(L10n.shared.currentLanguage == .turkish ? "Tüm özelliklerin kilidi açıldı" : "All features unlocked")
                                .font(AppTypography.caption)
                                .foregroundColor(.green)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.title2)
                    }
                    .padding(.vertical, 8)
                    
                    Button(action: { showingPremium = true }) {
                        HStack {
                            Text(L10n.shared.currentLanguage == .turkish ? "Aboneliği Yönet" : "Manage Subscription")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            Section(L10n.shared.appearance) {
                NavigationLink(destination: ThemePickerView(themeManager: themeManager)) {
                    HStack {
                        Image(systemName: "paintbrush")
                            .foregroundColor(ThemeColors.primary)
                        Text(L10n.shared.themes)
                    }
                }
                
                NavigationLink(destination: LanguageSelectionView(language: $selectedLanguage)) {
                    HStack {
                        Image(systemName: "globe")
                            .foregroundColor(ThemeColors.primary)
                        Text(L10n.shared.language)
                        Spacer()
                        Text(selectedLanguage.displayName)
                            .foregroundColor(.secondary)
                    }
                }
                
                NavigationLink(destination: NotificationSettingsView(notificationManager: NotificationManager.shared)) {
                    HStack {
                        Image(systemName: "bell.fill")
                            .foregroundColor(ThemeColors.primary)
                        Text(L10n.shared.currentLanguage == .turkish ? "Bildirimler" : "Notifications")
                    }
                }
            }
            
            // New Features Section
            Section(L10n.shared.currentLanguage == .turkish ? "Özellikler" : "Features") {
                NavigationLink(destination: StatisticsView(statsManager: StatisticsManager.shared)) {
                    HStack {
                        Image(systemName: "chart.bar.fill")
                            .foregroundColor(.purple)
                        Text(L10n.shared.currentLanguage == .turkish ? "İstatistikler" : "Statistics")
                    }
                }
                
                NavigationLink(destination: DailyTasksView(tasksManager: DailyTasksManager.shared)) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text(L10n.shared.currentLanguage == .turkish ? "Günlük Görevler" : "Daily Tasks")
                    }
                }
                
                NavigationLink(destination: DifficultyPickerView(difficultyManager: DifficultyManager.shared)) {
                    HStack {
                        Image(systemName: "speedometer")
                            .foregroundColor(.orange)
                        Text(L10n.shared.currentLanguage == .turkish ? "Zorluk Seviyesi" : "Difficulty")
                    }
                }
            }
            
            // Game Center Section
            Section("Game Center") {
                GameCenterSettingsView(gameCenterManager: GameCenterManager.shared)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }
            
            Section(L10n.shared.preferences) {
                Toggle(isOn: Binding(
                    get: { SoundManager.shared.isHapticEnabled },
                    set: { SoundManager.shared.isHapticEnabled = $0 }
                )) {
                    HStack {
                        Image(systemName: "hand.tap")
                            .foregroundColor(ThemeColors.primary)
                        Text(L10n.shared.hapticFeedback)
                    }
                }
                
                Toggle(isOn: Binding(
                    get: { SoundManager.shared.isSoundEnabled },
                    set: { SoundManager.shared.isSoundEnabled = $0 }
                )) {
                    HStack {
                        Image(systemName: "speaker.wave.2")
                            .foregroundColor(ThemeColors.primary)
                        Text(L10n.shared.soundEffects)
                    }
                }
            }
            
            // Apple Health Integration
            Section(L10n.shared.healthKit) {
                HealthKitSettingsView()
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }
            
            Section(L10n.shared.data) {
                Button(L10n.shared.clearSessionHistory) {
                    appState.sessionHistory.removeAll()
                }
                .foregroundColor(.red)
            }
            
            Section(L10n.shared.about) {
                HStack {
                    Text(L10n.shared.version)
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }
                
                Link(L10n.shared.privacyPolicy, destination: URL(string: "https://ekrem82.github.io/calmstack-privacy/privacy_policy.html")!)
                Link(L10n.shared.termsOfService, destination: URL(string: "https://ekrem82.github.io/calmstack-privacy/terms.html")!)
            }
            
            Section(L10n.shared.legal) {
                Text(L10n.shared.legalDisclaimer)
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle(L10n.shared.settings)
        .sheet(isPresented: $showingPremium) {
            PremiumBenefitsView()
        }
    }
}
