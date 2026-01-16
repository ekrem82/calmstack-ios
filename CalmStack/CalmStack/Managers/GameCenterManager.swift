//
//  GameCenterManager.swift
//  CalmStack
//
//  Game Center integration for leaderboards and achievements
//

import SwiftUI
import GameKit
import Combine

// MARK: - Game Center Manager
@MainActor
class GameCenterManager: NSObject, ObservableObject {
    static let shared = GameCenterManager()
    
    @Published var isAuthenticated = false
    @Published var localPlayer: GKLocalPlayer?
    @Published var showingLeaderboard = false
    @Published var showingAchievements = false
    
    // Leaderboard IDs
    static let highScoreLeaderboardID = "com.calmstack.highscore"
    static let totalLinesLeaderboardID = "com.calmstack.totallines"
    static let weeklyScoreLeaderboardID = "com.calmstack.weeklyscore"
    
    override init() {
        super.init()
    }
    
    // MARK: - Authentication
    func authenticate() {
        GKLocalPlayer.local.authenticateHandler = { [weak self] viewController, error in
            Task { @MainActor in
                if let error = error {
                    print("Game Center auth error: \(error.localizedDescription)")
                    self?.isAuthenticated = false
                    return
                }
                
                if GKLocalPlayer.local.isAuthenticated {
                    self?.isAuthenticated = true
                    self?.localPlayer = GKLocalPlayer.local
                    print("Game Center authenticated: \(GKLocalPlayer.local.displayName)")
                } else {
                    self?.isAuthenticated = false
                }
            }
        }
    }
    
    // MARK: - Leaderboard Submission
    func submitScore(_ score: Int, to leaderboardID: String) {
        guard isAuthenticated else { return }
        
        GKLeaderboard.submitScore(score, context: 0, player: GKLocalPlayer.local, leaderboardIDs: [leaderboardID]) { error in
            if let error = error {
                print("Failed to submit score: \(error.localizedDescription)")
            } else {
                print("Score \(score) submitted to \(leaderboardID)")
            }
        }
    }
    
    func submitHighScore(_ score: Int) {
        submitScore(score, to: Self.highScoreLeaderboardID)
    }
    
    func submitTotalLines(_ lines: Int) {
        submitScore(lines, to: Self.totalLinesLeaderboardID)
    }
    
    func submitWeeklyScore(_ score: Int) {
        submitScore(score, to: Self.weeklyScoreLeaderboardID)
    }
    
    // MARK: - Achievement Reporting
    func reportAchievement(id: String, percentComplete: Double) {
        guard isAuthenticated else { return }
        
        let achievement = GKAchievement(identifier: id)
        achievement.percentComplete = percentComplete
        achievement.showsCompletionBanner = true
        
        GKAchievement.report([achievement]) { error in
            if let error = error {
                print("Failed to report achievement: \(error.localizedDescription)")
            } else {
                print("Achievement \(id) reported: \(percentComplete)%")
            }
        }
    }
    
    func unlockAchievement(id: String) {
        reportAchievement(id: id, percentComplete: 100)
    }
    
    // MARK: - Sync Local Achievements with Game Center
    // TODO: Integrate with existing Achievements system
    func syncAchievements() {
        guard isAuthenticated else { return }
        // let localAchievements = AchievementsManager.shared.achievements
        // for achievement in localAchievements where achievement.isUnlocked {
        //     let gcID = "com.calmstack.achievement.\(achievement.id)"
        //     unlockAchievement(id: gcID)
        // }
    }
    
    // MARK: - Load Leaderboard
    func loadLeaderboard(id: String, completion: @escaping ([GKLeaderboard.Entry]?) -> Void) {
        guard isAuthenticated else {
            completion(nil)
            return
        }
        
        GKLeaderboard.loadLeaderboards(IDs: [id]) { leaderboards, error in
            guard let leaderboard = leaderboards?.first, error == nil else {
                completion(nil)
                return
            }
            
            leaderboard.loadEntries(for: .global, timeScope: .allTime, range: NSRange(location: 1, length: 25)) { localEntry, entries, count, error in
                Task { @MainActor in
                    completion(entries)
                }
            }
        }
    }
}

// MARK: - Game Center View Controller Representable
struct GameCenterView: UIViewControllerRepresentable {
    let viewController: GKGameCenterViewController
    
    func makeUIViewController(context: Context) -> GKGameCenterViewController {
        viewController.gameCenterDelegate = context.coordinator
        return viewController
    }
    
    func updateUIViewController(_ uiViewController: GKGameCenterViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, GKGameCenterControllerDelegate {
        func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
            gameCenterViewController.dismiss(animated: true)
        }
    }
}

// MARK: - Leaderboard Button View
struct LeaderboardButtonView: View {
    @ObservedObject var gameCenterManager: GameCenterManager
    @State private var showingSheet = false
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Button {
            if gameCenterManager.isAuthenticated {
                showingSheet = true
            } else {
                gameCenterManager.authenticate()
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "trophy.fill")
                    .foregroundColor(.yellow)
                Text(gameCenterManager.isAuthenticated ? "Leaderboard" : "Sign In")
                    .font(.system(size: 14, weight: .medium))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
            )
        }
        .sheet(isPresented: $showingSheet) {
            GameCenterView(viewController: GKGameCenterViewController(leaderboardID: GameCenterManager.highScoreLeaderboardID, playerScope: .global, timeScope: .allTime))
        }
    }
}

// MARK: - Game Center Card for Settings
struct GameCenterSettingsView: View {
    @ObservedObject var gameCenterManager: GameCenterManager
    @State private var showingLeaderboard = false
    @State private var showingAchievements = false
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: 12) {
            // Status
            HStack {
                Image(systemName: gameCenterManager.isAuthenticated ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(gameCenterManager.isAuthenticated ? .green : .red)
                
                VStack(alignment: .leading) {
                    Text("Game Center")
                        .font(.headline)
                    Text(gameCenterManager.isAuthenticated ?
                         (gameCenterManager.localPlayer?.displayName ?? "Connected") :
                         "Not Connected")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if !gameCenterManager.isAuthenticated {
                    Button("Connect") {
                        gameCenterManager.authenticate()
                    }
                    .buttonStyle(.bordered)
                }
            }
            
            if gameCenterManager.isAuthenticated {
                Divider()
                
                HStack {
                    Button {
                        showingLeaderboard = true
                    } label: {
                        Label("Leaderboard", systemImage: "trophy.fill")
                    }
                    .frame(maxWidth: .infinity)
                    
                    Button {
                        showingAchievements = true
                    } label: {
                        Label("Achievements", systemImage: "rosette")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.white)
        )
        .sheet(isPresented: $showingLeaderboard) {
            GameCenterView(viewController: GKGameCenterViewController(state: .leaderboards))
        }
        .sheet(isPresented: $showingAchievements) {
            GameCenterView(viewController: GKGameCenterViewController(state: .achievements))
        }
    }
}
