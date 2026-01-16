//
//  CalmModeView.swift
//  CalmStack
//
//  Calm Mode exercise selection and execution with rich visuals
//

import SwiftUI

struct CalmModeView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var ambientManager: AmbientSoundManager
    @Environment(\.colorScheme) var colorScheme
    @State private var selectedExercise: CalmExercise?
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                // Header with animated icon
                VStack(spacing: AppSpacing.sm) {
                    ZStack {
                        // Glow effect
                        Circle()
                            .fill(AppColors.calmMode.opacity(0.15))
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AppColors.calmMode, AppColors.calmMode.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    
                    Text(L10n.shared.calmMode)
                        .font(AppTypography.title1)
                        .foregroundColor(textColor)
                    
                    Text(L10n.shared.shortMentalReset)
                        .font(AppTypography.subheadline)
                        .foregroundColor(AppColors.textSecondary)
                    
                    // Ambient sound selector
                    AmbientSoundButton(soundManager: ambientManager)
                        .padding(.top, 8)
                }
                .padding(.top, AppSpacing.lg)
                
                // Premium Exercise Cards
                VStack(spacing: AppSpacing.md) {
                    ForEach(Array(CalmExercise.allCases.enumerated()), id: \.element.id) { index, exercise in
                        PremiumExerciseCard(
                            exercise: exercise,
                            colorScheme: colorScheme,
                            delay: Double(index) * 0.1,
                            onSelect: { selectedExercise = exercise }
                        )
                    }
                }
                .padding(.horizontal, AppSpacing.md)
            }
            .padding(.bottom, AppSpacing.xxl)
        }
        .background(backgroundColor)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $selectedExercise) { exercise in
            PremiumCalmExerciseView(exercise: exercise)
        }
    }
    
    private var backgroundColor: Color {
        colorScheme == .dark ? AppColors.backgroundDark : AppColors.background
    }
    
    private var textColor: Color {
        colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary
    }
}

// MARK: - Premium Exercise Card
struct PremiumExerciseCard: View {
    let exercise: CalmExercise
    let colorScheme: ColorScheme
    let delay: Double
    let onSelect: () -> Void
    
    @State private var isAppeared = false
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            SoundManager.shared.playWithHaptic(.buttonTap, haptic: .light)
            onSelect()
        }) {
            HStack(spacing: AppSpacing.md) {
                // Animated icon with gradient background
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(exerciseColor.opacity(0.1))
                        .frame(width: 60, height: 60)
                    
                    // Icon container
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [exerciseColor.opacity(0.25), exerciseColor.opacity(0.15)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: exercise.icon)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(exerciseColor)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                    
                    Text(exercise.description)
                        .font(.system(size: 13))
                        .foregroundColor(colorScheme == .dark ? AppColors.textSecondaryDark : AppColors.textSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Duration badge
                VStack(spacing: 2) {
                    Text("\(exercise.duration / 60)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(exerciseColor)
                    Text(L10n.shared.min)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? AppColors.textSecondaryDark : AppColors.textSecondary)
                }
                .frame(width: 44)
            }
            .padding(AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(colorScheme == .dark ? AppColors.surfaceDark : AppColors.surface)
                    .shadow(color: exerciseColor.opacity(colorScheme == .dark ? 0.15 : 0.08), radius: 12, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(exerciseColor.opacity(0.1), lineWidth: 1)
            )
            .scaleEffect(isPressed ? 0.98 : 1.0)
        }
        .buttonStyle(.plain)
        .opacity(isAppeared ? 1 : 0)
        .offset(y: isAppeared ? 0 : 20)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(delay)) {
                isAppeared = true
            }
        }
    }
    
    private var exerciseColor: Color {
        switch exercise {
        case .breathing: return Color(red: 0.3, green: 0.7, blue: 0.9)   // Sky blue
        case .focusNarrowing: return Color(red: 0.6, green: 0.5, blue: 0.9)  // Lavender
        case .attentionCooldown: return AppColors.calmMode  // Teal
        case .cognitiveReset: return Color(red: 0.9, green: 0.5, blue: 0.6)  // Rose
        }
    }
}

