//
//  LivesManager.swift
//  CalmStack
//
//  Lives/Hearts system for freemium engagement
//

import SwiftUI
import Combine
// WidgetKit removed - widget extension not used

// MARK: - Lives Manager
@MainActor
class LivesManager: ObservableObject {
    static let shared = LivesManager()
    
    // MARK: - Configuration
    private let maxLivesBase = 5
    private let regenerationInterval: TimeInterval = 40 * 60 // 40 minutes
    private let maxAdsPerDay = 5
    private let dailyBonusLives = 2
    
    // MARK: - Published Properties
    @Published var currentLives: Int {
        didSet {
            UserDefaults.standard.set(currentLives, forKey: "currentLives")
        }
    }
    
    @Published var bonusCapacity: Int {
        didSet {
            UserDefaults.standard.set(bonusCapacity, forKey: "bonusCapacity")
        }
    }
    
    @Published var lastRegenTime: Date {
        didSet {
            UserDefaults.standard.set(lastRegenTime, forKey: "lastRegenTime")
        }
    }
    
    @Published var adsWatchedToday: Int {
        didSet {
            UserDefaults.standard.set(adsWatchedToday, forKey: "adsWatchedToday")
        }
    }
    
    @Published var lastAdResetDate: Date {
        didSet {
            UserDefaults.standard.set(lastAdResetDate, forKey: "lastAdResetDate")
        }
    }
    
    @Published var lastDailyBonusDate: Date? {
        didSet {
            UserDefaults.standard.set(lastDailyBonusDate, forKey: "lastDailyBonusDate")
        }
    }
    
    // Separate bonus lives with 24h expiry
    @Published var dailyBonusLivesCount: Int {
        didSet {
            UserDefaults.standard.set(dailyBonusLivesCount, forKey: "dailyBonusLivesCount")
        }
    }
    
    @Published var bonusExpiryTime: Date? {
        didSet {
            UserDefaults.standard.set(bonusExpiryTime, forKey: "bonusExpiryTime")
        }
    }
    
    @Published var timeUntilNextLife: TimeInterval = 0
    @Published var timeUntilBonusExpires: TimeInterval = 0
    
    private var regenTimer: Task<Void, Never>?
    
    // MARK: - Computed Properties
    var maxLives: Int {
        maxLivesBase + bonusCapacity
    }
    
    var hasLives: Bool {
        // Premium users have unlimited lives
        if PremiumManager.shared.hasUnlimitedLives {
            return true
        }
        return currentLives > 0 || dailyBonusLivesCount > 0
    }
    
    var totalAvailableLives: Int {
        currentLives + dailyBonusLivesCount
    }
    
    var formattedBonusExpiry: String {
        guard let expiry = bonusExpiryTime, dailyBonusLivesCount > 0 else { return "" }
        let remaining = expiry.timeIntervalSinceNow
        if remaining <= 0 { return "" }
        let hours = Int(remaining) / 3600
        let minutes = (Int(remaining) % 3600) / 60
        if hours > 0 {
            return String(format: "%02d:%02d", hours, minutes)
        }
        return String(format: "%dm", minutes)
    }
    
    var isFull: Bool {
        currentLives >= maxLives
    }
    
    var canWatchAd: Bool {
        adsWatchedToday < maxAdsPerDay
    }
    
    var adsRemaining: Int {
        max(0, maxAdsPerDay - adsWatchedToday)
    }
    
    var canClaimDailyBonus: Bool {
        guard let lastDate = lastDailyBonusDate else { return true }
        return !Calendar.current.isDateInToday(lastDate)
    }
    
    // MARK: - Initialization
    init() {
        // Load saved values
        self.currentLives = UserDefaults.standard.object(forKey: "currentLives") as? Int ?? maxLivesBase
        self.bonusCapacity = UserDefaults.standard.object(forKey: "bonusCapacity") as? Int ?? 0
        self.lastRegenTime = UserDefaults.standard.object(forKey: "lastRegenTime") as? Date ?? Date()
        self.adsWatchedToday = UserDefaults.standard.object(forKey: "adsWatchedToday") as? Int ?? 0
        self.lastAdResetDate = UserDefaults.standard.object(forKey: "lastAdResetDate") as? Date ?? Date()
        self.lastDailyBonusDate = UserDefaults.standard.object(forKey: "lastDailyBonusDate") as? Date
        self.dailyBonusLivesCount = UserDefaults.standard.object(forKey: "dailyBonusLivesCount") as? Int ?? 0
        self.bonusExpiryTime = UserDefaults.standard.object(forKey: "bonusExpiryTime") as? Date
        
        // Reset daily counters if needed
        resetDailyCountersIfNeeded()
        
        // Calculate offline regeneration
        calculateOfflineRegeneration()
        
        // Start regeneration timer
        startRegenTimer()
    }
    
