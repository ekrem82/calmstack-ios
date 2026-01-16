//
//  DailyTasksManager.swift
//  CalmStack
//
//  Daily tasks system for engagement and rewards
//

import SwiftUI
import Combine

// MARK: - Task Types
enum DailyTaskType: String, CaseIterable, Codable {
    case clearLines = "clear_lines"
    case playGames = "play_games"
    case scorePoints = "score_points"
    case useAbility = "use_ability"
    case playMinutes = "play_minutes"
    
    var icon: String {
        switch self {
        case .clearLines: return "square.stack.3d.up"
        case .playGames: return "gamecontroller.fill"
        case .scorePoints: return "star.fill"
        case .useAbility: return "bolt.fill"
        case .playMinutes: return "clock.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .clearLines: return .blue
        case .playGames: return .green
        case .scorePoints: return .orange
        case .useAbility: return .purple
        case .playMinutes: return .cyan
        }
    }
}

// MARK: - Daily Task Model
struct DailyTask: Identifiable, Codable {
    let id: UUID
    let type: DailyTaskType
    let title: String
    let description: String
    let targetValue: Int
    var currentValue: Int
    let rewardLives: Int
    let rewardCoins: Int
    var isCompleted: Bool
    var isClaimed: Bool
    
    var progress: Double {
        min(Double(currentValue) / Double(targetValue), 1.0)
    }
    
    init(type: DailyTaskType, title: String, description: String, targetValue: Int, rewardLives: Int = 1, rewardCoins: Int = 10) {
        self.id = UUID()
        self.type = type
        self.title = title
        self.description = description
        self.targetValue = targetValue
        self.currentValue = 0
        self.rewardLives = rewardLives
        self.rewardCoins = rewardCoins
        self.isCompleted = false
        self.isClaimed = false
    }
}

// MARK: - Daily Tasks Manager
@MainActor
class DailyTasksManager: ObservableObject {
    static let shared = DailyTasksManager()
    
    @Published var tasks: [DailyTask] = []
    @Published var lastResetDate: Date
    @Published var coins: Int {
        didSet {
            UserDefaults.standard.set(coins, forKey: "userCoins")
        }
    }
    
    private let tasksKey = "dailyTasks"
    private let lastResetKey = "lastTasksResetDate"
    
    init() {
        self.coins = UserDefaults.standard.integer(forKey: "userCoins")
        self.lastResetDate = UserDefaults.standard.object(forKey: lastResetKey) as? Date ?? Date.distantPast
        
        loadTasks()
        checkAndResetIfNeeded()
    }
    
    // MARK: - Task Generation
    private func generateDailyTasks() -> [DailyTask] {
        return [
            DailyTask(
                type: .clearLines,
                title: "Line Master",
                description: "Clear 20 lines",
                targetValue: 20,
                rewardLives: 1,
                rewardCoins: 15
            ),
            DailyTask(
                type: .playGames,
                title: "Active Player",
                description: "Play 3 games",
                targetValue: 3,
                rewardLives: 1,
                rewardCoins: 10
            ),
            DailyTask(
                type: .scorePoints,
                title: "Score Hunter",
                description: "Earn 500 points total",
                targetValue: 500,
                rewardLives: 1,
                rewardCoins: 20
            ),
            DailyTask(
                type: .playMinutes,
                title: "Time Spent",
                description: "Play for 10 minutes",
                targetValue: 10,
                rewardLives: 2,
                rewardCoins: 25
            ),
            DailyTask(
                type: .clearLines,
                title: "Combo King",
                description: "Clear 5 lines in one game",
                targetValue: 5,
                rewardLives: 1,
                rewardCoins: 15
            )
        ]
    }
    
