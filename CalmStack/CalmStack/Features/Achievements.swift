//
//  Achievements.swift
//  CalmStack
//
//  Achievement and badge system
//

import SwiftUI
import Combine

// MARK: - Achievement
struct Achievement: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let tier: AchievementTier
    let requirement: Int
    var progress: Int
    var unlockedDate: Date?
    
    var isUnlocked: Bool { progress >= requirement }
    var progressPercent: Double { min(1.0, Double(progress) / Double(requirement)) }
    
    enum AchievementTier: String, Codable {
        case bronze, silver, gold, platinum
        
        var color: Color {
            switch self {
            case .bronze: return Color(red: 0.8, green: 0.5, blue: 0.2)
            case .silver: return Color(red: 0.75, green: 0.75, blue: 0.8)
            case .gold: return Color(red: 1.0, green: 0.84, blue: 0.0)
            case .platinum: return Color(red: 0.9, green: 0.9, blue: 1.0)
            }
        }
    }
}

// MARK: - Achievement Manager
@MainActor
class AchievementManager: ObservableObject {
    @Published var achievements: [Achievement] = []
    @Published var recentlyUnlocked: Achievement?
    
    init() {
        loadOrInitializeAchievements()
    }
    
    private func loadOrInitializeAchievements() {
        if let data = UserDefaults.standard.data(forKey: "achievements"),
           let saved = try? JSONDecoder().decode([Achievement].self, from: data) {
            achievements = saved
        } else {
            achievements = Self.defaultAchievements
            save()
        }
    }
    
    static var defaultAchievements: [Achievement] {
        [
            // Session achievements
            Achievement(id: "first_session", title: "First Step", description: "Complete your first session", icon: "star", tier: .bronze, requirement: 1, progress: 0),
            Achievement(id: "sessions_10", title: "Getting Started", description: "Complete 10 sessions", icon: "flame", tier: .bronze, requirement: 10, progress: 0),
            Achievement(id: "sessions_50", title: "Committed", description: "Complete 50 sessions", icon: "flame.fill", tier: .silver, requirement: 50, progress: 0),
            Achievement(id: "sessions_100", title: "Dedicated", description: "Complete 100 sessions", icon: "star.fill", tier: .gold, requirement: 100, progress: 0),
            Achievement(id: "sessions_500", title: "Master", description: "Complete 500 sessions", icon: "crown", tier: .platinum, requirement: 500, progress: 0),
            
            // Streak achievements
            Achievement(id: "streak_3", title: "On Fire", description: "Reach a 3-day streak", icon: "flame", tier: .bronze, requirement: 3, progress: 0),
            Achievement(id: "streak_7", title: "Week Warrior", description: "Reach a 7-day streak", icon: "calendar", tier: .silver, requirement: 7, progress: 0),
            Achievement(id: "streak_30", title: "Month Master", description: "Reach a 30-day streak", icon: "calendar.badge.plus", tier: .gold, requirement: 30, progress: 0),
            Achievement(id: "streak_100", title: "Legendary", description: "Reach a 100-day streak", icon: "bolt.shield", tier: .platinum, requirement: 100, progress: 0),
            
            // Score achievements
            Achievement(id: "score_1000", title: "Point Collector", description: "Earn 1,000 total points", icon: "bitcoinsign.circle", tier: .bronze, requirement: 1000, progress: 0),
            Achievement(id: "score_10000", title: "High Scorer", description: "Earn 10,000 total points", icon: "trophy", tier: .silver, requirement: 10000, progress: 0),
            Achievement(id: "score_100000", title: "Champion", description: "Earn 100,000 total points", icon: "trophy.fill", tier: .gold, requirement: 100000, progress: 0),
            
            // Game specific
            Achievement(id: "puzzle_lines_100", title: "Line Clearer", description: "Clear 100 lines in Block Puzzle", icon: "square.stack.3d.up", tier: .silver, requirement: 100, progress: 0),
            Achievement(id: "reaction_under_200", title: "Lightning Reflexes", description: "React under 200ms in Reaction Tap", icon: "bolt", tier: .gold, requirement: 1, progress: 0),
            Achievement(id: "pattern_level_10", title: "Memory Master", description: "Reach level 10 in Pattern Recall", icon: "brain", tier: .gold, requirement: 1, progress: 0),
            
            // Calm mode
            Achievement(id: "calm_10", title: "Finding Peace", description: "Complete 10 Calm Mode sessions", icon: "leaf", tier: .bronze, requirement: 10, progress: 0),
            Achievement(id: "calm_50", title: "Inner Balance", description: "Complete 50 Calm Mode sessions", icon: "leaf.fill", tier: .silver, requirement: 50, progress: 0),
            
            // Special
            Achievement(id: "all_games", title: "Explorer", description: "Play all game types", icon: "gamecontroller", tier: .silver, requirement: 4, progress: 0),
            Achievement(id: "all_calm", title: "Zen Master", description: "Try all Calm Mode exercises", icon: "sparkles", tier: .silver, requirement: 4, progress: 0),
        ]
    }
    
