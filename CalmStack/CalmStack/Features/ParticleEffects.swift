//
//  ParticleEffects.swift
//  CalmStack
//
//  Particle effects for celebrations and visual feedback
//

import SwiftUI
import Combine

// MARK: - Particle Model
struct Particle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var scale: CGFloat
    var opacity: Double
    var rotation: Double
    var color: Color
    var velocityX: CGFloat
    var velocityY: CGFloat
}

// MARK: - Confetti Effect View
struct GameConfettiView: View {
    @Binding var isActive: Bool
    @State private var particles: [Particle] = []
    
    let colors: [Color] = [.red, .blue, .green, .yellow, .purple, .orange, .pink, .cyan]
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { particle in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(particle.color)
                        .frame(width: 8, height: 12)
                        .scaleEffect(particle.scale)
                        .opacity(particle.opacity)
                        .rotationEffect(.degrees(particle.rotation))
                        .position(x: particle.x, y: particle.y)
                }
            }
            .onChange(of: isActive) { _, newValue in
                if newValue {
                    startConfetti(in: geo.size)
                }
            }
        }
        .allowsHitTesting(false)
    }
    
    private func startConfetti(in size: CGSize) {
        particles = (0..<60).map { _ in
            Particle(
                x: size.width / 2 + CGFloat.random(in: -50...50),
                y: size.height / 2,
                scale: CGFloat.random(in: 0.5...1.0),
                opacity: 1.0,
                rotation: Double.random(in: 0...360),
                color: colors.randomElement() ?? .red,
                velocityX: CGFloat.random(in: -8...8),
                velocityY: CGFloat.random(in: (-15)...(-5))
            )
        }
        
        animateConfetti()
    }
    
    private func animateConfetti() {
        for i in 0..<particles.count {
            let delay = Double(i) * 0.01
            
            withAnimation(.easeOut(duration: 2.5).delay(delay)) {
                particles[i].y += 600
                particles[i].x += particles[i].velocityX * 50
                particles[i].opacity = 0
                particles[i].rotation += Double.random(in: 360...720)
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            isActive = false
            particles = []
        }
    }
}

// MARK: - Line Clear Sparkle Effect
struct SparkleEffectView: View {
    @Binding var isActive: Bool
    let origin: CGPoint
    @State private var sparkles: [Particle] = []
    
    var body: some View {
        ZStack {
            ForEach(sparkles) { sparkle in
                Image(systemName: "sparkle")
                    .font(.system(size: sparkle.scale * 10))
                    .foregroundColor(sparkle.color)
                    .opacity(sparkle.opacity)
                    .position(x: sparkle.x, y: sparkle.y)
            }
        }
        .onChange(of: isActive) { _, newValue in
            if newValue {
                startSparkles()
            }
        }
        .allowsHitTesting(false)
    }
    
    private func startSparkles() {
        let colors: [Color] = [.yellow, .orange, .white, .cyan]
        
        sparkles = (0..<20).map { _ in
            let angle = Double.random(in: 0...(2 * .pi))
            let radius = CGFloat.random(in: 20...80)
            
            return Particle(
                x: origin.x,
                y: origin.y,
                scale: CGFloat.random(in: 1...2),
                opacity: 1.0,
                rotation: 0,
                color: colors.randomElement() ?? .yellow,
                velocityX: cos(angle) * radius,
                velocityY: sin(angle) * radius
            )
        }
        
        animateSparkles()
    }
    
    private func animateSparkles() {
        for i in 0..<sparkles.count {
            withAnimation(.easeOut(duration: 0.8)) {
                sparkles[i].x += sparkles[i].velocityX
                sparkles[i].y += sparkles[i].velocityY
                sparkles[i].opacity = 0
                sparkles[i].scale *= 0.5
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isActive = false
            sparkles = []
        }
    }
}

// MARK: - Level Up Celebration
struct LevelUpEffectView: View {
    @Binding var isActive: Bool
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            // Rings
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [.yellow, .orange, .red],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 4
                    )
                    .frame(width: 100 + CGFloat(i) * 50, height: 100 + CGFloat(i) * 50)
                    .scaleEffect(scale)
                    .opacity(opacity * (1 - Double(i) * 0.2))
                    .rotationEffect(.degrees(rotation + Double(i) * 30))
            }
            
            // Center star
            Image(systemName: "star.fill")
                .font(.system(size: 60))
                .foregroundStyle(
                    .linearGradient(
                        colors: [.yellow, .orange],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .scaleEffect(scale)
                .opacity(opacity)
                .rotationEffect(.degrees(-rotation))
        }
        .onChange(of: isActive) { _, newValue in
            if newValue {
                startAnimation()
            }
        }
        .allowsHitTesting(false)
    }
    
    private func startAnimation() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
            scale = 1.0
            opacity = 1.0
        }
        
        withAnimation(.linear(duration: 2).repeatCount(2, autoreverses: false)) {
            rotation = 360
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut(duration: 0.5)) {
                scale = 1.5
                opacity = 0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isActive = false
            scale = 0.5
            rotation = 0
        }
    }
}

// MARK: - Difficulty Settings
enum GameDifficulty: String, CaseIterable, Codable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"
    
    var description: String {
        switch self {
        case .easy: return "Slower speed, simpler pieces"
        case .normal: return "Balanced gameplay"
        case .hard: return "Faster speed, complex pieces"
        }
    }
    
    var icon: String {
        switch self {
        case .easy: return "tortoise.fill"
        case .normal: return "hare.fill"
        case .hard: return "bolt.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .easy: return .green
        case .normal: return .blue
        case .hard: return .red
        }
    }
    
    // Game parameters
    var dropSpeed: Double {
        switch self {
        case .easy: return 1.5
        case .normal: return 1.0
        case .hard: return 0.6
        }
    }
    
    var scoreMultiplier: Double {
        switch self {
        case .easy: return 0.8
        case .normal: return 1.0
        case .hard: return 1.5
        }
    }
}

// MARK: - Difficulty Manager
@MainActor
class DifficultyManager: ObservableObject {
    static let shared = DifficultyManager()
    
    @Published var currentDifficulty: GameDifficulty {
        didSet {
            UserDefaults.standard.set(currentDifficulty.rawValue, forKey: "gameDifficulty")
        }
    }
    
    init() {
        let saved = UserDefaults.standard.string(forKey: "gameDifficulty") ?? "Normal"
        self.currentDifficulty = GameDifficulty(rawValue: saved) ?? .normal
    }
}

// MARK: - Difficulty Picker View
struct DifficultyPickerView: View {
    @ObservedObject var difficultyManager: DifficultyManager
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Difficulty")
                .font(.headline)
            
            ForEach(GameDifficulty.allCases, id: \.self) { difficulty in
                DifficultyCard(
                    difficulty: difficulty,
                    isSelected: difficultyManager.currentDifficulty == difficulty,
                    onSelect: { difficultyManager.currentDifficulty = difficulty }
                )
            }
        }
    }
}

struct DifficultyCard: View {
    let difficulty: GameDifficulty
    let isSelected: Bool
    let onSelect: () -> Void
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack {
            Image(systemName: difficulty.icon)
                .foregroundColor(difficulty.color)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(difficulty.rawValue)
                    .font(.headline)
                Text(difficulty.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(.title2)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? difficulty.color : Color.clear, lineWidth: 2)
                )
        )
        .onTapGesture {
            onSelect()
        }
    }
}
