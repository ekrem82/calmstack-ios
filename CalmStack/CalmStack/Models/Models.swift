//
//  Models.swift
//  CalmStack
//
//  Core data models for the app
//

import SwiftUI
import SwiftData

// MARK: - App State
enum AppMode: String, CaseIterable {
    case calm = "Calm Mode"
    case game = "Game Mode"
}

// MARK: - Calm Mode Exercises
enum CalmExercise: String, CaseIterable, Identifiable {
    case breathing = "Breathing"
    case focusNarrowing = "Focus"
    case attentionCooldown = "Cooldown"
    case cognitiveReset = "Reset"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .breathing: return L10n.shared.visualBreathing
        case .focusNarrowing: return L10n.shared.focusNarrowing
        case .attentionCooldown: return L10n.shared.attentionCooldown
        case .cognitiveReset: return L10n.shared.cognitiveReset
        }
    }
    
    var description: String {
        switch self {
        case .breathing: return L10n.shared.breathingDesc
        case .focusNarrowing: return L10n.shared.focusNarrowingDesc
        case .attentionCooldown: return L10n.shared.attentionCooldownDesc
        case .cognitiveReset: return L10n.shared.cognitiveResetDesc
        }
    }
    
    var duration: Int { // seconds
        switch self {
        case .breathing: return 60
        case .focusNarrowing: return 90
        case .attentionCooldown: return 120
        case .cognitiveReset: return 60
        }
    }
    
    var icon: String {
        switch self {
        case .breathing: return "wind"
        case .focusNarrowing: return "scope"
        case .attentionCooldown: return "slowmo"
        case .cognitiveReset: return "arrow.counterclockwise"
        }
    }
}

// MARK: - Game Mode Games
enum GameType: String, CaseIterable, Identifiable {
    case reactionTap = "Reaction"
    case patternRecall = "Pattern"
    case visualTracking = "Tracking"
    case blockPuzzle = "Puzzle"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .reactionTap: return "Reaction Tap"
        case .patternRecall: return "Pattern Recall"
        case .visualTracking: return "Visual Tracking"
        case .blockPuzzle: return "Block Puzzle"
        }
    }
    
    var description: String {
        switch self {
        case .reactionTap: return "Tap within a precise time window to test reflexes."
        case .patternRecall: return "Remember and reproduce sequences to train memory."
        case .visualTracking: return "Track multiple objects simultaneously."
        case .blockPuzzle: return "Arrange falling blocks to clear lines."
        }
    }
    
    var icon: String {
        switch self {
        case .reactionTap: return "hand.tap"
        case .patternRecall: return "square.grid.3x3"
        case .visualTracking: return "eye.tracking.off"
        case .blockPuzzle: return "square.stack.3d.up"
        }
    }
}

// MARK: - Session Result
struct SessionResult: Identifiable, Codable {
    let id: UUID
    let date: Date
    let mode: String
    let exerciseType: String
    let score: Int
    let duration: Int // seconds
    let accuracy: Double? // 0-100
    
    init(mode: AppMode, exerciseType: String, score: Int, duration: Int, accuracy: Double? = nil) {
        self.id = UUID()
        self.date = Date()
        self.mode = mode.rawValue
        self.exerciseType = exerciseType
        self.score = score
        self.duration = duration
        self.accuracy = accuracy
    }
}

// MARK: - User Stats
@Model
class UserStats {
    var totalSessions: Int = 0
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var lastSessionDate: Date?
    var totalMinutes: Int = 0
    
    // Game high scores
    var reactionBestMs: Int = 9999
    var patternBestLevel: Int = 0
    var trackingBestScore: Int = 0
    var puzzleBestScore: Int = 0
    
    init() {}
    
    func updateStreak() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let lastDate = lastSessionDate {
            let lastDay = calendar.startOfDay(for: lastDate)
            let dayDiff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            
            if dayDiff == 1 {
                currentStreak += 1
            } else if dayDiff > 1 {
                currentStreak = 1
            }
            // dayDiff == 0 means same day, keep streak
        } else {
            currentStreak = 1
        }
        
        longestStreak = max(longestStreak, currentStreak)
        lastSessionDate = Date()
        totalSessions += 1
    }
}

// MARK: - Reward Types
enum RewardType {
    case extraSession
    case retryGame
    case scoreMultiplier
    case undoLastPlacement
    case resetBalanceArea
    case slowElementAppearance(duration: Int)
    case extraLife
}
