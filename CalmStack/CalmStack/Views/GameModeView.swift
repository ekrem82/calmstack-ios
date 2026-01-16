//
//  GameModeView.swift
//  CalmStack
//
//  Game Mode with all cognitive performance challenges
//

import SwiftUI

// Extended game types
enum ExtendedGameType: String, CaseIterable, Identifiable {
    case reactionTap = "Reaction"
    case patternRecall = "Pattern"
    case visualTracking = "Tracking"
    case blockPuzzle = "Puzzle"
    case colorMatch = "Color"
    case mathSprint = "Math"
    case wordFocus = "Words"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .reactionTap: return L10n.shared.reactionTap
        case .patternRecall: return L10n.shared.patternRecall
        case .visualTracking: return L10n.shared.visualTracking
        case .blockPuzzle: return L10n.shared.blockPuzzle
        case .colorMatch: return L10n.shared.colorMatch
        case .mathSprint: return L10n.shared.mathSprint
        case .wordFocus: return L10n.shared.wordFocus
        }
    }
    
    var description: String {
        switch self {
        case .reactionTap: return L10n.shared.reactionTapDesc
        case .patternRecall: return L10n.shared.patternRecallDesc
        case .visualTracking: return L10n.shared.visualTrackingDesc
        case .blockPuzzle: return L10n.shared.blockPuzzleDesc
        case .colorMatch: return L10n.shared.colorMatchDesc
        case .mathSprint: return L10n.shared.mathSprintDesc
        case .wordFocus: return L10n.shared.wordFocusDesc
        }
    }
    
    var icon: String {
        switch self {
        case .reactionTap: return "hand.tap"
        case .patternRecall: return "square.grid.3x3"
        case .visualTracking: return "eye"
        case .blockPuzzle: return "square.stack.3d.up"
        case .colorMatch: return "paintpalette"
        case .mathSprint: return "function"
        case .wordFocus: return "textformat.abc"
        }
    }
    
    var color: Color {
        switch self {
        case .reactionTap: return .orange
        case .patternRecall: return .blue
        case .visualTracking: return .green
        case .blockPuzzle: return .purple
        case .colorMatch: return .pink
        case .mathSprint: return .teal
        case .wordFocus: return .indigo
        }
    }
}

struct GameModeView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var livesManager: LivesManager
    @EnvironmentObject var adManager: AdManager
    @Environment(\.colorScheme) var colorScheme
    @State private var selectedGame: ExtendedGameType?
    @State private var pendingGame: ExtendedGameType?
    @State private var showNoLivesAlert = false
    
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: AppSpacing.lg) {
                    // Lives display
                    LivesDisplayView(livesManager: livesManager)
                        .padding(.top, AppSpacing.md)
                    
                    // Header
                    VStack(spacing: AppSpacing.sm) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 40))
                            .foregroundColor(AppColors.gameMode)
                        
                        Text(L10n.shared.gameMode)
                            .font(AppTypography.title1)
                            .foregroundColor(textColor)
                        
                        Text(L10n.shared.focusChallenges)
                            .font(AppTypography.subheadline)
                            .foregroundColor(AppColors.textSecondary)
                    }
                    .padding(.top, AppSpacing.sm)
                    
                    // Game grid
                    LazyVGrid(columns: columns, spacing: AppSpacing.md) {
                        ForEach(ExtendedGameType.allCases) { game in
                            GameGridCard(
                                game: game,
                                colorScheme: colorScheme,
                                onSelect: { attemptToPlay(game) }
                            )
                        }
                    }
                    .padding(.horizontal, AppSpacing.md)
                }
                .padding(.bottom, AppSpacing.xxl)
            }
            .background(backgroundColor)
            .navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(item: $selectedGame) { game in
                gameView(for: game)
            }
            
            // No lives overlay
            if showNoLivesAlert {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .onTapGesture { showNoLivesAlert = false }
                
                NoLivesAlertView(
                    livesManager: livesManager,
                    onWatchAd: {
                        livesManager.watchAdForLife(adManager: adManager) { success in
                            if success {
                                showNoLivesAlert = false
                                // Start the pending game
                                if let game = pendingGame {
                                    if livesManager.useLife() {
                                        selectedGame = game
                                    }
                                }
                            }
                        }
                    },
                    onDismiss: { showNoLivesAlert = false }
                )
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: showNoLivesAlert)
    }
    
    private func attemptToPlay(_ game: ExtendedGameType) {
        if livesManager.hasLives {
            if livesManager.useLife() {
                selectedGame = game
            }
        } else {
            pendingGame = game
            showNoLivesAlert = true
        }
    }
    
    @ViewBuilder
    private func gameView(for game: ExtendedGameType) -> some View {
        switch game {
        case .reactionTap:
            ReactionTapGameView()
        case .patternRecall:
            PatternRecallGameView()
        case .visualTracking:
            VisualTrackingGameView()
        case .blockPuzzle:
            BlockPuzzleGameView()
        case .colorMatch:
            ColorMatchGameView()
        case .mathSprint:
            MathSprintGameView()
        case .wordFocus:
            WordFocusGameView()
        }
    }
    
    private var backgroundColor: Color {
        colorScheme == .dark ? AppColors.backgroundDark : AppColors.background
    }
    
    private var textColor: Color {
        colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary
    }
}