// MARK: - Premium Calm Exercise View
struct PremiumCalmExerciseView: View {
    let exercise: CalmExercise
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var appState: AppState
    @State private var timeRemaining: Int
    @State private var isRunning = false
    @State private var showComplete = false
    
    init(exercise: CalmExercise) {
        self.exercise = exercise
        self._timeRemaining = State(initialValue: exercise.duration)
    }
    
    var body: some View {
        ZStack {
            // Rich animated background
            ExerciseBackground(exercise: exercise, colorScheme: colorScheme, isRunning: isRunning)
            
            VStack(spacing: AppSpacing.xl) {
                // Close button
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : AppColors.textSecondary)
                            .frame(width: 36, height: 36)
                            .background(
                                Circle()
                                    .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.white.opacity(0.9))
                            )
                    }
                    Spacer()
                    
                    // Exercise title
                    Text(exercise.title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : AppColors.textPrimary)
                    
                    Spacer()
                    Spacer().frame(width: 36)
                }
                .padding(.horizontal, AppSpacing.md)
                
                Spacer()
                
                // Main visual content
                exerciseContent
                
                // Timer display
                Text(timeString)
                    .font(.system(size: 56, weight: .ultraLight, design: .rounded))
                    .foregroundColor(colorScheme == .dark ? .white : AppColors.textPrimary)
                    .monospacedDigit()
                
                Spacer()
                
                // Controls
                if !isRunning {
                    Button(L10n.shared.begin) {
                        startExercise()
                    }
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(
                        LinearGradient(
                            colors: [exerciseColor, exerciseColor.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: exerciseColor.opacity(0.4), radius: 12, y: 6)
                    .padding(.horizontal, AppSpacing.xl)
                } else {
                    Button(L10n.shared.pause) {
                        isRunning = false
                    }
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(exerciseColor)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(exerciseColor, lineWidth: 2)
                    )
                    .padding(.horizontal, AppSpacing.xl)
                }
                
                Spacer().frame(height: AppSpacing.lg)
            }
            
            // Completion overlay
            if showComplete {
                PremiumCompletionOverlay(
                    title: L10n.shared.exerciseComplete,
                    duration: exercise.duration,
                    color: exerciseColor,
                    onDismiss: { saveAndDismiss() }
                )
            }
        }
    }
    
    @ViewBuilder
    private var exerciseContent: some View {
        switch exercise {
        case .breathing:
            PremiumBreathingAnimation(isRunning: isRunning, colorScheme: colorScheme)
        case .focusNarrowing:
            PremiumFocusAnimation(isRunning: isRunning, colorScheme: colorScheme)
        case .attentionCooldown:
            PremiumCooldownAnimation(isRunning: isRunning, colorScheme: colorScheme)
        case .cognitiveReset:
            PremiumResetAnimation(isRunning: isRunning, colorScheme: colorScheme)
        }
    }
    
    private var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    private var exerciseColor: Color {
        switch exercise {
        case .breathing: return Color(red: 0.3, green: 0.7, blue: 0.9)
        case .focusNarrowing: return Color(red: 0.6, green: 0.5, blue: 0.9)
        case .attentionCooldown: return AppColors.calmMode
        case .cognitiveReset: return Color(red: 0.9, green: 0.5, blue: 0.6)
        }
    }
    
    private func startExercise() {
        isRunning = true
        SoundManager.shared.playWithHaptic(.success, haptic: .light)
        
        Task {
            while isRunning && timeRemaining > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if isRunning {
                    timeRemaining -= 1
                    
                    if timeRemaining == 0 {
                        isRunning = false
                        SoundManager.shared.onSuccess()
                        showComplete = true
                    }
                }
            }
        }
    }
    
    private func saveAndDismiss() {
        let result = SessionResult(
            mode: .calm,
            exerciseType: exercise.title,
            score: exercise.duration - timeRemaining,
            duration: exercise.duration - timeRemaining
        )
        appState.saveSession(result)
        dismiss()
    }
}

// MARK: - Exercise Background
struct ExerciseBackground: View {
    let exercise: CalmExercise
    let colorScheme: ColorScheme
    let isRunning: Bool
    