    // MARK: - Public Methods
    
    /// Use one life to play a game
    func useLife() -> Bool {
        // Premium users have unlimited lives - don't consume any
        if PremiumManager.shared.hasUnlimitedLives {
            return true
        }
        
        guard hasLives else { return false }
        
        // Use bonus lives first (they expire)
        if dailyBonusLivesCount > 0 {
            dailyBonusLivesCount -= 1
            if dailyBonusLivesCount == 0 {
                bonusExpiryTime = nil // Clear expiry when no bonus left
            }
        } else {
            currentLives -= 1
            // Start regen timer if was full
            if currentLives == maxLives - 1 {
                lastRegenTime = Date()
            }
        }
        
        SoundManager.shared.playWithHaptic(.buttonTap, haptic: .light)
        syncToWidget()
        return true
    }
    
    /// Add lives (from ad or bonus)
    func addLives(_ count: Int) {
        currentLives = min(currentLives + count, maxLives)
        SoundManager.shared.onSuccess()
        syncToWidget()
    }
    
    /// Add lives with overflow (for daily bonus - ignores max limit temporarily)
    func addBonusLives(_ count: Int) {
        // If at or above max, increase bonus capacity first
        if currentLives >= maxLives {
            bonusCapacity += count
        }
        currentLives += count
        SoundManager.shared.onSuccess()
    }
    
    /// Watch ad to gain a life
    func watchAdForLife(adManager: AdManager, completion: @escaping (Bool) -> Void) {
        guard canWatchAd else {
            completion(false)
            return
        }
        
        adManager.showRewardedAd { [weak self] success, _ in
            guard let self = self, success else {
                completion(false)
                return
            }
            
            self.adsWatchedToday += 1
            self.addBonusLives(2) // Give 2 lives for watching an ad (can overflow)
            completion(true)
        }
    }
    
    /// Claim daily bonus
    func claimDailyBonus() -> Bool {
        guard canClaimDailyBonus else { return false }
        
        lastDailyBonusDate = Date()
        dailyBonusLivesCount = dailyBonusLives // Set to 2 bonus lives
        bonusExpiryTime = Date().addingTimeInterval(24 * 60 * 60) // 24 hours from now
        SoundManager.shared.onSuccess()
        syncToWidget()
        return true
    }
    
    /// Add bonus capacity from streak
    func addBonusCapacity(_ amount: Int) {
        bonusCapacity += amount
        // Also fill the new capacity
        currentLives = min(currentLives + amount, maxLives)
    }
    
    /// Sync data to widget (placeholder - widget extension not used)
    func syncToWidget(todayGamesPlayed: Int = 0) {
        // Widget extension removed - this is a no-op placeholder
        // Data is stored in UserDefaults which can be accessed later if widget is re-added
    }
    
    // MARK: - Private Methods
    
    private func resetDailyCountersIfNeeded() {
        let calendar = Calendar.current
        if !calendar.isDateInToday(lastAdResetDate) {
            adsWatchedToday = 0
            lastAdResetDate = Date()
        }
    }
    
    private func calculateOfflineRegeneration() {
        guard currentLives < maxLives else { return }
        
        let now = Date()
        let elapsed = now.timeIntervalSince(lastRegenTime)
        let livesToAdd = Int(elapsed / regenerationInterval)
        
        if livesToAdd > 0 {
            currentLives = min(currentLives + livesToAdd, maxLives)
            lastRegenTime = now
        }
    }
    
