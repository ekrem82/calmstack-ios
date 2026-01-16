//
//  MoreGames.swift
//  CalmStack
//
//  Additional cognitive games
//

import SwiftUI

// MARK: - Color Match Game
struct ColorMatchGameView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var adManager: AdManager
    
    @State private var gameState: SimpleGameState = .ready
    @State private var score = 0
    @State private var round = 0
    @State private var timeRemaining = 30
    @State private var currentColor: Color = .red
    @State private var currentColorName: String = ""
    @State private var displayedColorName: String = ""
    @State private var displayColor: Color = .red
    @State private var isMatch: Bool = true
    @State private var gameTimer: Task<Void, Never>?
    
    // Use localized colors from L10n
    private var colors: [(Color, String)] {
        L10n.shared.localizedColors()
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.15, green: 0.1, blue: 0.25), Color(red: 0.1, green: 0.1, blue: 0.2)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: AppSpacing.xl) {
                GameHeader(title: L10n.shared.colorMatch, onClose: {
                    gameTimer?.cancel()
                    dismiss()
                })
                
                HStack {
                    Text("\(L10n.shared.score): \(score)")
                    Spacer()
                    Text("\(L10n.shared.time): \(timeRemaining)s")
                }
                .font(AppTypography.headline)
                .foregroundColor(.white)
                .padding(.horizontal, AppSpacing.lg)
                
                Spacer()
                
                if gameState == .ready {
                    VStack(spacing: AppSpacing.lg) {
                        Text(L10n.shared.doesColorMatch)
                            .font(AppTypography.headline)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Button(L10n.shared.start) { startGame() }
                            .buttonStyle(PrimaryButtonStyle(color: AppColors.gameMode))
                            .frame(width: 150)
                    }
                } else if gameState == .playing {
                    VStack(spacing: AppSpacing.xl) {
                        Text(displayedColorName)
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(displayColor)
                        
                        Text(L10n.shared.colorTextMatchQuestion)
                            .font(AppTypography.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                        
                        HStack(spacing: AppSpacing.lg) {
                            Button(action: { answer(true) }) {
                                Text(L10n.shared.yes)
                                    .font(AppTypography.headline)
                                    .foregroundColor(.white)
                                    .frame(width: 100, height: 60)
                                    .background(Color.green)
                                    .cornerRadius(AppRadius.medium)
                            }
                            
                            Button(action: { answer(false) }) {
                                Text(L10n.shared.no)
                                    .font(AppTypography.headline)
                                    .foregroundColor(.white)
                                    .frame(width: 100, height: 60)
                                    .background(Color.red)
                                    .cornerRadius(AppRadius.medium)
                            }
                        }
                    }
                } else if gameState == .finished {
                    GameResultView(
                        title: L10n.shared.finalScore,
                        value: "\(score)",
                        onRestart: { startGame() },
                        onWatchAd: { watchAd() },
                        onDone: { saveAndDismiss() }
                    )
                }
                
                Spacer()
            }
        }
        .onDisappear {
            gameTimer?.cancel()
        }
    }
    
    private func startGame() {
        score = 0
        round = 0
        timeRemaining = 30
        gameState = .playing
        nextRound()
        startTimer()
    }
    
    private func nextRound() {
        round += 1
        let colorPair = colors.randomElement()!
        let randomDisplay = colors.randomElement()!
        
        displayedColorName = colorPair.1
        isMatch = Bool.random()
        displayColor = isMatch ? colorPair.0 : randomDisplay.0
    }
    
    private func answer(_ userAnswer: Bool) {
        if userAnswer == isMatch {
            score += 10
            SoundManager.shared.onSuccess()
        } else {
            SoundManager.shared.onError()
        }
        nextRound()
    }
    
    private func startTimer() {
        gameTimer?.cancel()
        gameTimer = Task {
            while timeRemaining > 0 && gameState == .playing {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                timeRemaining -= 1
            }
            if gameState == .playing {
                gameState = .finished
            }
        }
    }
    
    private func watchAd() {
        adManager.showRewardedAd { success, _ in
            if success {
                timeRemaining = 30
                gameState = .playing
                startTimer()
            }
        }
    }
    
    private func saveAndDismiss() {
        let result = SessionResult(mode: .game, exerciseType: "Color Match", score: score, duration: 30)
        appState.saveSession(result)
        dismiss()
    }
}