    func updateProgress(id: String, amount: Int = 1) {
        guard let index = achievements.firstIndex(where: { $0.id == id }) else { return }
        
        let wasUnlocked = achievements[index].isUnlocked
        achievements[index].progress += amount
        
        if !wasUnlocked && achievements[index].isUnlocked {
            achievements[index].unlockedDate = Date()
            recentlyUnlocked = achievements[index]
            
            // Clear after delay
            Task {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                recentlyUnlocked = nil
            }
        }
        save()
    }
    
    func setProgress(id: String, value: Int) {
        guard let index = achievements.firstIndex(where: { $0.id == id }) else { return }
        
        let wasUnlocked = achievements[index].isUnlocked
        achievements[index].progress = max(achievements[index].progress, value)
        
        if !wasUnlocked && achievements[index].isUnlocked {
            achievements[index].unlockedDate = Date()
            recentlyUnlocked = achievements[index]
        }
        save()
    }
    
    var unlockedCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }
    
    var totalCount: Int {
        achievements.count
    }
    
    private func save() {
        if let data = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(data, forKey: "achievements")
        }
    }
}

// MARK: - Achievements View
struct AchievementsView: View {
    @ObservedObject var achievementManager: AchievementManager
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                // Header stats
                HStack(spacing: AppSpacing.xl) {
                    VStack {
                        Text("\(achievementManager.unlockedCount)")
                            .font(AppTypography.score)
                            .foregroundColor(ThemeColors.primary)
                        Text("Unlocked")
                            .font(AppTypography.caption)
                            .foregroundColor(AppColors.textSecondary)
                    }
                    
                    VStack {
                        Text("\(achievementManager.totalCount - achievementManager.unlockedCount)")
                            .font(AppTypography.score)
                            .foregroundColor(AppColors.textSecondary)
                        Text("Locked")
                            .font(AppTypography.caption)
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                .padding(.vertical, AppSpacing.lg)
                
                // Achievement grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AppSpacing.md) {
                    ForEach(achievementManager.achievements) { achievement in
                        AchievementCard(achievement: achievement, colorScheme: colorScheme)
                    }
                }
                .padding(.horizontal, AppSpacing.md)
            }
            .padding(.bottom, AppSpacing.xxl)
        }
        .background(colorScheme == .dark ? AppColors.backgroundDark : AppColors.background)
        .navigationTitle("Achievements")
    }
}

struct AchievementCard: View {
    let achievement: Achievement
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? achievement.tier.color : Color.gray.opacity(0.3))
                    .frame(width: 60, height: 60)
                
                Image(systemName: achievement.icon)
                    .font(.system(size: 24))
                    .foregroundColor(achievement.isUnlocked ? .white : .gray)
            }
            
            Text(achievement.title)
                .font(AppTypography.subheadline)
                .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                .multilineTextAlignment(.center)
            
            Text(achievement.description)
                .font(AppTypography.caption)
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            if !achievement.isUnlocked {
                Text("\(achievement.progress)/\(achievement.requirement)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(ThemeColors.primary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.md)
        .background(colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface)
        .cornerRadius(AppRadius.large)
        .opacity(achievement.isUnlocked ? 1.0 : 0.6)
    }
}

// MARK: - Achievement Unlock Toast
struct AchievementUnlockToast: View {
    let achievement: Achievement
    
    var body: some View {
        HStack(spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(achievement.tier.color)
                    .frame(width: 50, height: 50)
                
                Image(systemName: achievement.icon)
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Achievement Unlocked!")
                    .font(AppTypography.caption)
                    .foregroundColor(.white.opacity(0.8))
                
                Text(achievement.title)
                    .font(AppTypography.headline)
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
        .padding(AppSpacing.md)
        .background(Color.black.opacity(0.9))
        .cornerRadius(AppRadius.large)
        .shadow(color: achievement.tier.color.opacity(0.5), radius: 10)
    }
}
