//
//  UserProfile.swift
//  CalmStack
//
//  User personalization and profile system
//

import SwiftUI
import Combine

// MARK: - User Profile Manager
class UserProfileManager: ObservableObject {
    static let shared = UserProfileManager()
    
    @Published var userName: String {
        didSet { UserDefaults.standard.set(userName, forKey: "userName") }
    }
    
    @Published var selectedAvatar: String {
        didSet { UserDefaults.standard.set(selectedAvatar, forKey: "userAvatar") }
    }
    
    @Published var dailyGoalMinutes: Int {
        didSet { UserDefaults.standard.set(dailyGoalMinutes, forKey: "dailyGoal") }
    }
    
    @Published var preferredMode: PreferredMode {
        didSet { UserDefaults.standard.set(preferredMode.rawValue, forKey: "preferredMode") }
    }
    
    @Published var focusReminders: Bool {
        didSet { UserDefaults.standard.set(focusReminders, forKey: "focusReminders") }
    }
    
    @Published var morningReminderTime: Date {
        didSet { UserDefaults.standard.set(morningReminderTime, forKey: "morningReminder") }
    }
    
    @Published var eveningReminderTime: Date {
        didSet { UserDefaults.standard.set(eveningReminderTime, forKey: "eveningReminder") }
    }
    
    let availableAvatars = [
        "🧠", "🌿", "⚡", "🎯", "✨", "🌸", 
        "🦋", "🌊", "🔥", "💎", "🌙", "☀️"
    ]
    
    init() {
        self.userName = UserDefaults.standard.string(forKey: "userName") ?? ""
        self.selectedAvatar = UserDefaults.standard.string(forKey: "userAvatar") ?? "🧠"
        self.dailyGoalMinutes = UserDefaults.standard.object(forKey: "dailyGoal") as? Int ?? 15
        
        let modeRaw = UserDefaults.standard.string(forKey: "preferredMode") ?? "balanced"
        self.preferredMode = PreferredMode(rawValue: modeRaw) ?? .balanced
        
        self.focusReminders = UserDefaults.standard.object(forKey: "focusReminders") as? Bool ?? false
        self.morningReminderTime = UserDefaults.standard.object(forKey: "morningReminder") as? Date ?? Calendar.current.date(from: DateComponents(hour: 9, minute: 0))!
        self.eveningReminderTime = UserDefaults.standard.object(forKey: "eveningReminder") as? Date ?? Calendar.current.date(from: DateComponents(hour: 20, minute: 0))!
    }
    
    var hasSetupProfile: Bool {
        !userName.isEmpty
    }
    
    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let name = userName.isEmpty ? "" : ", \(userName)"
        
        // Night: 22:00 - 04:59
        if hour >= 22 || hour < 5 {
            return "\(L10n.shared.goodNight)\(name)! 🌙"
        }
        // Morning: 05:00 - 11:59
        else if hour < 12 {
            return "\(L10n.shared.goodMorning)\(name)! 🌅"
        }
        // Afternoon: 12:00 - 16:59
        else if hour < 17 {
            return "\(L10n.shared.goodAfternoon)\(name)! ☀️"
        }
        // Evening: 17:00 - 21:59
        else {
            return "\(L10n.shared.goodEvening)\(name)! 🌆"
        }
    }
    
    var dailyRecommendation: SessionRecommendation {
        let hour = Calendar.current.component(.hour, from: Date())
        
        if hour >= 6 && hour < 10 {
            return SessionRecommendation(
                title: L10n.shared.morningActivation,
                description: L10n.shared.morningActivationDesc,
                suggestedMode: .game,
                exercises: [L10n.shared.reactionTap, L10n.shared.colorMatch],
                icon: "sunrise.fill",
                color: .orange
            )
        } else if hour >= 10 && hour < 14 {
            return SessionRecommendation(
                title: L10n.shared.peakFocusTime,
                description: L10n.shared.peakFocusTimeDesc,
                suggestedMode: .game,
                exercises: [L10n.shared.blockPuzzle, L10n.shared.mathSprint],
                icon: "bolt.fill",
                color: AppColors.gameMode
            )
        } else if hour >= 14 && hour < 17 {
            return SessionRecommendation(
                title: L10n.shared.afternoonReset,
                description: L10n.shared.afternoonResetDesc,
                suggestedMode: .calm,
                exercises: [L10n.shared.visualBreathing, L10n.shared.focusNarrowing],
                icon: "leaf.fill",
                color: AppColors.calmMode
            )
        } else if hour >= 17 && hour < 21 {
            return SessionRecommendation(
                title: L10n.shared.eveningWindDown,
                description: L10n.shared.eveningWindDownDesc,
                suggestedMode: .calm,
                exercises: [L10n.shared.attentionCooldown, L10n.shared.cognitiveReset],
                icon: "moon.stars.fill",
                color: .purple
            )
        } else {
            return SessionRecommendation(
                title: L10n.shared.nightCalm,
                description: L10n.shared.nightCalmDesc,
                suggestedMode: .calm,
                exercises: [L10n.shared.visualBreathing],
                icon: "moon.zzz.fill",
                color: .indigo
            )
        }
    }
}

