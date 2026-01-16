//
//  AmbientSounds.swift
//  CalmStack
//
//  Ambient background sounds for Calm Mode
//

import SwiftUI
import Combine
import AVFoundation

// MARK: - Ambient Sound Type
enum AmbientSoundType: String, CaseIterable, Identifiable {
    case none = "None"
    case rain = "Rain"
    case ocean = "Ocean"
    case forest = "Forest"
    case fireplace = "Fireplace"
    case whiteNoise = "White Noise"
    case lofi = "Lo-Fi"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .none: return "speaker.slash"
        case .rain: return "cloud.rain.fill"
        case .ocean: return "water.waves"
        case .forest: return "leaf.fill"
        case .fireplace: return "flame.fill"
        case .whiteNoise: return "waveform"
        case .lofi: return "music.note"
        }
    }
    
    var color: Color {
        switch self {
        case .none: return .gray
        case .rain: return .blue
        case .ocean: return .cyan
        case .forest: return .green
        case .fireplace: return .orange
        case .whiteNoise: return .purple
        case .lofi: return .pink
        }
    }
    
    var description: String {
        switch self {
        case .none: return "Silent focus"
        case .rain: return "Gentle rainfall"
        case .ocean: return "Calming waves"
        case .forest: return "Nature sounds"
        case .fireplace: return "Cozy crackling"
        case .whiteNoise: return "Steady ambient"
        case .lofi: return "Soft beats"
        }
    }
    
    var localizedName: String {
        switch self {
        case .none: return L10n.shared.none
        case .rain: return L10n.shared.rain
        case .ocean: return L10n.shared.ocean
        case .forest: return L10n.shared.forest
        case .fireplace: return L10n.shared.fireplace
        case .whiteNoise: return L10n.shared.whiteNoise
        case .lofi: return L10n.shared.lofi
        }
    }
    
    // Simulated frequency for generating procedural audio
    var baseFrequency: Float {
        switch self {
        case .none: return 0
        case .rain: return 200
        case .ocean: return 100
        case .forest: return 400
        case .fireplace: return 150
        case .whiteNoise: return 1000
        case .lofi: return 300
        }
    }
    
    // Audio file name (nil means use procedural generation)
    var soundFileName: String? {
        switch self {
        case .rain: return "rain"
        case .ocean: return "ocean"
        case .forest: return "forest"
        // fireplace uses procedural - no good audio file available
        default: return nil
        }
    }
}

// MARK: - Ambient Sound Manager
class AmbientSoundManager: ObservableObject {
    static let shared = AmbientSoundManager()
    
    @Published var currentSound: AmbientSoundType = .none {
        didSet {
            UserDefaults.standard.set(currentSound.rawValue, forKey: "ambientSound")
            updatePlayback()
        }
    }
    
    @Published var volume: Float = 0.5 {
        didSet {
            UserDefaults.standard.set(volume, forKey: "ambientVolume")
            audioPlayer?.volume = volume
        }
    }
    
    @Published var isPlaying = false
    
    private var audioPlayer: AVAudioPlayer?
    private var audioEngine: AVAudioEngine?
    private var noiseNode: AVAudioSourceNode?
    
    init() {
        let savedSound = UserDefaults.standard.string(forKey: "ambientSound") ?? "None"
        self.currentSound = AmbientSoundType(rawValue: savedSound) ?? .none
        self.volume = UserDefaults.standard.object(forKey: "ambientVolume") as? Float ?? 0.5
        
        setupAudioSession()
        setupAppLifecycleObservers()
    }
    
    private func setupAppLifecycleObservers() {
        // Stop sounds when app goes to background
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.stopSound()
        }
        