// MARK: - Math Sprint Game
struct MathSprintGameView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var adManager: AdManager
    
    @State private var gameState: SimpleGameState = .ready
    @State private var score = 0
    @State private var streak = 0
    @State private var timeRemaining = 60
    @State private var currentProblem: String = ""
    @State private var correctAnswer: Int = 0
    @State private var options: [Int] = []
    @State private var gameTimer: Task<Void, Never>?
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.1, green: 0.2, blue: 0.15), Color(red: 0.08, green: 0.15, blue: 0.1)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: AppSpacing.xl) {
                GameHeader(title: L10n.shared.mathSprint, onClose: {
                    gameTimer?.cancel()
                    dismiss()
                })
                
                HStack {
                    Text("\(L10n.shared.score): \(score)")
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                        Text("\(streak)")
                    }
                    Spacer()
                    Text("\(L10n.shared.time): \(timeRemaining)s")
                }
                .font(AppTypography.headline)
                .foregroundColor(.white)
                .padding(.horizontal, AppSpacing.lg)
                
                Spacer()
                
                if gameState == .ready {
                    VStack(spacing: AppSpacing.lg) {
                        Text(L10n.shared.solveMathFast)
                            .font(AppTypography.headline)
                            .foregroundColor(.white)
                        
                        Button(L10n.shared.start) { startGame() }
                            .buttonStyle(PrimaryButtonStyle(color: .green))
                            .frame(width: 150)
                    }
                } else if gameState == .playing {
                    VStack(spacing: AppSpacing.xl) {
                        Text(currentProblem)
                            .font(.system(size: 42, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AppSpacing.md) {
                            ForEach(options, id: \.self) { option in
                                Button(action: { selectAnswer(option) }) {
                                    Text("\(option)")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 70)
                                        .background(Color.green.opacity(0.7))
                                        .cornerRadius(AppRadius.medium)
                                }
                            }
                        }
                        .padding(.horizontal, AppSpacing.lg)
                    }
                } else if gameState == .finished {
                    GameResultView(
                        title: L10n.shared.finalScore,
                        value: "\(score)",
                        onRestart: { startGame() },
                        onWatchAd: { watchAd() },
                        onDone: { saveAndDismiss() }
                    )
                }
                
                Spacer()
            }
        }
        .onDisappear {
            gameTimer?.cancel()
        }
    }
    
    private func startGame() {
        score = 0
        streak = 0
        timeRemaining = 60
        gameState = .playing
        generateProblem()
        startTimer()
    }
    
    private func generateProblem() {
        let operations = ["+", "-", "×"]
        let op = operations.randomElement()!
        let a = Int.random(in: 2...12)
        let b = Int.random(in: 2...12)
        
        switch op {
        case "+":
            currentProblem = "\(a) + \(b) = ?"
            correctAnswer = a + b
        case "-":
            let larger = max(a, b)
            let smaller = min(a, b)
            currentProblem = "\(larger) - \(smaller) = ?"
            correctAnswer = larger - smaller
        case "×":
            currentProblem = "\(a) × \(b) = ?"
            correctAnswer = a * b
        default:
            break
        }
        
        // Generate options
        var opts = Set<Int>()
        opts.insert(correctAnswer)
        while opts.count < 4 {
            let offset = Int.random(in: -5...5)
            if offset != 0 {
                opts.insert(correctAnswer + offset)
            }
        }
        options = Array(opts).shuffled()
    }
    
    private func selectAnswer(_ answer: Int) {
        if answer == correctAnswer {
            streak += 1
            score += 10 + (streak * 2) // Streak bonus
            SoundManager.shared.onSuccess()
        } else {
            streak = 0
            SoundManager.shared.onError()
        }
        generateProblem()
    }
    
    private func startTimer() {
        gameTimer?.cancel()
        gameTimer = Task {
            while timeRemaining > 0 && gameState == .playing {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                timeRemaining -= 1
            }
            if gameState == .playing {
                gameState = .finished
            }
        }
    }
    
    private func watchAd() {
        adManager.showRewardedAd { success, _ in
            if success {
                timeRemaining = 30
                gameState = .playing
                startTimer()
            }
        }
    }
    
    private func saveAndDismiss() {
        let result = SessionResult(mode: .game, exerciseType: "Math Sprint", score: score, duration: 60)
        appState.saveSession(result)
        dismiss()
    }
}