    private func startRegenTimer() {
        regenTimer?.cancel()
        
        regenTimer = Task {
            while !Task.isCancelled {
                await updateTimeUntilNextLife()
                
                // Check bonus expiry
                checkBonusExpiry()
                
                if currentLives < maxLives {
                    let elapsed = Date().timeIntervalSince(lastRegenTime)
                    if elapsed >= regenerationInterval {
                        currentLives += 1
                        lastRegenTime = Date()
                        SoundManager.shared.playWithHaptic(.success, haptic: .light)
                    }
                }
                
                try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
            }
        }
    }
    
    private func checkBonusExpiry() {
        guard let expiry = bonusExpiryTime, dailyBonusLivesCount > 0 else { return }
        if Date() >= expiry {
            dailyBonusLivesCount = 0
            bonusExpiryTime = nil
        }
    }
    
    private func updateTimeUntilNextLife() async {
        if currentLives >= maxLives {
            timeUntilNextLife = 0
        } else {
            let elapsed = Date().timeIntervalSince(lastRegenTime)
            timeUntilNextLife = max(0, regenerationInterval - elapsed)
        }
    }
    
    // MARK: - Formatting Helpers
    
    func formattedTimeUntilNextLife() -> String {
        guard timeUntilNextLife > 0 else { return "" }
        
        let minutes = Int(timeUntilNextLife) / 60
        let seconds = Int(timeUntilNextLife) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Lives Display View
struct LivesDisplayView: View {
    @ObservedObject var livesManager: LivesManager
    @EnvironmentObject var adManager: AdManager
    @Environment(\.colorScheme) var colorScheme
    
    @State private var showingAdPrompt = false
    @State private var showingDailyBonus = false
    @State private var animateHearts = false
    @State private var pulseTimer = false
    
    var body: some View {
        HStack(spacing: 8) {
            // Premium users - show unlimited lives indicator
            if PremiumManager.shared.hasUnlimitedLives {
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.red)
                    Text("∞")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.red)
                    Image(systemName: "crown.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.yellow)
                }
            } else {
                // Base hearts (red) - max 5
                HStack(spacing: 3) {
                    ForEach(0..<5, id: \.self) { index in
                        Image(systemName: index < livesManager.currentLives ? "heart.fill" : "heart")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(index < livesManager.currentLives ? .red : colorScheme == .dark ? .gray.opacity(0.4) : .gray.opacity(0.3))
                            .scaleEffect(animateHearts && index == livesManager.currentLives - 1 ? 1.2 : 1.0)
                            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: animateHearts)
                    }
                }
            }
            
            // Bonus hearts (yellow) with 24h timer
            if livesManager.dailyBonusLivesCount > 0 {
                HStack(spacing: 3) {
                    ForEach(0..<livesManager.dailyBonusLivesCount, id: \.self) { index in
                        Image(systemName: "heart.fill")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.yellow)
                    }
                    
                    // 24h expiry timer
                    if !livesManager.formattedBonusExpiry.isEmpty {
                        Text(livesManager.formattedBonusExpiry)
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .foregroundColor(.yellow.opacity(0.8))
                    }
                }
            }
            
            // Timer for next base life regen
            if livesManager.currentLives < 5 && livesManager.timeUntilNextLife > 0 {
                HStack(spacing: 2) {
                    Image(systemName: "clock.fill")
                        .font(.system(size: 8))
                    Text(livesManager.formattedTimeUntilNextLife())
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                }
                .foregroundColor(colorScheme == .dark ? AppColors.textSecondaryDark : AppColors.textSecondary)
                .opacity(pulseTimer ? 0.7 : 1.0)
                .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: pulseTimer)
                .onAppear { pulseTimer = true }
            } else if livesManager.currentLives >= 5 && livesManager.dailyBonusLivesCount == 0 {
                Image(systemName: "sparkles")
                    .font(.system(size: 10))
                    .foregroundColor(.yellow)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
        )
        .onTapGesture {
            if livesManager.currentLives < 5 && livesManager.canWatchAd {
                showingAdPrompt = true
            }
        }
        .alert(L10n.shared.getExtraLife, isPresented: $showingAdPrompt) {
            Button("Watch Ad (+1 ❤️)") {
                livesManager.watchAdForLife(adManager: adManager) { success in
                    if success {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            animateHearts = true
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            animateHearts = false
                        }
                    }
                }
            }
            Button(L10n.shared.cancel, role: .cancel) {}
        } message: {
            Text("Watch a short video to get +1 life.\n\(livesManager.adsRemaining) ads remaining today.")
        }
        .onAppear {
            checkDailyBonus()
        }
        .alert("Daily Bonus! 🎁", isPresented: $showingDailyBonus) {
            Button("Claim +2 💛") {
                _ = livesManager.claimDailyBonus()
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    animateHearts = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    animateHearts = false
                }
            }
        } message: {
            Text("Welcome back! Here's your daily bonus (expires in 24h).")
        }
    }
    
    private func checkDailyBonus() {
        if livesManager.canClaimDailyBonus {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showingDailyBonus = true
            }
        }
    }
}

