//
//  StatisticsManager.swift
//  CalmStack
//
//  Detailed statistics tracking for user progress
//

import SwiftUI
import Combine

// MARK: - Statistics Manager
@MainActor
class StatisticsManager: ObservableObject {
    static let shared = StatisticsManager()
    
    // MARK: - Published Properties
    @Published var totalGamesPlayed: Int {
        didSet { save("totalGamesPlayed", value: totalGamesPlayed) }
    }
    
    @Published var totalLinesCleared: Int {
        didSet { save("totalLinesCleared", value: totalLinesCleared) }
    }
    
    @Published var totalScore: Int {
        didSet { save("totalScore", value: totalScore) }
    }
    
    @Published var highScore: Int {
        didSet { save("highScore", value: highScore) }
    }
    
    @Published var totalPlayTimeMinutes: Int {
        didSet { save("totalPlayTimeMinutes", value: totalPlayTimeMinutes) }
    }
    
    @Published var currentStreak: Int {
        didSet { save("currentStreak", value: currentStreak) }
    }
    
    @Published var longestStreak: Int {
        didSet { save("longestStreak", value: longestStreak) }
    }
    
    @Published var lastPlayDate: Date? {
        didSet { UserDefaults.standard.set(lastPlayDate, forKey: "lastPlayDate") }
    }
    
    @Published var weeklyScores: [Int] {
        didSet { saveArray("weeklyScores", value: weeklyScores) }
    }
    
    @Published var dailyScores: [String: Int] {
        didSet { saveDict("dailyScores", value: dailyScores) }
    }
    
    // Session tracking
    private var sessionStartTime: Date?
    
    init() {
        self.totalGamesPlayed = UserDefaults.standard.integer(forKey: "totalGamesPlayed")
        self.totalLinesCleared = UserDefaults.standard.integer(forKey: "totalLinesCleared")
        self.totalScore = UserDefaults.standard.integer(forKey: "totalScore")
        self.highScore = UserDefaults.standard.integer(forKey: "highScore")
        self.totalPlayTimeMinutes = UserDefaults.standard.integer(forKey: "totalPlayTimeMinutes")
        self.currentStreak = UserDefaults.standard.integer(forKey: "currentStreak")
        self.longestStreak = UserDefaults.standard.integer(forKey: "longestStreak")
        self.lastPlayDate = UserDefaults.standard.object(forKey: "lastPlayDate") as? Date
        
        // Inline loading to avoid 'self' before initialization issue
        self.weeklyScores = (UserDefaults.standard.array(forKey: "weeklyScores") as? [Int]) ?? Array(repeating: 0, count: 7)
        
        if let data = UserDefaults.standard.data(forKey: "dailyScores"),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            self.dailyScores = decoded
        } else {
            self.dailyScores = [:]
        }
        
        checkStreak()
    }
    
    // MARK: - Persistence Helpers
    private func save(_ key: String, value: Int) {
        UserDefaults.standard.set(value, forKey: key)
    }
    
    private func saveArray(_ key: String, value: [Int]) {
        UserDefaults.standard.set(value, forKey: key)
    }
    
    private func loadArray(_ key: String) -> [Int]? {
        UserDefaults.standard.array(forKey: key) as? [Int]
    }
    
    private func saveDict(_ key: String, value: [String: Int]) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    
    private func loadDict(_ key: String) -> [String: Int]? {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([String: Int].self, from: data) else {
            return nil
        }
        return decoded
    }
    
    // MARK: - Session Management
    func startSession() {
        sessionStartTime = Date()
    }
    
    func endSession() {
        guard let start = sessionStartTime else { return }
        let minutes = Int(Date().timeIntervalSince(start) / 60)
        totalPlayTimeMinutes += max(1, minutes)
        sessionStartTime = nil
        
        // Update achievements - TODO: integrate with existing Achievements system
        // AchievementsManager.shared.addPlayTime(minutes: max(1, minutes))
    }
    
    // MARK: - Game Stats
    func recordGamePlayed(score: Int, linesCleared: Int) {
        totalGamesPlayed += 1
        totalScore += score
        totalLinesCleared += linesCleared
        
        if score > highScore {
            highScore = score
        }
        
        // Update daily/weekly tracking
        updateDailyScore(score)
        updateWeeklyScores()
        
        // Update streak
        updateStreak()
        
        // Update achievements - TODO: integrate with existing Achievements system
        // AchievementsManager.shared.incrementGamesPlayed()
        // AchievementsManager.shared.addLinesCleared(linesCleared)
        // AchievementsManager.shared.addScore(score, isGameScore: true)
        
        // Update daily tasks
        DailyTasksManager.shared.updateProgress(for: .playGames, amount: 1)
        DailyTasksManager.shared.updateProgress(for: .clearLines, amount: linesCleared)
        DailyTasksManager.shared.updateProgress(for: .scorePoints, amount: score)
    }
    
    private func updateDailyScore(_ score: Int) {
        let dateKey = dateKey(for: Date())
        let currentDaily = dailyScores[dateKey] ?? 0
        dailyScores[dateKey] = currentDaily + score
    }
    
    private func updateWeeklyScores() {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: Date()) - 1 // 0-6
        
        // Ensure array has 7 elements
        if weeklyScores.count < 7 {
            weeklyScores = Array(repeating: 0, count: 7)
        }
        
        // Reset if it's a new week
        let currentWeek = calendar.component(.weekOfYear, from: Date())
        let lastWeek = UserDefaults.standard.integer(forKey: "lastWeekNumber")
        
        if currentWeek != lastWeek {
            weeklyScores = Array(repeating: 0, count: 7)
            UserDefaults.standard.set(currentWeek, forKey: "lastWeekNumber")
        }
        
        weeklyScores[weekday] = dailyScores[dateKey(for: Date())] ?? 0
    }
    
    // MARK: - Streak Management
    private func checkStreak() {
        guard let lastDate = lastPlayDate else { return }
        
        let calendar = Calendar.current
        if calendar.isDateInYesterday(lastDate) {
            // Streak continues
        } else if !calendar.isDateInToday(lastDate) {
            // Streak broken
            currentStreak = 0
        }
    }
    
    private func updateStreak() {
        let calendar = Calendar.current
        let today = Date()
        
        if let lastDate = lastPlayDate {
            if calendar.isDateInToday(lastDate) {
                // Already played today
            } else if calendar.isDateInYesterday(lastDate) {
                // Streak continues
                currentStreak += 1
            } else {
                // Streak broken, start new
                currentStreak = 1
            }
        } else {
            // First time playing
            currentStreak = 1
        }
        
        if currentStreak > longestStreak {
            longestStreak = currentStreak
        }
        
        lastPlayDate = today
        
        // Update achievements
        // AchievementsManager.shared.updateStreak(currentStreak)
    }
    
    // MARK: - Helpers
    private func dateKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
    
    // MARK: - Computed Properties
    var averageScore: Int {
        guard totalGamesPlayed > 0 else { return 0 }
        return totalScore / totalGamesPlayed
    }
    
    var averageLinesPerGame: Double {
        guard totalGamesPlayed > 0 else { return 0 }
        return Double(totalLinesCleared) / Double(totalGamesPlayed)
    }
    
    var formattedPlayTime: String {
        let hours = totalPlayTimeMinutes / 60
        let minutes = totalPlayTimeMinutes % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }
}