    @State private var animate = false
    
    private var exerciseColor: Color {
        switch exercise {
        case .breathing: return Color(red: 0.3, green: 0.7, blue: 0.9)
        case .focusNarrowing: return Color(red: 0.6, green: 0.5, blue: 0.9)
        case .attentionCooldown: return AppColors.calmMode
        case .cognitiveReset: return Color(red: 0.9, green: 0.5, blue: 0.6)
        }
    }
    
    var body: some View {
        ZStack {
            // Base gradient
            LinearGradient(
                colors: colorScheme == .dark
                    ? [Color(red: 0.06, green: 0.08, blue: 0.12), exerciseColor.opacity(0.15)]
                    : [exerciseColor.opacity(0.08), Color(red: 0.96, green: 0.98, blue: 1.0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Ambient floating particles
            if isRunning {
                GeometryReader { geo in
                    ForEach(0..<8, id: \.self) { i in
                        Circle()
                            .fill(exerciseColor.opacity(0.15))
                            .frame(width: CGFloat.random(in: 4...12))
                            .offset(
                                x: CGFloat.random(in: 0...geo.size.width),
                                y: animate ? geo.size.height + 20 : -20
                            )
                            .animation(
                                .linear(duration: Double.random(in: 8...15))
                                .repeatForever(autoreverses: false)
                                .delay(Double(i) * 0.5),
                                value: animate
                            )
                    }
                }
            }
        }
        .onAppear {
            animate = true
        }
    }
}

// MARK: - Premium Breathing Animation
struct PremiumBreathingAnimation: View {
    let isRunning: Bool
    let colorScheme: ColorScheme
    
    @State private var scale: CGFloat = 1.0
    @State private var breathPhase = L10n.shared.ready
    @State private var phaseProgress: CGFloat = 0
    @State private var ringRotation: Double = 0
    
    private let breathColor = Color(red: 0.3, green: 0.7, blue: 0.9)
    
    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            ZStack {
                // Outer rotating ring
                Circle()
                    .stroke(
                        AngularGradient(
                            colors: [breathColor.opacity(0.5), breathColor.opacity(0.1), breathColor.opacity(0.5)],
                            center: .center
                        ),
                        lineWidth: 3
                    )
                    .frame(width: 220, height: 220)
                    .rotationEffect(.degrees(ringRotation))
                
                // Multi-layer breathing circles
                ForEach(0..<4, id: \.self) { ring in
                    Circle()
                        .fill(breathColor.opacity(0.08 + Double(3 - ring) * 0.05))
                        .frame(width: CGFloat(180 - ring * 35), height: CGFloat(180 - ring * 35))
                        .scaleEffect(scale - CGFloat(ring) * 0.05)
                }
                
                // Center glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [breathColor.opacity(0.6), breathColor.opacity(0)],
                            center: .center,
                            startRadius: 10,
                            endRadius: 50
                        )
                    )
                    .frame(width: 100, height: 100)
                    .scaleEffect(scale * 0.8)
                
                // Phase text
                Text(breathPhase)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .white : AppColors.textPrimary)
            }
        }
        .frame(height: 260)
        .onChange(of: isRunning) { _, running in
            if running {
                startBreathingCycle()
                withAnimation(.linear(duration: 12).repeatForever(autoreverses: false)) {
                    ringRotation = 360
                }
            }
        }
    }
    
    private func startBreathingCycle() {
        guard isRunning else { return }
        
        // Breathe in (4 seconds)
        breathPhase = L10n.shared.breatheIn
        withAnimation(.easeInOut(duration: 4)) {
            scale = 1.4
        }
        
        Task {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            guard isRunning else { return }
            
            // Hold (4 seconds)
            breathPhase = L10n.shared.hold
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            guard isRunning else { return }
            
            // Breathe out (4 seconds)
            breathPhase = L10n.shared.breatheOut
            withAnimation(.easeInOut(duration: 4)) {
                scale = 1.0
            }
            
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            
            // Repeat
            if isRunning {
                startBreathingCycle()
            }
        }
    }
}