    // MARK: - Persistence
    private func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: tasksKey),
           let decoded = try? JSONDecoder().decode([DailyTask].self, from: data) {
            tasks = decoded
        }
    }
    
    private func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: tasksKey)
        }
    }
    
    // MARK: - Reset Check
    private func checkAndResetIfNeeded() {
        let calendar = Calendar.current
        if !calendar.isDateInToday(lastResetDate) {
            resetTasks()
        }
    }
    
    private func resetTasks() {
        tasks = generateDailyTasks()
        lastResetDate = Date()
        UserDefaults.standard.set(lastResetDate, forKey: lastResetKey)
        saveTasks()
    }
    
    // MARK: - Progress Updates
    func updateProgress(for type: DailyTaskType, amount: Int) {
        for i in 0..<tasks.count {
            if tasks[i].type == type && !tasks[i].isCompleted {
                tasks[i].currentValue += amount
                if tasks[i].currentValue >= tasks[i].targetValue {
                    tasks[i].isCompleted = true
                    SoundManager.shared.onSuccess()
                }
            }
        }
        saveTasks()
    }
    
    func claimReward(for taskId: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == taskId }),
              tasks[index].isCompleted,
              !tasks[index].isClaimed else { return }
        
        let task = tasks[index]
        
        // Add rewards
        coins += task.rewardCoins
        LivesManager.shared.addBonusLives(task.rewardLives)
        
        tasks[index].isClaimed = true
        saveTasks()
        
        SoundManager.shared.onSuccess()
    }
    
    // MARK: - Computed Properties
    var completedCount: Int {
        tasks.filter { $0.isCompleted }.count
    }
    
    var allCompleted: Bool {
        tasks.allSatisfy { $0.isCompleted }
    }
    
    var allClaimed: Bool {
        tasks.allSatisfy { $0.isClaimed }
    }
    
    var unclaimedCount: Int {
        tasks.filter { $0.isCompleted && !$0.isClaimed }.count
    }
}

// MARK: - Daily Tasks View
struct DailyTasksView: View {
    @ObservedObject var tasksManager: DailyTasksManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Header Stats
                    headerView
                    
                    // Tasks List
                    ForEach(tasksManager.tasks) { task in
                        TaskCardView(task: task) {
                            tasksManager.claimReward(for: task.id)
                        }
                    }
                }
                .padding()
            }
            .background(colorScheme == .dark ? Color.black : Color(.systemGroupedBackground))
            .navigationTitle("Daily Tasks")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
    
    private var headerView: some View {
        HStack(spacing: 20) {
            // Completed count
            VStack {
                Text("\(tasksManager.completedCount)/\(tasksManager.tasks.count)")
                    .font(.system(size: 24, weight: .bold))
                Text("Completed")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
                .frame(height: 40)
            
            // Coins
            VStack {
                HStack(spacing: 4) {
                    Image(systemName: "dollarsign.circle.fill")
                        .foregroundColor(.yellow)
                    Text("\(tasksManager.coins)")
                        .font(.system(size: 24, weight: .bold))
                }
                Text("Coins")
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
}

// MARK: - Task Card View
struct TaskCardView: View {
    let task: DailyTask
    let onClaim: () -> Void
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                // Icon
                ZStack {
                    Circle()
                        .fill(task.type.color.opacity(0.2))
                        .frame(width: 44, height: 44)
                    Image(systemName: task.type.icon)
                        .font(.system(size: 20))
                        .foregroundColor(task.type.color)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.title)
                        .font(.headline)
                    Text(task.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Reward or Claim button
                if task.isClaimed {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.green)
                } else if task.isCompleted {
                    Button(action: onClaim) {
                        Text("Claim")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(task.type.color)
                            .cornerRadius(20)
                    }
                } else {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("+\(task.rewardLives)❤️")
                            .font(.caption)
                        Text("+\(task.rewardCoins)🪙")
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                }
            }
            
            // Progress bar
            if !task.isClaimed {
                VStack(alignment: .leading, spacing: 4) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.gray.opacity(0.2))
                            RoundedRectangle(cornerRadius: 4)
                                .fill(task.isCompleted ? Color.green : task.type.color)
                                .frame(width: geo.size.width * task.progress)
                        }
                    }
                    .frame(height: 8)
                    
                    Text("\(task.currentValue)/\(task.targetValue)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.white)
        )
    }
}
