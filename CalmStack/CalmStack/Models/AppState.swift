//
//  AppState.swift
//  CalmStack
//
//  Global app state management
//

import SwiftUI
import Combine

@MainActor
class AppState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool
    @Published var currentMode: AppMode = .calm
    @Published var showingExercise: Bool = false
    @Published var selectedCalmExercise: CalmExercise?
    @Published var selectedGame: GameType?
    
    // Session history (local storage)
    @Published var sessionHistory: [SessionResult] = []
    
    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        loadSessionHistory()
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
    }
    
    func resetOnboarding() {
        hasCompletedOnboarding = false
        UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
    }
    
    // MARK: - Session History
    func saveSession(_ result: SessionResult) {
        sessionHistory.insert(result, at: 0)
        if sessionHistory.count > 100 {
            sessionHistory = Array(sessionHistory.prefix(100))
        }
        persistSessionHistory()
        
        // Update daily challenges
        ChallengeManager.shared.updateProgress(type: .completeSessions, amount: 1)
        ChallengeManager.shared.updateProgress(type: .scorePoints, amount: result.score)
        ChallengeManager.shared.updateProgress(type: .playMinutes, amount: result.duration / 60)
    }
    
    private func loadSessionHistory() {
        if let data = UserDefaults.standard.data(forKey: "sessionHistory"),
           let history = try? JSONDecoder().decode([SessionResult].self, from: data) {
            sessionHistory = history
        }
    }
    
    private func persistSessionHistory() {
        if let data = try? JSONEncoder().encode(sessionHistory) {
            UserDefaults.standard.set(data, forKey: "sessionHistory")
        }
    }
    
    // MARK: - Stats
    var todaysSessions: Int {
        let today = Calendar.current.startOfDay(for: Date())
        return sessionHistory.filter { Calendar.current.startOfDay(for: $0.date) == today }.count
    }
    
    var thisWeekMinutes: Int {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return sessionHistory
            .filter { $0.date >= weekAgo }
            .reduce(0) { $0 + $1.duration } / 60
    }
    
    var currentStreak: Int {
        guard !sessionHistory.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        var streak = 0
        var checkDate = calendar.startOfDay(for: Date())
        
        // Check if there's a session today or yesterday to start counting
        let hasTodaySession = sessionHistory.contains { calendar.startOfDay(for: $0.date) == checkDate }
        if !hasTodaySession {
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }
        
        while true {
            let hasSession = sessionHistory.contains { calendar.startOfDay(for: $0.date) == checkDate }
            if hasSession {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
            } else {
                break
            }
        }
        
        return streak
    }
}
