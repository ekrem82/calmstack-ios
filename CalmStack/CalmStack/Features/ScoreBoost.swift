//
//  ScoreBoost.swift
//  CalmStack
//
//  2x Score Boost feature with rewarded ads
//

import SwiftUI
import Combine

// MARK: - Score Boost Manager
@MainActor
class ScoreBoostManager: ObservableObject {
    @Published var isBoostActive: Bool = false
    @Published var boostExpiresAt: Date?
    @Published var totalBoostedPoints: Int = 0
    
    private var boostTimer: Task<Void, Never>?
    
    var timeRemaining: Int {
        guard let expires = boostExpiresAt else { return 0 }
        return max(0, Int(expires.timeIntervalSinceNow))
    }
    
    var timeRemainingFormatted: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    func activateBoost(duration: TimeInterval = 300) { // 5 minutes default
        isBoostActive = true
        boostExpiresAt = Date().addingTimeInterval(duration)
        
        startBoostTimer()
    }
    
    func applyBoost(to score: Int) -> Int {
        if isBoostActive {
            let bonus = score
            totalBoostedPoints += bonus
            return score * 2
        }
        return score
    }
    
    private func startBoostTimer() {
        boostTimer?.cancel()
        boostTimer = Task {
            while isBoostActive {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                
                if let expires = boostExpiresAt, Date() >= expires {
                    isBoostActive = false
                    boostExpiresAt = nil
                }
            }
        }
    }
}

// MARK: - Score Boost Card
struct ScoreBoostCard: View {
    @ObservedObject var boostManager: ScoreBoostManager
    @EnvironmentObject var adManager: AdManager
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: AppSpacing.md) {
            if boostManager.isBoostActive {
                // Active boost view
                HStack {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.yellow)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.shared.boostActive)
                            .font(AppTypography.headline)
                            .foregroundColor(.white)
                        
                        Text("\(boostManager.timeRemainingFormatted) \(L10n.shared.remaining)")
                            .font(AppTypography.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    Text("+\(boostManager.totalBoostedPoints)")
                        .font(AppTypography.headline)
                        .foregroundColor(.yellow)
                }
                .padding(AppSpacing.md)
                .background(
                    LinearGradient(
                        colors: [Color.orange, Color.yellow.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(AppRadius.large)
            } else {
                // Activate boost button
                Button(action: activateBoost) {
                    HStack {
                        Image(systemName: "bolt.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.orange)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.shared.scoreBoost)
                                .font(AppTypography.headline)
                                .foregroundColor(textColor)
                            
                            Text(L10n.shared.watchAdForBoost)
                                .font(AppTypography.caption)
                                .foregroundColor(AppColors.textSecondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.orange)
                    }
                    .padding(AppSpacing.md)
                    .background(cardBackground)
                    .cornerRadius(AppRadius.large)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private func activateBoost() {
        adManager.showRewardedAd { success, _ in
            if success {
                boostManager.activateBoost()
            }
        }
    }
    
    private var textColor: Color {
        colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary
    }
    
    private var cardBackground: Color {
        colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface
    }
}

// MARK: - Boost Indicator (for game screens)
struct BoostIndicator: View {
    @ObservedObject var boostManager: ScoreBoostManager
    
    var body: some View {
        if boostManager.isBoostActive {
            HStack(spacing: 4) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 12))
                Text("2x")
                    .font(.system(size: 12, weight: .bold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.orange)
            .cornerRadius(12)
        }
    }
}

// MARK: - In-Game Boost Prompt
struct BoostPromptView: View {
    @ObservedObject var boostManager: ScoreBoostManager
    @EnvironmentObject var adManager: AdManager
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            Image(systemName: "bolt.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text("Double Your Score!")
                .font(AppTypography.title2)
                .foregroundColor(.white)
            
            Text("Watch a short video to earn 2x points for 5 minutes")
                .font(AppTypography.body)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
            
            HStack(spacing: AppSpacing.md) {
                Button("No Thanks") {
                    onDismiss()
                }
                .font(AppTypography.subheadline)
                .foregroundColor(.white.opacity(0.6))
                .frame(width: 100, height: 44)
                .background(Color.white.opacity(0.2))
                .cornerRadius(22)
                
                Button(action: {
                    adManager.showRewardedAd { success, _ in
                        if success {
                            boostManager.activateBoost()
                        }
                        onDismiss()
                    }
                }) {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("Watch Ad")
                    }
                    .font(AppTypography.headline)
                    .foregroundColor(.white)
                    .frame(width: 140, height: 44)
                    .background(Color.orange)
                    .cornerRadius(22)
                }
            }
        }
        .padding(AppSpacing.xl)
        .background(Color.black.opacity(0.9))
        .cornerRadius(AppRadius.xlarge)
    }
}