// MARK: - No Lives Alert View
struct NoLivesAlertView: View {
    @ObservedObject var livesManager: LivesManager
    @EnvironmentObject var adManager: AdManager
    let onWatchAd: () -> Void
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            // Broken heart icon
            ZStack {
                Circle()
                    .fill(Color.red.opacity(0.15))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "heart.slash.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.red)
            }
            
            Text(L10n.shared.currentLanguage == .turkish ? "Can Kalmadı!" : "No Lives Left!")
                .font(AppTypography.title2)
                .foregroundColor(.primary)
            
            Text(L10n.shared.currentLanguage == .turkish ? 
                 "Canlarınız bitti. Yenilenmesini bekleyin veya reklam izleyin." :
                 "You've run out of lives. Wait for them to regenerate or watch an ad.")
                .font(AppTypography.body)
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)
            
            // Timer
            if livesManager.timeUntilNextLife > 0 {
                HStack(spacing: 8) {
                    Image(systemName: "clock")
                    Text(L10n.shared.currentLanguage == .turkish ?
                         "Sonraki can: \(livesManager.formattedTimeUntilNextLife())" :
                         "Next life in \(livesManager.formattedTimeUntilNextLife())")
                }
                .font(AppTypography.subheadline)
                .foregroundColor(ThemeColors.primary)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(ThemeColors.primary.opacity(0.1))
                .cornerRadius(AppRadius.medium)
            }
            
            // Ad Error Message
            if let errorMsg = adManager.lastError, !adManager.isAdReady {
                Text(errorMsg)
                    .font(.caption)
                    .foregroundColor(.orange)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            // Buttons
            VStack(spacing: AppSpacing.sm) {
                if livesManager.canWatchAd {
                    if adManager.isAdLoading {
                        // Show loading state
                        HStack {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            Text(L10n.shared.currentLanguage == .turkish ? 
                                 "Reklam yükleniyor..." : 
                                 "Loading ad...")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(AppRadius.medium)
                    } else if adManager.isAdReady {
                        Button(action: onWatchAd) {
                            HStack {
                                Image(systemName: "play.rectangle.fill")
                                Text(L10n.shared.currentLanguage == .turkish ?
                                     "Reklam İzle (+1 Can)" :
                                     "Watch Ad (+1 Life)")
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle(color: .red))
                    } else {
                        // Ad not ready - show retry button
                        Button(action: {
                            adManager.retryLoadingAd()
                        }) {
                            HStack {
                                Image(systemName: "arrow.clockwise")
                                Text(L10n.shared.currentLanguage == .turkish ?
                                     "Reklam Yükle" :
                                     "Load Ad")
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle(color: .orange))
                    }
                    
                    Text(L10n.shared.currentLanguage == .turkish ?
                         "Bugün \(livesManager.adsRemaining) reklam kaldı" :
                         "\(livesManager.adsRemaining) ads remaining today")
                        .font(.system(size: 11))
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Button(L10n.shared.currentLanguage == .turkish ? "Bekle" : "Wait", action: onDismiss)
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
        .padding(AppSpacing.xl)
        .background(Color(.systemBackground))
        .cornerRadius(AppRadius.large)
        .shadow(color: .black.opacity(0.2), radius: 20)
        .padding(AppSpacing.lg)
    }
}


// MARK: - Compact Lives Indicator (for game headers)
struct CompactLivesView: View {
    @ObservedObject var livesManager: LivesManager
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "heart.fill")
                .foregroundColor(.red)
            Text("\(livesManager.currentLives)")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.black.opacity(0.3))
        .cornerRadius(12)
    }
}