// MARK: - Premium Focus Animation
struct PremiumFocusAnimation: View {
    let isRunning: Bool
    let colorScheme: ColorScheme
    
    @State private var focusPoint = CGPoint(x: 0, y: 0)
    @State private var ringScale: CGFloat = 1.0
    @State private var orbitAngle: Double = 0
    
    private let focusColor = Color(red: 0.6, green: 0.5, blue: 0.9)
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Concentric target rings
                ForEach(0..<4, id: \.self) { ring in
                    Circle()
                        .stroke(focusColor.opacity(0.15 - Double(ring) * 0.03), lineWidth: 1.5)
                        .frame(width: CGFloat(180 - ring * 40), height: CGFloat(180 - ring * 40))
                        .scaleEffect(ringScale + CGFloat(ring) * 0.05)
                }
                
                // Orbiting dots
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(focusColor.opacity(0.6))
                        .frame(width: 8, height: 8)
                        .offset(y: -90)
                        .rotationEffect(.degrees(orbitAngle + Double(i) * 120))
                }
                
                // Focus point
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [focusColor, focusColor.opacity(0.3)],
                            center: .center,
                            startRadius: 5,
                            endRadius: 20
                        )
                    )
                    .frame(width: 30, height: 30)
                    .shadow(color: focusColor.opacity(0.5), radius: 10)
                    .position(
                        x: geometry.size.width / 2 + focusPoint.x,
                        y: geometry.size.height / 2 + focusPoint.y
                    )
            }
        }
        .frame(height: 220)
        .onChange(of: isRunning) { _, running in
            if running {
                moveFocus()
                withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                    orbitAngle = 360
                }
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    ringScale = 1.1
                }
            }
        }
    }
    
    private func moveFocus() {
        guard isRunning else { return }
        
        let newX = CGFloat.random(in: -60...60)
        let newY = CGFloat.random(in: -50...50)
        
        withAnimation(.easeInOut(duration: 2.5)) {
            focusPoint = CGPoint(x: newX, y: newY)
        }
        
        Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if isRunning { moveFocus() }
        }
    }
}

// MARK: - Premium Cooldown Animation
struct PremiumCooldownAnimation: View {
    let isRunning: Bool
    let colorScheme: ColorScheme
    
    @State private var showTarget = false
    @State private var targetPosition = CGPoint(x: 150, y: 100)
    @State private var rippleScale: CGFloat = 0
    @State private var rippleOpacity: Double = 0
    
    private let cooldownColor = AppColors.calmMode
    
    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            Text(L10n.shared.tapWhenCircleAppears)
                .font(.system(size: 14))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : AppColors.textSecondary)
            
            GeometryReader { geometry in
                ZStack {
                    // Grid pattern
                    ForEach(0..<3, id: \.self) { row in
                        ForEach(0..<3, id: \.self) { col in
                            Circle()
                                .stroke(cooldownColor.opacity(0.1), lineWidth: 1)
                                .frame(width: 60, height: 60)
                                .position(
                                    x: CGFloat(col + 1) * geometry.size.width / 4,
                                    y: CGFloat(row + 1) * geometry.size.height / 4
                                )
                        }
                    }
                    
                    // Ripple effect
                    if rippleScale > 0 {
                        Circle()
                            .stroke(cooldownColor.opacity(rippleOpacity), lineWidth: 2)
                            .frame(width: 60, height: 60)
                            .scaleEffect(rippleScale)
                            .position(targetPosition)
                    }
                    
                    // Target
                    if showTarget {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [cooldownColor, cooldownColor.opacity(0.5)],
                                        center: .center,
                                        startRadius: 10,
                                        endRadius: 30
                                    )
                                )
                                .frame(width: 60, height: 60)
                                .shadow(color: cooldownColor.opacity(0.5), radius: 15)
                            
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                        }
                        .position(targetPosition)
                        .onTapGesture {
                            tapTarget()
                        }
                        .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .frame(height: 200)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white.opacity(0.5))
            )
            .padding(.horizontal, AppSpacing.md)
        }
        .onChange(of: isRunning) { _, running in
            if running { scheduleTarget() }
        }
    }
    
    private func tapTarget() {
        showTarget = false
        SoundManager.shared.playWithHaptic(.success, haptic: .medium)
        
        // Ripple animation
        rippleScale = 1
        rippleOpacity = 0.8
        withAnimation(.easeOut(duration: 0.5)) {
            rippleScale = 2.5
            rippleOpacity = 0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            rippleScale = 0
        }
    }
    
    private func scheduleTarget() {
        guard isRunning else { return }
        
        Task {
            let delay = Double.random(in: 2...4)
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            
            guard isRunning else { return }
            
            targetPosition = CGPoint(
                x: CGFloat.random(in: 60...280),
                y: CGFloat.random(in: 40...160)
            )
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                showTarget = true
            }
            
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            
            withAnimation {
                showTarget = false
            }
            
            if isRunning { scheduleTarget() }
        }
    }
}

