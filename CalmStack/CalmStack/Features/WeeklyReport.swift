//
//  WeeklyReport.swift
//  CalmStack
//
//  Weekly progress reports and insights
//

import SwiftUI
import Combine

// MARK: - Weekly Report Model
struct WeeklyReport: Identifiable {
    let id = UUID()
    let weekStartDate: Date
    let weekEndDate: Date
    let totalSessions: Int
    let totalMinutes: Int
    let totalScore: Int
    let averageReactionMs: Int?
    let favoriteActivity: String?
    let improvementPercent: Int // Compared to previous week
    let dailyBreakdown: [Int] // Sessions per day
    
    var formattedDateRange: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return "\(formatter.string(from: weekStartDate)) - \(formatter.string(from: weekEndDate))"
    }
}

// MARK: - Report Generator
@MainActor
class ReportManager: ObservableObject {
    @Published var currentWeekReport: WeeklyReport?
    @Published var previousWeekReport: WeeklyReport?
    
    func generateReport(from sessions: [SessionResult]) {
        let calendar = Calendar.current
        let today = Date()
        
        // Current week
        let currentWeekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today))!
        let currentWeekEnd = calendar.date(byAdding: .day, value: 6, to: currentWeekStart)!
        
        let currentWeekSessions = sessions.filter { session in
            session.date >= currentWeekStart && session.date <= currentWeekEnd
        }
        
        // Previous week
        let previousWeekStart = calendar.date(byAdding: .day, value: -7, to: currentWeekStart)!
        let previousWeekEnd = calendar.date(byAdding: .day, value: -1, to: currentWeekStart)!
        
        let previousWeekSessions = sessions.filter { session in
            session.date >= previousWeekStart && session.date <= previousWeekEnd
        }
        
        // Calculate daily breakdown
        var dailyBreakdown: [Int] = []
        for dayOffset in 0..<7 {
            let dayStart = calendar.date(byAdding: .day, value: dayOffset, to: currentWeekStart)!
            let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
            let count = currentWeekSessions.filter { $0.date >= dayStart && $0.date < dayEnd }.count
            dailyBreakdown.append(count)
        }
        
        // Find favorite activity
        let activityCounts = Dictionary(grouping: currentWeekSessions, by: { $0.exerciseType })
        let favorite = activityCounts.max(by: { $0.value.count < $1.value.count })?.key
        
        // Calculate improvement
        let currentTotal = currentWeekSessions.reduce(0) { $0 + $1.score }
        let previousTotal = previousWeekSessions.reduce(0) { $0 + $1.score }
        let improvement = previousTotal > 0 ? Int((Double(currentTotal - previousTotal) / Double(previousTotal)) * 100) : 0
        
        currentWeekReport = WeeklyReport(
            weekStartDate: currentWeekStart,
            weekEndDate: currentWeekEnd,
            totalSessions: currentWeekSessions.count,
            totalMinutes: currentWeekSessions.reduce(0) { $0 + $1.duration } / 60,
            totalScore: currentTotal,
            averageReactionMs: nil,
            favoriteActivity: favorite,
            improvementPercent: improvement,
            dailyBreakdown: dailyBreakdown
        )
    }
}

// MARK: - Weekly Report View
struct WeeklyReportView: View {
    let report: WeeklyReport
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                // Header
                VStack(spacing: AppSpacing.sm) {
                    Text(L10n.shared.weeklyReport)
                        .font(AppTypography.title1)
                        .foregroundColor(textColor)
                    
                    Text(report.formattedDateRange)
                        .font(AppTypography.subheadline)
                        .foregroundColor(AppColors.textSecondary)
                }
                .padding(.top, AppSpacing.lg)
                
