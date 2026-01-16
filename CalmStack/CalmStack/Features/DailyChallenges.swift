//
//  DailyChallenges.swift
//  CalmStack
//
//  Daily challenge system for user engagement
//

import SwiftUI
import Combine

// MARK: - Daily Challenge
struct DailyChallenge: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let type: ChallengeType
    let target: Int
    var progress: Int
    let rewardPoints: Int
    let date: Date
    
    var isCompleted: Bool { progress >= target }
    var progressPercent: Double { min(1.0, Double(progress) / Double(target)) }
    
    enum ChallengeType: String, Codable {
        case completeSessions
        case scorePoints
        case playMinutes
        case winStreak
        case perfectGame
    }
}

// MARK: - Challenge Manager
@MainActor
class ChallengeManager: ObservableObject {
    static let shared = ChallengeManager()
    
    @Published var dailyChallenges: [DailyChallenge] = []
    @Published var lastRefreshDate: Date?
    
    init() {
        loadChallenges()
        refreshIfNeeded()
    }
    
    func refreshIfNeeded() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let lastDate = lastRefreshDate {
            let lastDay = calendar.startOfDay(for: lastDate)
            if lastDay < today {
                generateNewChallenges()
            }
        } else {
            generateNewChallenges()
        }
    }
    
    func generateNewChallenges() {
        let today = Date()
        dailyChallenges = [
            DailyChallenge(
                id: "daily_sessions",
                title: L10n.shared.dailyFocus,
                description: L10n.shared.completeSessions,
                type: .completeSessions,
                target: 3,
                progress: 0,
                rewardPoints: 50,
                date: today
            ),
            DailyChallenge(
                id: "daily_score",
                title: L10n.shared.pointHunter,
                description: L10n.shared.scorePointsTotal,
                type: .scorePoints,
                target: 500,
                progress: 0,
                rewardPoints: 75,
                date: today
            ),
            DailyChallenge(
                id: "daily_time",
                title: L10n.shared.timeInvestor,
                description: L10n.shared.playForMinutes,
                type: .playMinutes,
                target: 10,
                progress: 0,
                rewardPoints: 100,
                date: today
            )
        ]
        lastRefreshDate = today
        saveChallenges()
    }
    
    func updateProgress(type: DailyChallenge.ChallengeType, amount: Int) {
        for i in dailyChallenges.indices {
            if dailyChallenges[i].type == type && !dailyChallenges[i].isCompleted {
                dailyChallenges[i].progress += amount
                if dailyChallenges[i].isCompleted {
                    // Challenge completed - could trigger notification
                }
            }
        }
        saveChallenges()
    }
    
    var completedCount: Int {
        dailyChallenges.filter { $0.isCompleted }.count
    }
    
    var totalRewardsEarned: Int {
        dailyChallenges.filter { $0.isCompleted }.reduce(0) { $0 + $1.rewardPoints }
    }
    
    private func saveChallenges() {
        if let data = try? JSONEncoder().encode(dailyChallenges) {
            UserDefaults.standard.set(data, forKey: "dailyChallenges")
        }
        UserDefaults.standard.set(lastRefreshDate, forKey: "challengeRefreshDate")
    }
    
    private func loadChallenges() {
        if let data = UserDefaults.standard.data(forKey: "dailyChallenges"),
           let challenges = try? JSONDecoder().decode([DailyChallenge].self, from: data) {
            dailyChallenges = challenges
        }
        lastRefreshDate = UserDefaults.standard.object(forKey: "challengeRefreshDate") as? Date
    }
}

// MARK: - Daily Challenges View
struct DailyChallengesView: View {
    @ObservedObject var challengeManager: ChallengeManager
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack {
                Text(L10n.shared.dailyChallenges)
                    .font(AppTypography.headline)
                    .foregroundColor(textColor)
                
                Spacer()
                
                Text("\(challengeManager.completedCount)/\(challengeManager.dailyChallenges.count)")
                    .font(AppTypography.subheadline)
                    .foregroundColor(ThemeColors.primary)
            }
            
            ForEach(challengeManager.dailyChallenges) { challenge in
                ChallengeRow(challenge: challenge, colorScheme: colorScheme)
            }
        }
        .padding(AppSpacing.md)
        .background(cardBackground)
        .cornerRadius(AppRadius.large)
    }
    
    private var textColor: Color {
        colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary
    }
    
    private var cardBackground: Color {
        colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface
    }
}

struct ChallengeRow: View {
    let challenge: DailyChallenge
    let colorScheme: ColorScheme
    
    // Dynamic localized title based on challenge type
    private var localizedTitle: String {
        switch challenge.type {
        case .completeSessions: return L10n.shared.dailyFocus
        case .scorePoints: return L10n.shared.pointHunter
        case .playMinutes: return L10n.shared.timeInvestor
        case .winStreak: return L10n.shared.dailyFocus
        case .perfectGame: return L10n.shared.pointHunter
        }
    }
    
    // Dynamic localized description based on challenge type
    private var localizedDescription: String {
        switch challenge.type {
        case .completeSessions: return L10n.shared.completeSessions
        case .scorePoints: return L10n.shared.scorePointsTotal
        case .playMinutes: return L10n.shared.playForMinutes
        case .winStreak: return L10n.shared.completeSessions
        case .perfectGame: return L10n.shared.scorePointsTotal
        }
    }
    
    var body: some View {
        HStack(spacing: AppSpacing.md) {
            // Status icon
            ZStack {
                Circle()
                    .fill(challenge.isCompleted ? AppColors.success : ThemeColors.primary.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                if challenge.isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Text("\(Int(challenge.progressPercent * 100))%")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(ThemeColors.primary)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(localizedTitle)
                    .font(AppTypography.subheadline)
                    .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                
                Text(localizedDescription)
                    .font(AppTypography.caption)
                    .foregroundColor(AppColors.textSecondary)
                
                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 4)
                        
                        RoundedRectangle(cornerRadius: 2)
                            .fill(challenge.isCompleted ? AppColors.success : ThemeColors.primary)
                            .frame(width: geo.size.width * challenge.progressPercent, height: 4)
                    }
                }
                .frame(height: 4)
            }
            
            Spacer()
            
            // Reward
            VStack(spacing: 2) {
                Text("+\(challenge.rewardPoints)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(challenge.isCompleted ? AppColors.success : ThemeColors.primary)
                Text(L10n.shared.points)
                    .font(.system(size: 10))
                    .foregroundColor(AppColors.textSecondary)
            }
        }
        .padding(.vertical, AppSpacing.xs)
    }
}