// MARK: - Supporting Types
enum PreferredMode: String, CaseIterable {
    case calm = "calm"
    case game = "game"
    case balanced = "balanced"
    
    var displayName: String {
        switch self {
        case .calm: return "Calm Focus"
        case .game: return "Active Games"
        case .balanced: return "Balanced Mix"
        }
    }
    
    var icon: String {
        switch self {
        case .calm: return "leaf.fill"
        case .game: return "bolt.fill"
        case .balanced: return "yin.yang"
        }
    }
}

struct SessionRecommendation {
    let title: String
    let description: String
    let suggestedMode: SessionMode
    let exercises: [String]
    let icon: String
    let color: Color
}

enum SessionMode {
    case calm, game
}

// MARK: - Profile Setup View
struct ProfileSetupView: View {
    @ObservedObject var profileManager: UserProfileManager
    @Environment(\.colorScheme) var colorScheme
    @Binding var isPresented: Bool
    
    @State private var tempName = ""
    @State private var tempAvatar = "🧠"
    @State private var tempGoal = 15
    @State private var currentStep = 0
    
    let goalOptions = [5, 10, 15, 20, 30, 45, 60]
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: colorScheme == .dark
                    ? [Color(red: 0.08, green: 0.1, blue: 0.18), Color(red: 0.05, green: 0.07, blue: 0.12)]
                    : [Color(red: 0.95, green: 0.97, blue: 1.0), Color(red: 0.9, green: 0.94, blue: 0.98)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 32) {
                // Progress dots
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .fill(i <= currentStep ? ThemeColors.primary : Color.gray.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.top, 20)
                
                Spacer()
                
                // Step content
                switch currentStep {
                case 0:
                    nameStep
                case 1:
                    avatarStep
                case 2:
                    goalStep
                default:
                    EmptyView()
                }
                
                Spacer()
                
                // Continue button
                Button(currentStep == 2 ? L10n.shared.letsBegin : L10n.shared.continueButton) {
                    if currentStep < 2 {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            currentStep += 1
                        }
                    } else {
                        saveProfile()
                    }
                }
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    LinearGradient(
                        colors: [ThemeColors.primary, ThemeColors.secondary],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: ThemeColors.primary.opacity(0.4), radius: 12, y: 6)
                .padding(.horizontal, 24)
                .disabled(currentStep == 0 && tempName.isEmpty)
                .opacity(currentStep == 0 && tempName.isEmpty ? 0.6 : 1)
                
                // Skip option
                if currentStep == 0 {
                    Button(L10n.shared.skipForNow) {
                        saveProfile()
                    }
                    .font(.system(size: 14))
                    .foregroundColor(AppColors.textSecondary)
                }
                