// MARK: - Word Focus Game
struct WordFocusGameView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var adManager: AdManager
    
    @State private var gameState: SimpleGameState = .ready
    @State private var score = 0
    @State private var round = 0
    @State private var targetWord = ""
    @State private var words: [String] = []
    @State private var targetCount = 0
    @State private var userCount = 0
    @State private var showingResult = false
    
    // Use localized word bank from L10n
    private var wordBank: [String] {
        L10n.shared.localizedWordBank()
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.2, green: 0.15, blue: 0.25), Color(red: 0.15, green: 0.1, blue: 0.2)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: AppSpacing.xl) {
                GameHeader(title: L10n.shared.wordFocus, onClose: { dismiss() })
                
                Text("\(L10n.shared.score): \(score)")
                    .font(AppTypography.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                if gameState == .ready {
                    VStack(spacing: AppSpacing.lg) {
                        Text(L10n.shared.countWordAppearances)
                            .font(AppTypography.headline)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Button(L10n.shared.start) { startGame() }
                            .buttonStyle(PrimaryButtonStyle(color: .purple))
                            .frame(width: 150)
                    }
                } else if gameState == .playing {
                    VStack(spacing: AppSpacing.lg) {
                        Text("\(L10n.shared.find): \(targetWord)")
                            .font(AppTypography.title2)
                            .foregroundColor(.yellow)
                        
                        // Word grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(words, id: \.self) { word in
                                Text(word)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(Color.white.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                        .padding(.horizontal, AppSpacing.md)
                        
                        Text(L10n.shared.howManyTimes)
                            .font(AppTypography.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                        
                        HStack(spacing: AppSpacing.md) {
                            ForEach([1, 2, 3, 4, 5], id: \.self) { num in
                                Button(action: { submitAnswer(num) }) {
                                    Text("\(num)")
                                        .font(AppTypography.headline)
                                        .foregroundColor(.white)
                                        .frame(width: 50, height: 50)
                                        .background(Color.purple)
                                        .cornerRadius(25)
                                }
                            }
                        }
                    }
                } else if gameState == .finished {
                    GameResultView(
                        title: L10n.shared.finalScore,
                        value: "\(score)",
                        onRestart: { startGame() },
                        onWatchAd: { watchAd() },
                        onDone: { saveAndDismiss() }
                    )
                }
                
                Spacer()
            }
        }
    }
    
    private func startGame() {
        score = 0
        round = 0
        gameState = .playing
        nextRound()
    }
    
    private func nextRound() {
        round += 1
        if round > 10 {
            gameState = .finished
            return
        }
        
        targetWord = wordBank.randomElement()!
        targetCount = Int.random(in: 1...5)
        
        // Generate word grid
        var wordList: [String] = []
        for _ in 0..<targetCount {
            wordList.append(targetWord)
        }
        while wordList.count < 15 {
            if let randomWord = wordBank.filter({ $0 != targetWord }).randomElement() {
                wordList.append(randomWord)
            }
        }
        words = wordList.shuffled()
    }
    
    private func submitAnswer(_ answer: Int) {
        if answer == targetCount {
            score += 100
            SoundManager.shared.onSuccess()
        } else {
            SoundManager.shared.onError()
        }
        nextRound()
    }
    
    private func watchAd() {
        adManager.showRewardedAd { success, _ in
            if success {
                round = 0
                gameState = .playing
                nextRound()
            }
        }
    }
    
    private func saveAndDismiss() {
        let result = SessionResult(mode: .game, exerciseType: "Word Focus", score: score, duration: round * 5)
        appState.saveSession(result)
        dismiss()
    }
}
