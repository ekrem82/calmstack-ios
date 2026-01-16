//
//  HealthKitManager.swift
//  CalmStack
//
//  HealthKit integration for mindfulness minutes tracking
//

import SwiftUI
import HealthKit
import Combine

// MARK: - HealthKit Manager
@MainActor
class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()
    
    private var healthStore: HKHealthStore?
    
    @Published var isAuthorized: Bool = false
    @Published var todayMindfulMinutes: Double = 0
    @Published var weeklyMindfulMinutes: Double = 0
    
    private var mindfulType: HKCategoryType?
    
    init() {
        // Only initialize HealthKit if available
        if HKHealthStore.isHealthDataAvailable() {
            healthStore = HKHealthStore()
            mindfulType = HKObjectType.categoryType(forIdentifier: .mindfulSession)
            checkAuthorizationStatus()
        }
    }
    
    // MARK: - Authorization
    var isHealthKitAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }
    
    func requestAuthorization() async -> Bool {
        guard isHealthKitAvailable, let store = healthStore, let type = mindfulType else { return false }
        
        let typesToWrite: Set<HKSampleType> = [type]
        let typesToRead: Set<HKObjectType> = [type]
        
        do {
            try await store.requestAuthorization(toShare: typesToWrite, read: typesToRead)
            await MainActor.run {
                self.isAuthorized = true
            }
            await fetchTodayMindfulMinutes()
            await fetchWeeklyMindfulMinutes()
            return true
        } catch {
            print("HealthKit authorization failed: \(error)")
            return false
        }
    }
    
    private func checkAuthorizationStatus() {
        guard isHealthKitAvailable, let store = healthStore, let type = mindfulType else { return }
        
        let status = store.authorizationStatus(for: type)
        isAuthorized = status == .sharingAuthorized
        
        if isAuthorized {
            Task {
                await fetchTodayMindfulMinutes()
                await fetchWeeklyMindfulMinutes()
            }
        }
    }
    
    // MARK: - Save Mindful Session
    func saveMindfulSession(duration: TimeInterval, startDate: Date? = nil) async -> Bool {
        guard let store = healthStore, let type = mindfulType else { return false }
        
        // Request authorization if not already authorized
        if !isAuthorized {
            let authorized = await requestAuthorization()
            if !authorized { return false }
        }
        
        let start = startDate ?? Date().addingTimeInterval(-duration)
        let end = start.addingTimeInterval(duration)
        
        let sample = HKCategorySample(
            type: type,
            value: HKCategoryValue.notApplicable.rawValue,
            start: start,
            end: end
        )
        
        do {
            try await store.save(sample)
            await fetchTodayMindfulMinutes()
            await fetchWeeklyMindfulMinutes()
            return true
        } catch {
            print("Failed to save mindful session: \(error)")
            return false
        }
    }
    
    // MARK: - Fetch Data
    func fetchTodayMindfulMinutes() async {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: endOfDay,
            options: .strictStartDate
        )
        
        let minutes = await calculateMindfulMinutes(predicate: predicate)
        
        await MainActor.run {
            self.todayMindfulMinutes = minutes
        }
    }
    
    func fetchWeeklyMindfulMinutes() async {
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date()))!
        let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek)!
        
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfWeek,
            end: endOfWeek,
            options: .strictStartDate
        )
        
        let minutes = await calculateMindfulMinutes(predicate: predicate)
        
        await MainActor.run {
            self.weeklyMindfulMinutes = minutes
        }
    }
    
    private func calculateMindfulMinutes(predicate: NSPredicate) async -> Double {
        guard let store = healthStore, let type = mindfulType else { return 0 }
        
        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: type,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: nil
            ) { _, samples, error in
                guard error == nil, let samples = samples as? [HKCategorySample] else {
                    continuation.resume(returning: 0)
                    return
                }
                
                let totalSeconds = samples.reduce(0) { result, sample in
                    result + sample.endDate.timeIntervalSince(sample.startDate)
                }
                
                continuation.resume(returning: totalSeconds / 60)
            }
            
            store.execute(query)
        }
    }
}

// MARK: - HealthKit Settings View
struct HealthKitSettingsView: View {
    @StateObject private var healthKit = HealthKitManager.shared
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: AppSpacing.md) {
            HStack {
                Image(systemName: "heart.fill")
                    .font(.title2)
                    .foregroundColor(.red)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.shared.healthKit)
                        .font(AppTypography.headline)
                        .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                    
                    Text(L10n.shared.healthKitDescription)
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Spacer()
                
                if healthKit.isAuthorized {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                } else {
                    Button(L10n.shared.connect) {
                        Task {
                            await healthKit.requestAuthorization()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(ThemeColors.primary)
                }
            }
            
            if healthKit.isAuthorized {
                HStack(spacing: AppSpacing.lg) {
                    StatBox(
                        title: L10n.shared.today,
                        value: "\(Int(healthKit.todayMindfulMinutes))",
                        unit: L10n.shared.minutes,
                        colorScheme: colorScheme
                    )
                    
                    StatBox(
                        title: L10n.shared.thisWeek,
                        value: "\(Int(healthKit.weeklyMindfulMinutes))",
                        unit: L10n.shared.minutes,
                        colorScheme: colorScheme
                    )
                }
            }
        }
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.large)
                .fill(colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface)
        )
    }
}

// MARK: - Stat Box
private struct StatBox: View {
    let title: String
    let value: String
    let unit: String
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(AppTypography.caption)
                .foregroundColor(AppColors.textSecondary)
            
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                
                Text(unit)
                    .font(AppTypography.caption)
                    .foregroundColor(AppColors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.medium)
                .fill(ThemeColors.primary.opacity(0.1))
        )
    }
}