struct GameGridCard: View {
    let game: ExtendedGameType
    let colorScheme: ColorScheme
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: AppSpacing.md) {
                ZStack {
                    Circle()
                        .fill(game.color.opacity(0.15))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: game.icon)
                        .font(.system(size: 26))
                        .foregroundColor(game.color)
                }
                
                VStack(spacing: 4) {
                    Text(game.title)
                        .font(AppTypography.headline)
                        .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                    
                    Text(game.description)
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(AppSpacing.md)
            .background(colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface)
            .cornerRadius(AppRadius.large)
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.3 : 0.06), radius: 8, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Reaction Tap Game (keeping original)
struct ReactionTapGameView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var adManager: AdManager
    
    @State private var gameState: SimpleGameState = .ready
    @State private var reactionTimes: [Int] = []
    @State private var showTarget = false
    @State private var targetAppearTime: Date?
    @State private var roundCount = 0
    @State private var tooEarly = false
    
    let totalRounds = 5
    
    var body: some View {
        ZStack {
            backgroundColor
            
            VStack(spacing: AppSpacing.xl) {
                GameHeader(title: L10n.shared.reactionTap, onClose: { dismiss() })
                
                Spacer()
                
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.xlarge)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 300)
                    
                    if gameState == .ready {
                        VStack(spacing: AppSpacing.md) {
                            Text(L10n.shared.tapWhenGreen)
                                .font(AppTypography.headline)
                                .foregroundColor(.white)
                            
                            Button(L10n.shared.start) {
                                startGame()
                            }
                            .buttonStyle(PrimaryButtonStyle(color: AppColors.gameMode))
                            .frame(width: 150)
                        }
                    } else if gameState == .playing {
                        Circle()
                            .fill(showTarget ? Color.green : Color.red)
                            .frame(width: 120, height: 120)
                            .onTapGesture {
                                handleTap()
                            }
                        
                        if tooEarly {
                            Text(L10n.shared.tooEarly)
                                .font(AppTypography.title3)
                                .foregroundColor(.red)
                                .offset(y: 80)
                        }
                    } else if gameState == .finished {
                        GameResultView(
                            title: L10n.shared.averageReaction,
                            value: "\(averageReaction) ms",
                            onRestart: { startGame() },
                            onWatchAd: { watchAdForRetry() },
                            onDone: { saveAndDismiss() }
                        )
                    }
                }
                .padding(.horizontal, AppSpacing.md)
                
                Text("\(L10n.shared.roundText) \(roundCount)/\(totalRounds)")
                    .font(AppTypography.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                
                Spacer()
            }
        }
    }
    
    private var backgroundColor: some View {
        LinearGradient(
            colors: [AppColors.gameMode.opacity(0.8), AppColors.gameMode],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    private var averageReaction: Int {
        guard !reactionTimes.isEmpty else { return 0 }
        return reactionTimes.reduce(0, +) / reactionTimes.count
    }
    
    private func startGame() {
        gameState = .playing
        roundCount = 0
        reactionTimes = []
        nextRound()
    }
    
    private func nextRound() {
        guard roundCount < totalRounds else {
            gameState = .finished
            return
        }
        
        roundCount += 1
        showTarget = false
        tooEarly = false
        
        Task {
            let delay = Double.random(in: 1.5...3.5)
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            
            if gameState == .playing {
                targetAppearTime = Date()
                showTarget = true
            }
        }
    }
    
    private func handleTap() {
        if showTarget, let appearTime = targetAppearTime {
            let reactionMs = Int(Date().timeIntervalSince(appearTime) * 1000)
            reactionTimes.append(reactionMs)
            showTarget = false
            
            Task {
                try? await Task.sleep(nanoseconds: 500_000_000)
                nextRound()
            }
        } else {
            tooEarly = true
        }
    }
    
    private func watchAdForRetry() {
        adManager.showRewardedAd { success, _ in
            if success {
                startGame()
            }
        }
    }
    
    private func saveAndDismiss() {
        let result = SessionResult(
            mode: .game,
            exerciseType: "Reaction Tap",
            score: max(0, 500 - averageReaction),
            duration: totalRounds * 3,
            accuracy: nil
        )
        appState.saveSession(result)
        dismiss()
    }
}

// MARK: - Pattern Recall Game
struct PatternRecallGameView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var adManager: AdManager
    
    @State private var gameState: SimpleGameState = .ready
    @State private var pattern: [Int] = []
    @State private var userPattern: [Int] = []
    @State private var highlightedCell: Int?
    @State private var level = 1
    @State private var isShowingPattern = false
    
    let gridSize = 9
    
    var body: some View {
        ZStack {
            backgroundColor
            
            VStack(spacing: AppSpacing.xl) {
                GameHeader(title: L10n.shared.patternRecall, onClose: { dismiss() })
                
                Text("\(L10n.shared.level) \(level)")
                    .font(AppTypography.title2)
                    .foregroundColor(.white)
                
                Spacer()
                
                if gameState == .ready {
                    VStack(spacing: AppSpacing.md) {
                        Text(L10n.shared.rememberThePattern)
                            .font(AppTypography.headline)
                            .foregroundColor(.white)
                        
                        Button(L10n.shared.start) { startGame() }
                            .buttonStyle(PrimaryButtonStyle(color: AppColors.gameMode))
                            .frame(width: 150)
                    }
                } else if gameState == .playing {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                        ForEach(0..<gridSize, id: \.self) { index in
                            Rectangle()
                                .fill(cellColor(for: index))
                                .frame(height: 90)
                                .cornerRadius(AppRadius.medium)
                                .onTapGesture {
                                    if !isShowingPattern {
                                        handleCellTap(index)
                                    }
                                }
                        }
                    }
                    .padding(.horizontal, AppSpacing.xl)
                    
                    Text(isShowingPattern ? L10n.shared.watchPhase : L10n.shared.yourTurn)
                        .font(AppTypography.headline)
                        .foregroundColor(.white.opacity(0.8))
                } else if gameState == .finished {
                    GameResultView(
                        title: L10n.shared.bestLevel,
                        value: "\(level)",
                        onRestart: { startGame() },
                        onWatchAd: { watchAdForRetry() },
                        onDone: { saveAndDismiss() }
                    )
                }
                
                Spacer()
            }
        }
    }
    
    private var backgroundColor: some View {
        LinearGradient(
            colors: [AppColors.gameMode.opacity(0.8), AppColors.gameMode],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    private func cellColor(for index: Int) -> Color {
        highlightedCell == index ? Color.white : Color.white.opacity(0.2)
    }
    
    private func startGame() {
        level = 1
        gameState = .playing
        generatePattern()
    }
    
    private func generatePattern() {
        pattern = (0..<(level + 2)).map { _ in Int.random(in: 0..<gridSize) }
        userPattern = []
        showPattern()
    }
    
    private func showPattern() {
        isShowingPattern = true
        
        Task {
            for cellIndex in pattern {
                highlightedCell = cellIndex
                try? await Task.sleep(nanoseconds: 600_000_000)
                highlightedCell = nil
                try? await Task.sleep(nanoseconds: 300_000_000)
            }
            isShowingPattern = false
        }
    }
    
    private func handleCellTap(_ index: Int) {
        userPattern.append(index)
        highlightedCell = index
        
        Task {
            try? await Task.sleep(nanoseconds: 200_000_000)
            highlightedCell = nil
        }
        
        let currentIndex = userPattern.count - 1
        if userPattern[currentIndex] != pattern[currentIndex] {
            gameState = .finished
            return
        }
        
        if userPattern.count == pattern.count {
            level += 1
            Task {
                try? await Task.sleep(nanoseconds: 500_000_000)
                generatePattern()
            }
        }
    }
    
    private func watchAdForRetry() {
        adManager.showRewardedAd { success, _ in
            if success { startGame() }
        }
    }
    
    private func saveAndDismiss() {
        let result = SessionResult(
            mode: .game,
            exerciseType: "Pattern Recall",
            score: level * 100,
            duration: level * 10
        )
        appState.saveSession(result)
        dismiss()
    }
}

// MARK: - Visual Tracking Game
struct VisualTrackingGameView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var adManager: AdManager
    
    @State private var gameState: SimpleGameState = .ready
    @State private var balls: [Ball] = []
    @State private var targetIndices: Set<Int> = []
    @State private var selectedIndices: Set<Int> = []
    @State private var isTracking = false
    @State private var score = 0
    @State private var round = 1
    
    let totalRounds = 3
    let ballCount = 6
    let targetCount = 3
    
    struct Ball: Identifiable {
        let id = UUID()
        var position: CGPoint
        var velocity: CGPoint
    }
    
    var body: some View {
        ZStack {
            backgroundColor
            
            VStack(spacing: AppSpacing.lg) {
                GameHeader(title: L10n.shared.visualTracking, onClose: { dismiss() })
                
                HStack {
                    Text("\(L10n.shared.score): \(score)")
                    Spacer()
                    Text("\(L10n.shared.roundText) \(round)/\(totalRounds)")
                }
                .font(AppTypography.headline)
                .foregroundColor(.white)
                .padding(.horizontal, AppSpacing.lg)
                
                if gameState == .ready {
                    Spacer()
                    VStack(spacing: AppSpacing.md) {
                        Text(L10n.shared.trackHighlightedBalls)
                            .font(AppTypography.headline)
                            .foregroundColor(.white)
                        
                        Button(L10n.shared.start) { startGame() }
                            .buttonStyle(PrimaryButtonStyle(color: AppColors.gameMode))
                            .frame(width: 150)
                    }
                    Spacer()
                } else if gameState == .playing {
                    GeometryReader { geometry in
                        ZStack {
                            ForEach(balls.indices, id: \.self) { index in
                                Circle()
                                    .fill(ballColor(for: index))
                                    .frame(width: 50, height: 50)
                                    .position(balls[index].position)
                                    .onTapGesture {
                                        if !isTracking {
                                            selectBall(index)
                                        }
                                    }
                            }
                        }
                    }
                    .frame(height: 350)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(AppRadius.large)
                    .padding(.horizontal, AppSpacing.md)
                    
                    if !isTracking && !targetIndices.isEmpty {
                        Button(L10n.shared.done) {
                            checkSelection()
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .frame(width: 180)
                    }
                } else if gameState == .finished {
                    Spacer()
                    GameResultView(
                        title: L10n.shared.finalScore,
                        value: "\(score)",
                        onRestart: { startGame() },
                        onWatchAd: { watchAdForRetry() },
                        onDone: { saveAndDismiss() }
                    )
                    Spacer()
                }
            }
        }
    }
    
    private var backgroundColor: some View {
        LinearGradient(
            colors: [AppColors.gameMode.opacity(0.8), AppColors.gameMode],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    private func ballColor(for index: Int) -> Color {
        if selectedIndices.contains(index) {
            return Color.green
        }
        if isTracking && targetIndices.contains(index) {
            return Color.yellow
        }
        return Color.white
    }
    
    private func startGame() {
        gameState = .playing
        score = 0
        round = 1
        setupRound()
    }
    
    private func setupRound() {
        balls = (0..<ballCount).map { _ in
            Ball(
                position: CGPoint(x: CGFloat.random(in: 50...300), y: CGFloat.random(in: 50...300)),
                velocity: CGPoint(x: CGFloat.random(in: -2...2), y: CGFloat.random(in: -2...2))
            )
        }
        
        targetIndices = Set((0..<ballCount).shuffled().prefix(targetCount))
        selectedIndices = []
        isTracking = true
        
        Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            isTracking = false
            
            for _ in 0..<30 {
                try? await Task.sleep(nanoseconds: 100_000_000)
                moveBalls()
            }
        }
    }
    
    private func moveBalls() {
        for i in balls.indices {
            var newX = balls[i].position.x + balls[i].velocity.x * 5
            var newY = balls[i].position.y + balls[i].velocity.y * 5
            
            if newX < 25 || newX > 325 {
                balls[i].velocity.x *= -1
                newX = max(25, min(325, newX))
            }
            if newY < 25 || newY > 325 {
                balls[i].velocity.y *= -1
                newY = max(25, min(325, newY))
            }
            
            balls[i].position = CGPoint(x: newX, y: newY)
        }
    }
    
    private func selectBall(_ index: Int) {
        if selectedIndices.contains(index) {
            selectedIndices.remove(index)
        } else if selectedIndices.count < targetCount {
            selectedIndices.insert(index)
        }
    }
    
    private func checkSelection() {
        let correct = selectedIndices.intersection(targetIndices).count
        score += correct * 100
        
        if round < totalRounds {
            round += 1
            setupRound()
        } else {
            gameState = .finished
        }
    }
    
    private func watchAdForRetry() {
        adManager.showRewardedAd { success, _ in
            if success { startGame() }
        }
    }
    
    private func saveAndDismiss() {
        let result = SessionResult(
            mode: .game,
            exerciseType: "Visual Tracking",
            score: score,
            duration: totalRounds * 10
        )
        appState.saveSession(result)
        dismiss()
    }
}

// MARK: - Game State
enum SimpleGameState {
    case ready, playing, finished
}

// MARK: - Game Header
struct GameHeader: View {
    let title: String
    let onClose: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(18)
            }
            
            Spacer()
            
            Text(title)
                .font(AppTypography.headline)
                .foregroundColor(.white)
            
            Spacer()
            
            Color.clear.frame(width: 36, height: 36)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.top, AppSpacing.md)
    }
}

// MARK: - Game Result View
struct GameResultView: View {
    let title: String
    let value: String
    let onRestart: () -> Void
    let onWatchAd: () -> Void
    let onDone: () -> Void
    
    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            Text(title)
                .font(AppTypography.headline)
                .foregroundColor(.white.opacity(0.8))
            
            Text(value)
                .font(AppTypography.score)
                .foregroundColor(.white)
            
            VStack(spacing: AppSpacing.sm) {
                Button(action: onWatchAd) {
                    HStack {
                        Image(systemName: "play.circle")
                        Text(L10n.shared.watchAdToContinue)
                    }
                    .font(AppTypography.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.orange)
                    .cornerRadius(AppRadius.medium)
                }
                
                Button(L10n.shared.playAgain, action: onRestart)
                    .buttonStyle(PrimaryButtonStyle())
                
                Button(L10n.shared.done, action: onDone)
                    .font(AppTypography.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(.horizontal, AppSpacing.lg)
        }
        .padding(AppSpacing.xl)
        .background(Color.white.opacity(0.15))
        .cornerRadius(AppRadius.xlarge)
    }
}