                Spacer().frame(height: 20)
            }
        }
    }
    
    // MARK: - Step Views
    private var nameStep: some View {
        VStack(spacing: 24) {
            Text("👋")
                .font(.system(size: 60))
            
            Text(L10n.shared.whatShouldWeCallYou)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(colorScheme == .dark ? .white : AppColors.textPrimary)
            
            TextField(L10n.shared.yourName, text: $tempName)
                .font(.system(size: 20))
                .multilineTextAlignment(.center)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.white)
                )
                .padding(.horizontal, 40)
        }
    }
    
    private var avatarStep: some View {
        VStack(spacing: 24) {
            Text(tempAvatar)
                .font(.system(size: 80))
            
            Text(L10n.shared.chooseYourAvatar)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(colorScheme == .dark ? .white : AppColors.textPrimary)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 16) {
                ForEach(profileManager.availableAvatars, id: \.self) { avatar in
                    Button(action: { tempAvatar = avatar }) {
                        Text(avatar)
                            .font(.system(size: 36))
                            .frame(width: 54, height: 54)
                            .background(
                                Circle()
                                    .fill(tempAvatar == avatar 
                                        ? ThemeColors.primary.opacity(0.2) 
                                        : (colorScheme == .dark ? Color.white.opacity(0.1) : Color.gray.opacity(0.1)))
                            )
                            .overlay(
                                Circle()
                                    .stroke(tempAvatar == avatar ? ThemeColors.primary : Color.clear, lineWidth: 2)
                            )
                    }
                }
            }
            .padding(.horizontal, 24)
        }
    }
    
    private var goalStep: some View {
        VStack(spacing: 24) {
            Text("🎯")
                .font(.system(size: 60))
            
            Text(L10n.shared.dailyGoal)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(colorScheme == .dark ? .white : AppColors.textPrimary)
            
            Text(L10n.shared.howManyMinutesPerDay)
                .font(.system(size: 16))
                .foregroundColor(AppColors.textSecondary)
            
            HStack(spacing: 12) {
                ForEach(goalOptions, id: \.self) { mins in
                    Button(action: { tempGoal = mins }) {
                        Text("\(mins)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(tempGoal == mins ? .white : (colorScheme == .dark ? .white : AppColors.textPrimary))
                            .frame(width: 44, height: 44)
                            .background(
                                Circle()
                                    .fill(tempGoal == mins ? ThemeColors.primary : (colorScheme == .dark ? Color.white.opacity(0.1) : Color.gray.opacity(0.1)))
                            )
                    }
                }
            }
            
            Text("\(tempGoal) \(L10n.shared.minutesDaily)")
                .font(.system(size: 14))
                .foregroundColor(AppColors.textSecondary)
        }
    }
    
    private func saveProfile() {
        profileManager.userName = tempName
        profileManager.selectedAvatar = tempAvatar
        profileManager.dailyGoalMinutes = tempGoal
        
        withAnimation {
            isPresented = false
        }
    }
}

// MARK: - Session Recommendation Card
struct SessionRecommendationCard: View {
    let recommendation: SessionRecommendation
    let onStart: () -> Void
    @Environment(\.colorScheme) var colorScheme
    
    @State private var isAnimating = false
    
    var body: some View {
        Button(action: onStart) {
            HStack(spacing: 16) {
                // Icon with glow
                ZStack {
                    Circle()
                        .fill(recommendation.color.opacity(0.2))
                        .frame(width: 56, height: 56)
                        .scaleEffect(isAnimating ? 1.1 : 1.0)
                    
                    Image(systemName: recommendation.icon)
                        .font(.system(size: 24))
                        .foregroundColor(recommendation.color)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(recommendation.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? .white : AppColors.textPrimary)
                    
                    Text(recommendation.description)
                        .font(.system(size: 13))
                        .foregroundColor(AppColors.textSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(recommendation.color.opacity(0.7))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                recommendation.color.opacity(colorScheme == .dark ? 0.15 : 0.08),
                                recommendation.color.opacity(colorScheme == .dark ? 0.05 : 0.02)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(recommendation.color.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Daily Progress Ring
struct DailyProgressRing: View {
    let currentMinutes: Int
    let goalMinutes: Int
    let colorScheme: ColorScheme
    
    private var progress: Double {
        min(Double(currentMinutes) / Double(goalMinutes), 1.0)
    }
    
    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(
                    colorScheme == .dark ? Color.white.opacity(0.1) : Color.gray.opacity(0.15),
                    lineWidth: 8
                )
            
            // Progress ring
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    LinearGradient(
                        colors: [ThemeColors.primary, AppColors.calmMode],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 1), value: progress)
            
            // Center content
            VStack(spacing: 2) {
                Text("\(currentMinutes)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(colorScheme == .dark ? .white : AppColors.textPrimary)
                
                Text("/ \(goalMinutes) min")
                    .font(.system(size: 11))
                    .foregroundColor(AppColors.textSecondary)
            }
        }
        .frame(width: 80, height: 80)
    }
}