                // Improvement badge
                if report.improvementPercent != 0 {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: report.improvementPercent > 0 ? "arrow.up.right" : "arrow.down.right")
                        Text("\(abs(report.improvementPercent))% \(L10n.shared.vsLastWeek)")
                    }
                    .font(AppTypography.subheadline)
                    .foregroundColor(report.improvementPercent > 0 ? AppColors.success : AppColors.error)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.sm)
                    .background(
                        (report.improvementPercent > 0 ? AppColors.success : AppColors.error).opacity(0.15)
                    )
                    .cornerRadius(AppRadius.medium)
                }
                
                // Stats grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AppSpacing.md) {
                    ReportStatCard(title: L10n.shared.sessions, value: "\(report.totalSessions)", icon: "flame.fill", color: .orange)
                    ReportStatCard(title: L10n.shared.minutes, value: "\(report.totalMinutes)", icon: "clock.fill", color: .blue)
                    ReportStatCard(title: L10n.shared.totalScore, value: "\(report.totalScore)", icon: "star.fill", color: .yellow)
                    
                    if let favorite = report.favoriteActivity {
                        ReportStatCard(title: L10n.shared.favorite, value: favorite, icon: "heart.fill", color: .pink)
                    }
                }
                .padding(.horizontal, AppSpacing.md)
                
                // Daily chart
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text(L10n.shared.dailyActivity)
                        .font(AppTypography.headline)
                        .foregroundColor(textColor)
                    
                    DailyChart(data: report.dailyBreakdown)
                }
                .padding(AppSpacing.md)
                .background(cardBackground)
                .cornerRadius(AppRadius.large)
                .padding(.horizontal, AppSpacing.md)
                
                // Insights
                InsightsCard(report: report, colorScheme: colorScheme)
                    .padding(.horizontal, AppSpacing.md)
            }
            .padding(.bottom, AppSpacing.xxl)
        }
        .background(colorScheme == .dark ? AppColors.backgroundDark : AppColors.background)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var textColor: Color {
        colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary
    }
    
    private var cardBackground: Color {
        colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface
    }
}

struct ReportStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(AppTypography.title2)
                .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
            
            Text(title)
                .font(AppTypography.caption)
                .foregroundColor(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.md)
        .background(colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface)
        .cornerRadius(AppRadius.large)
    }
}

struct DailyChart: View {
    let data: [Int]
    let days = ["M", "T", "W", "T", "F", "S", "S"]
    
    var maxValue: Int {
        max(data.max() ?? 1, 1)
    }
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(0..<7, id: \.self) { index in
                VStack(spacing: 4) {
                    Text("\(data[index])")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(AppColors.textSecondary)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(ThemeColors.primary)
                        .frame(height: CGFloat(data[index]) / CGFloat(maxValue) * 80 + 4)
                    
                    Text(days[index])
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(AppColors.textSecondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 120)
    }
}

struct InsightsCard: View {
    let report: WeeklyReport
    let colorScheme: ColorScheme
    
    var insights: [String] {
        var results: [String] = []
        
        if report.totalSessions >= 7 {
            results.append(L10n.shared.insightAmazing)
        } else if report.totalSessions >= 5 {
            results.append(L10n.shared.insightGreatConsistency(report.totalSessions))
        } else if report.totalSessions >= 3 {
            results.append(L10n.shared.insightGoodStart)
        } else {
            results.append(L10n.shared.insightPracticeMore)
        }
        
        if report.improvementPercent > 20 {
            results.append(L10n.shared.insightImprovement(report.improvementPercent))
        } else if report.improvementPercent > 0 {
            results.append(L10n.shared.insightImproving)
        }
        
        if let favorite = report.favoriteActivity {
            results.append(L10n.shared.insightFavorite(favorite))
        }
        
        return results
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text(L10n.shared.insights)
                .font(AppTypography.headline)
                .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
            
            ForEach(insights, id: \.self) { insight in
                Text(insight)
                    .font(AppTypography.body)
                    .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.md)
        .background(colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface)
        .cornerRadius(AppRadius.large)
    }
}