// MARK: - Statistics View
struct StatisticsView: View {
    @ObservedObject var statsManager: StatisticsManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Main Stats Grid
                    mainStatsGrid
                    
                    // Streak Section
                    streakSection
                    
                    // Weekly Chart
                    weeklyChartSection
                    
                    // Detailed Stats
                    detailedStatsSection
                }
                .padding()
            }
            .background(colorScheme == .dark ? Color.black : Color(.systemGroupedBackground))
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
    
    private var mainStatsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            StatsCard(title: "Games Played", value: "\(statsManager.totalGamesPlayed)", icon: "gamecontroller.fill", color: .blue)
            StatsCard(title: "High Score", value: "\(statsManager.highScore)", icon: "star.fill", color: .yellow)
            StatsCard(title: "Lines Cleared", value: "\(statsManager.totalLinesCleared)", icon: "square.stack.3d.up", color: .green)
            StatsCard(title: "Play Time", value: statsManager.formattedPlayTime, icon: "clock.fill", color: .purple)
        }
    }
    
    private var streakSection: some View {
        HStack(spacing: 20) {
            VStack {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    Text("\(statsManager.currentStreak)")
                        .font(.system(size: 32, weight: .bold))
                }
                Text("Current Streak")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
                .frame(height: 50)
            
            VStack {
                HStack(spacing: 4) {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.yellow)
                    Text("\(statsManager.longestStreak)")
                        .font(.system(size: 32, weight: .bold))
                }
                Text("Best Streak")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.white)
        )
    }
    
    private var weeklyChartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This Week")
                .font(.headline)
            
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(0..<7, id: \.self) { index in
                    VStack(spacing: 4) {
                        // Bar
                        let maxScore = max(1, statsManager.weeklyScores.max() ?? 1)
                        let height = CGFloat(statsManager.weeklyScores[index]) / CGFloat(maxScore) * 100
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(index == Calendar.current.component(.weekday, from: Date()) - 1 ? Color.blue : Color.blue.opacity(0.5))
                            .frame(height: max(8, height))
                        
                        Text(dayName(for: index))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 120)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.white)
        )
    }
    
    private var detailedStatsSection: some View {
        VStack(spacing: 0) {
            DetailRow(label: "Total Score", value: "\(statsManager.totalScore)")
            Divider()
            DetailRow(label: "Average Score", value: "\(statsManager.averageScore)")
            Divider()
            DetailRow(label: "Avg Lines/Game", value: String(format: "%.1f", statsManager.averageLinesPerGame))
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.white)
        )
    }
    
    private func dayName(for index: Int) -> String {
        let days = ["S", "M", "T", "W", "T", "F", "S"]
        return days[index]
    }
}

// MARK: - Supporting Views
struct StatsCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            
            HStack {
                Text(value)
                    .font(.system(size: 28, weight: .bold))
                Spacer()
            }
            
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.white)
        )
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
        .padding()
    }
}