        // Resume sounds when app becomes active (optional - user can re-enable)
        NotificationCenter.default.addObserver(
            forName: UIApplication.willTerminateNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.stopSound()
        }
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Audio session setup failed: \(error)")
        }
    }
    
    private func updatePlayback() {
        stopSound()
        
        if currentSound != .none {
            // Try to play audio file first, fallback to procedural
            if currentSound.soundFileName != nil {
                playAudioFile()
            } else {
                playProceduralSound()
            }
        }
    }
    
    private func playAudioFile() {
        guard let fileName = currentSound.soundFileName,
              let path = Bundle.main.path(forResource: fileName, ofType: "mp3") else {
            print("Audio file not found, falling back to procedural")
            playProceduralSound()
            return
        }
        
        let url = URL(fileURLWithPath: path)
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.numberOfLoops = -1 // Loop forever
            audioPlayer?.volume = volume
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            isPlaying = true
        } catch {
            print("Audio player failed: \(error), falling back to procedural")
            playProceduralSound()
        }
    }
    
    func playProceduralSound() {
        guard currentSound != .none else { return }
        
        stopSound()
        
        audioEngine = AVAudioEngine()
        guard let engine = audioEngine else { return }
        
        let mainMixer = engine.mainMixerNode
        let outputFormat = mainMixer.outputFormat(forBus: 0)
        let sampleRate = Float(outputFormat.sampleRate)
        
        // State variables for smoother sound generation
        var phase: Float = 0
        var phase2: Float = 0
        var phase3: Float = 0
        var lastSample: Float = 0
        var lastSample2: Float = 0
        
        // Pink noise filter state (Voss-McCartney algorithm)
        var pinkRows: [Float] = Array(repeating: 0, count: 16)
        var pinkIndex: Int = 0
        var pinkRunningSum: Float = 0
        
        let frequency = currentSound.baseFrequency
        
        noiseNode = AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self = self else { return noErr }
            
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
            
            for frame in 0..<Int(frameCount) {
                var sample: Float = 0
                
                switch self.currentSound {
                case .whiteNoise:
                    // Smoother white noise with low-pass filter
                    let white = Float.random(in: -1...1)
                    sample = lastSample * 0.7 + white * 0.3
                    sample *= 0.2
                    lastSample = sample
                    
                case .rain:
                    // Pink noise for natural rain sound with gentle modulation
                    pinkIndex = (pinkIndex + 1) % 16
                    let newRandom = Float.random(in: -1...1)
                    pinkRunningSum -= pinkRows[pinkIndex]
                    pinkRows[pinkIndex] = newRandom
                    pinkRunningSum += newRandom
                    let pinkNoise = pinkRunningSum / 16.0
                    
                    // Add subtle low-frequency modulation for "rain intensity"
                    phase += 0.3 / sampleRate
                    let modulation = (1.0 + sin(phase * 2 * .pi) * 0.3)
                    
                    // Mix filtered pink noise
                    sample = pinkNoise * 0.08 * modulation
                    sample = lastSample * 0.8 + sample * 0.2 // Extra smoothing
                    lastSample = sample
                    
                case .ocean:
                    // Layered ocean waves with multiple frequencies
                    phase += 0.02 / sampleRate  // Very slow main wave
                    phase2 += 0.08 / sampleRate // Medium wave
                    phase3 += 0.005 / sampleRate // Ultra slow swell
                    
                    let mainWave = sin(phase * 2 * .pi)
                    let secondWave = sin(phase2 * 2 * .pi) * 0.5
                    let swell = (1.0 + sin(phase3 * 2 * .pi)) * 0.5
                    
                    // Filtered noise for wave crash texture
                    let white = Float.random(in: -1...1)
                    let filteredNoise = lastSample * 0.95 + white * 0.05
                    lastSample = filteredNoise
                    
                    sample = (mainWave * 0.15 + secondWave * 0.08 + filteredNoise * 0.04) * swell
                    sample = lastSample2 * 0.9 + sample * 0.1 // Heavy smoothing
                    lastSample2 = sample
                    
                case .forest:
                    // Layered forest ambiance with bird-like chirps
                    phase += Float.random(in: 0.0002...0.0006)
                    phase2 += 0.1 / sampleRate
                    
                    // Gentle rustling (very filtered noise)
                    let rustle = Float.random(in: -1...1)
                    let filteredRustle = lastSample * 0.98 + rustle * 0.02
                    lastSample = filteredRustle
                    
                    // Occasional "bird chirp" frequency burst
                    let chirpChance = Float.random(in: 0...1)
                    var chirp: Float = 0
                    if chirpChance > 0.9998 {
                        phase3 = 0 // Reset chirp phase
                    }
                    if phase3 < 0.02 {
                        chirp = sin(phase3 * 200 * 2 * .pi) * (0.02 - phase3) * 3
                        phase3 += 1.0 / sampleRate
                    }
                    
                    sample = filteredRustle * 0.03 + chirp * 0.1
                    
                case .fireplace:
                    // Intense crackling fire with wood pops
                    phase += 60 / sampleRate
                    phase2 += 25 / sampleRate
                    
                    // Deep fire rumble
                    let rumble = sin(phase * 2 * .pi) * 0.08 + sin(phase2 * 2 * .pi) * 0.04
                    
                    // Frequent crackle pops - MORE INTENSE
                    let crackleChance = Float.random(in: 0...1)
                    var crackle: Float = 0
                    if crackleChance > 0.985 {  // More frequent
                        crackle = Float.random(in: -0.35...0.35)  // Louder
                    }
                    // Medium crackles
                    if crackleChance > 0.97 && crackleChance <= 0.985 {
                        crackle = Float.random(in: -0.2...0.2)
                    }
                    // Small pops
                    if crackleChance > 0.95 && crackleChance <= 0.97 {
                        crackle = Float.random(in: -0.1...0.1)
                    }
                    
                    // Constant fire texture (more prominent)
                    let hiss = Float.random(in: -1...1)
                    let filteredHiss = lastSample * 0.92 + hiss * 0.08
                    lastSample = filteredHiss
                    
                    sample = rumble + crackle + filteredHiss * 0.06
                    sample = lastSample2 * 0.6 + sample * 0.4
                    lastSample2 = sample
                    
                case .lofi:
                    // Mellow lo-fi beat with vinyl texture
                    phase += 80 / sampleRate
                    phase2 += 120 / sampleRate
                    
                    // Warm bass tone
                    let bass = sin(phase * 2 * .pi) * 0.1
                    let mid = sin(phase2 * 2 * .pi) * 0.05
                    
                    // Vinyl crackle (very sparse)
                    var vinylCrackle: Float = 0
                    if Float.random(in: 0...1) > 0.997 {
                        vinylCrackle = Float.random(in: -0.03...0.03)
                    }
                    
                    // Constant very quiet hiss
                    let hiss = Float.random(in: -0.01...0.01)
                    
                    sample = bass + mid + vinylCrackle + hiss
                    sample = lastSample * 0.85 + sample * 0.15 // Smooth
                    lastSample = sample
                    
                case .none:
                    sample = 0
                }
                
                sample *= self.volume
                
                // Final limiter to prevent clipping
                sample = max(-0.8, min(0.8, sample))
                
                for buffer in ablPointer {
                    let buf: UnsafeMutableBufferPointer<Float> = UnsafeMutableBufferPointer(buffer)
                    buf[frame] = sample
                }
            }
            
            // Phase wrapping
            if phase > 10000 { phase = phase.truncatingRemainder(dividingBy: 1) }
            if phase2 > 10000 { phase2 = phase2.truncatingRemainder(dividingBy: 1) }
            if phase3 > 10000 { phase3 = phase3.truncatingRemainder(dividingBy: 1) }
            
            return noErr
        }
        
        guard let sourceNode = noiseNode else { return }
        
        engine.attach(sourceNode)
        engine.connect(sourceNode, to: mainMixer, format: outputFormat)
        
        do {
            try engine.start()
            isPlaying = true
        } catch {
            print("Audio engine failed to start: \(error)")
        }
    }
    
    func stopSound() {
        audioEngine?.stop()
        audioEngine = nil
        noiseNode = nil
        audioPlayer?.stop()
        audioPlayer = nil
        isPlaying = false
    }
    
    func toggle() {
        if isPlaying {
            stopSound()
            currentSound = .none
        } else if currentSound == .none {
            currentSound = .rain
        } else {
            playProceduralSound()
        }
    }
}

