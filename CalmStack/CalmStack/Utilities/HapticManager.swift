//
//  HapticManager.swift
//  CalmStack
//
//  Soft haptic feedback for elderly-friendly experience
//

import UIKit

class HapticManager {
    static let shared = HapticManager()
    
    private init() {}
    
    // Light haptic for shape placement
    func playPlacementHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred(intensity: 0.5) // Very gentle
    }
    
    // Soft haptic for zone completion
    func playZoneCompleteHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred(intensity: 0.6) // Gentle
    }
    
    // Very light haptic for invalid placement
    func playInvalidPlacementHaptic() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }
    
    // Success haptic for reward
    func playSuccessHaptic() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}