// MARK: - Premium Reset Animation
struct PremiumResetAnimation: View {
    let isRunning: Bool
    let colorScheme: ColorScheme
    
    @State private var brainScale: CGFloat = 1.0
    @State private var glowOpacity: Double = 0.3
    @State private var particleAngles: [Double] = Array(repeating: 0, count: 6)
    
    private let resetColor = Color(red: 0.9, green: 0.5, blue: 0.6)
    
    var body: some View {
        ZStack {
            // Orbiting thought particles
            ForEach(0..<6, id: \.self) { i in
                Circle()
                    .fill(resetColor.opacity(0.4 + Double(i) * 0.1))
                    .frame(width: CGFloat(6 + i * 2), height: CGFloat(6 + i * 2))
                    .offset(y: -CGFloat(60 + i * 15))
                    .rotationEffect(.degrees(particleAngles[i]))
            }
            
            // Glow effect
            Circle()
                .fill(
                    RadialGradient(
                        colors: [resetColor.opacity(glowOpacity), resetColor.opacity(0)],
                        center: .center,
                        startRadius: 30,
                        endRadius: 90
                    )
                )
                .frame(width: 180, height: 180)
            
            // Brain icon
            ZStack {
                Circle()
                    .fill(resetColor.opacity(0.15))
                    .frame(width: 100, height: 100)
                    .scaleEffect(brainScale)
                
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 50, weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [resetColor, resetColor.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(brainScale * 0.9)
            }
            
            // Status text
            Text(isRunning ? L10n.shared.clearingYourMind : L10n.shared.pressBeginToStart)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : AppColors.textSecondary)
                .offset(y: 90)
        }
        .frame(height: 220)
        .onChange(of: isRunning) { _, running in
            if running {
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    brainScale = 1.15
                    glowOpacity = 0.6
                }
                
                for i in 0..<6 {
                    withAnimation(.linear(duration: Double(5 + i)).repeatForever(autoreverses: false)) {
                        particleAngles[i] = 360
                    }
                }
            }
        }
    }
}

// MARK: - Premium Completion Overlay
struct PremiumCompletionOverlay: View {
    let title: String
    let duration: Int
    let color: Color
    let onDismiss: () -> Void
    
    @State private var showContent = false
    @State private var checkScale: CGFloat = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: AppSpacing.lg) {
                // Success checkmark
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [color.opacity(0.3), color.opacity(0)],
                                center: .center,
                                startRadius: 20,
                                endRadius: 60
                            )
                        )
                        .frame(width: 120, height: 120)
                    
                    Circle()
                        .fill(color)
                        .frame(width: 70, height: 70)
                        .scaleEffect(checkScale)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .scaleEffect(checkScale)
                }
                
                Text(title)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .opacity(showContent ? 1 : 0)
                
                Text(L10n.shared.minCompleted(duration / 60))
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                    .opacity(showContent ? 1 : 0)
                
                Button(L10n.shared.done) {
                    onDismiss()
                }
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 200, height: 50)
                .background(color)
                .cornerRadius(14)
                .opacity(showContent ? 1 : 0)
                .padding(.top, AppSpacing.md)
            }
            .padding(AppSpacing.xl)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                checkScale = 1.0
            }
            withAnimation(.easeOut(duration: 0.4).delay(0.2)) {
                showContent = true
            }
        }
    }
}