// MARK: - Ambient Sound Picker View
struct AmbientSoundPicker: View {
    @ObservedObject var soundManager: AmbientSoundManager
    @Environment(\.colorScheme) var colorScheme
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Volume slider
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "speaker.fill")
                            .foregroundColor(AppColors.textSecondary)
                        
                        Slider(value: Binding(
                            get: { Double(soundManager.volume) },
                            set: { soundManager.volume = Float($0) }
                        ), in: 0...1)
                        .tint(AppColors.calmMode)
                        
                        Image(systemName: "speaker.wave.3.fill")
                            .foregroundColor(AppColors.textSecondary)
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 16)
                .background(colorScheme == .dark ? AppColors.surfaceDark : Color.gray.opacity(0.05))
                
                // Sound options
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(AmbientSoundType.allCases) { sound in
                            AmbientSoundRow(
                                sound: sound,
                                isSelected: soundManager.currentSound == sound,
                                colorScheme: colorScheme
                            ) {
                                soundManager.currentSound = sound
                            }
                        }
                    }
                    .padding()
                }
            }
            .background(colorScheme == .dark ? AppColors.backgroundDark : AppColors.background)
            .navigationTitle("Ambient Sounds")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        isPresented = false
                    }
                }
            }
        }
    }
}

struct AmbientSoundRow: View {
    let sound: AmbientSoundType
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(sound.color.opacity(0.15))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: sound.icon)
                        .font(.system(size: 20))
                        .foregroundColor(sound.color)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 2) {
                    Text(sound.rawValue)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .white : AppColors.textPrimary)
                    
                    Text(sound.description)
                        .font(.system(size: 13))
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Spacer()
                
                // Selection indicator
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(sound.color)
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(colorScheme == .dark ? AppColors.surfaceDark : .white)
                    .shadow(color: .black.opacity(colorScheme == .dark ? 0.3 : 0.06), radius: 8, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? sound.color.opacity(0.5) : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Compact Ambient Sound Button
struct AmbientSoundButton: View {
    @ObservedObject var soundManager: AmbientSoundManager
    @State private var showPicker = false
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Button(action: { showPicker = true }) {
            HStack(spacing: 8) {
                Image(systemName: soundManager.currentSound.icon)
                    .font(.system(size: 14))
                
                Text(soundManager.currentSound == .none ? L10n.shared.addSound : soundManager.currentSound.localizedName)
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundColor(soundManager.currentSound == .none ? AppColors.textSecondary : soundManager.currentSound.color)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(soundManager.currentSound == .none 
                        ? (colorScheme == .dark ? Color.white.opacity(0.1) : Color.gray.opacity(0.1))
                        : soundManager.currentSound.color.opacity(0.15))
            )
        }
        .sheet(isPresented: $showPicker) {
            AmbientSoundPicker(soundManager: soundManager, isPresented: $showPicker)
        }
    }
}
