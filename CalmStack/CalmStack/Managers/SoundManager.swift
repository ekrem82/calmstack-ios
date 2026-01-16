//
//  SoundManager.swift
//  CalmStack
//
//  Smooth synthesized sound system using AVAudioEngine
//

import SwiftUI
import Combine
import AVFoundation

// MARK: - Sound Types
enum SoundType {
    // Game sounds
    case tap
    case success
    case error
    case levelUp
    case gameOver
    case lineClear
    case pieceLock
    case pieceRotate
    case pieceMove
    case countdown
    
    // UI sounds
    case buttonTap
    case pageSwipe
    case notification
    case achievement
    
    // Calm sounds
    case breatheIn
    case breatheOut
    case sessionComplete
}

// MARK: - Haptic Types
enum HapticType {
    case light
    case medium
    case heavy
    case success
    case warning
    case error
    case selection
}

// MARK: - Sound Manager
@MainActor
class SoundManager: ObservableObject {
    static let shared = SoundManager()
    
    @Published var isSoundEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isSoundEnabled, forKey: "soundEnabled")
        }
    }
    
    @Published var isHapticEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isHapticEnabled, forKey: "hapticEnabled")
        }
    }
    
    @Published var volume: Float = 0.5 {
        didSet {
            UserDefaults.standard.set(volume, forKey: "soundVolume")
        }
    }
    
    private var audioEngine: AVAudioEngine?
    private var tonePlayer: AVAudioPlayerNode?
    private var mixer: AVAudioMixerNode?
    
    // Haptic generators
    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationFeedback = UINotificationFeedbackGenerator()
    private let selectionFeedback = UISelectionFeedbackGenerator()
    
    init() {
        self.isSoundEnabled = UserDefaults.standard.object(forKey: "soundEnabled") as? Bool ?? true
        self.isHapticEnabled = UserDefaults.standard.object(forKey: "hapticEnabled") as? Bool ?? true
        self.volume = UserDefaults.standard.object(forKey: "soundVolume") as? Float ?? 0.5
        
        setupAudioEngine()
        prepareHaptics()
    }
    
    private func setupAudioEngine() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            
            audioEngine = AVAudioEngine()
            tonePlayer = AVAudioPlayerNode()
            
            guard let engine = audioEngine, let player = tonePlayer else { return }
            
            // Use stereo format to match system default
            let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!
            
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            
            try engine.start()
        } catch {
            print("Audio engine setup failed: \(error)")
        }
    }
    
    private func prepareHaptics() {
        lightImpact.prepare()
        mediumImpact.prepare()
        heavyImpact.prepare()
        notificationFeedback.prepare()
        selectionFeedback.prepare()
    }
    
    // MARK: - Play Sound
    func play(_ sound: SoundType) {
        guard isSoundEnabled else { return }
        
        Task.detached(priority: .userInitiated) { [weak self] in
            await self?.playSynthesizedTone(for: sound)
        }
    }
    
    private func playSynthesizedTone(for sound: SoundType) async {
        let (frequency, duration, fadeIn, fadeOut) = getToneParameters(for: sound)
        
        guard let engine = audioEngine, engine.isRunning,
              let player = tonePlayer else { return }
        
        let sampleRate = 44100.0
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        
        // Use stereo format to match engine connection
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        
        buffer.frameLength = frameCount
        
        guard let channelData = buffer.floatChannelData else { return }
        
        let amplitude = volume * 0.3 // Keep volume low for soft tones
        
        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let normalizedTime = time / duration
            
            // Envelope for smooth fade in/out
            var envelope: Float = 1.0
            if normalizedTime < fadeIn {
                envelope = Float(normalizedTime / fadeIn)
            } else if normalizedTime > (1.0 - fadeOut) {
                envelope = Float((1.0 - normalizedTime) / fadeOut)
            }
            
            // Sine wave with soft envelope
            let sample = amplitude * envelope * sin(Float(2.0 * Double.pi * frequency * time))
            
            // Write to both channels (stereo)
            channelData[0][frame] = sample
            channelData[1][frame] = sample
        }
        
        player.scheduleBuffer(buffer, completionHandler: nil)
        
        if !player.isPlaying {
            player.play()
        }
    }
    
    private func getToneParameters(for sound: SoundType) -> (frequency: Double, duration: Double, fadeIn: Double, fadeOut: Double) {
        switch sound {
        case .tap, .buttonTap:
            return (880.0, 0.08, 0.1, 0.3) // Short high beep
        case .success, .sessionComplete:
            return (523.25, 0.25, 0.1, 0.4) // C5 - pleasant success
        case .error:
            return (220.0, 0.2, 0.1, 0.3) // Low tone
        case .levelUp, .achievement:
            return (659.25, 0.3, 0.1, 0.4) // E5 - uplifting
        case .gameOver:
            return (196.0, 0.4, 0.1, 0.5) // G3 - somber
        case .lineClear:
            return (784.0, 0.15, 0.1, 0.3) // G5 - satisfying
        case .pieceLock:
            return (440.0, 0.05, 0.1, 0.3) // A4 - subtle
        case .pieceRotate:
            return (587.33, 0.04, 0.1, 0.2) // D5 - quick
        case .pieceMove:
            return (493.88, 0.03, 0.1, 0.2) // B4 - very quick
        case .countdown:
            return (440.0, 0.1, 0.1, 0.3) // A4 - tick
        case .pageSwipe:
            return (698.46, 0.06, 0.1, 0.3) // F5 - swish
        case .notification:
            return (830.61, 0.2, 0.1, 0.4) // G#5 - attention
        case .breatheIn:
            return (261.63, 0.5, 0.3, 0.3) // C4 - calming rise
        case .breatheOut:
            return (196.0, 0.6, 0.2, 0.5) // G3 - calming fall
        }
    }
    
    // MARK: - Haptic Feedback
    func haptic(_ type: HapticType) {
        guard isHapticEnabled else { return }
        
        switch type {
        case .light:
            lightImpact.impactOccurred()
        case .medium:
            mediumImpact.impactOccurred()
        case .heavy:
            heavyImpact.impactOccurred()
        case .success:
            notificationFeedback.notificationOccurred(.success)
        case .warning:
            notificationFeedback.notificationOccurred(.warning)
        case .error:
            notificationFeedback.notificationOccurred(.error)
        case .selection:
            selectionFeedback.selectionChanged()
        }
    }
    
    // MARK: - Combined Sound + Haptic
    func playWithHaptic(_ sound: SoundType, haptic: HapticType) {
        play(sound)
        self.haptic(haptic)
    }
    
    // MARK: - Convenience methods for games
    func onTap() {
        playWithHaptic(.tap, haptic: .light)
    }
    
    func onSuccess() {
        playWithHaptic(.success, haptic: .success)
    }
    
    func onError() {
        playWithHaptic(.error, haptic: .error)
    }
    
    func onLevelUp() {
        playWithHaptic(.levelUp, haptic: .success)
    }
    
    func onGameOver() {
        playWithHaptic(.gameOver, haptic: .heavy)
    }
    
    func onLineClear() {
        playWithHaptic(.lineClear, haptic: .medium)
    }
    
    func onPieceLock() {
        playWithHaptic(.pieceLock, haptic: .medium)
    }
    
    func onPieceRotate() {
        playWithHaptic(.pieceRotate, haptic: .light)
    }
    
    func onPieceMove() {
        play(.pieceMove)
        haptic(.selection)
    }
    
    func onAchievement() {
        playWithHaptic(.achievement, haptic: .success)
    }
}

// MARK: - Sound View Modifier
struct SoundOnTap: ViewModifier {
    let sound: SoundType
    let haptic: HapticType
    
    func body(content: Content) -> some View {
        content
            .simultaneousGesture(
                TapGesture()
                    .onEnded { _ in
                        SoundManager.shared.playWithHaptic(sound, haptic: haptic)
                    }
            )
    }
}

extension View {
    func soundOnTap(_ sound: SoundType = .buttonTap, haptic: HapticType = .light) -> some View {
        modifier(SoundOnTap(sound: sound, haptic: haptic))
    }
}

