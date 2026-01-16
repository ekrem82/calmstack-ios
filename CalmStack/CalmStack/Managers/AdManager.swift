//
//  AdManager.swift
//  CalmStack
//
//  Google AdMob Rewarded Video Integration
//

import SwiftUI
import GoogleMobileAds
import Combine

class AdManager: NSObject, ObservableObject {
    static let shared = AdManager()
    
    @Published var isAdReady: Bool = false
    @Published var isAdLoading: Bool = false
    @Published var rewardEarned: Bool = false
    @Published var lastError: String?
    @Published var loadAttempts: Int = 0
    
    private var rewardedAd: GADRewardedAd?
    private var rewardCompletion: ((Bool, RewardType?) -> Void)?
    private let maxRetryAttempts = 3
    private var retryWorkItem: DispatchWorkItem?
    
    // Ad Unit IDs
    private let appID = "ca-app-pub-5046753268407115~8834335617"
    private let rewardedAdUnitID: String = {
        #if DEBUG
        return "ca-app-pub-3940256099942544/1712485313" // Test ID
        #else
        return "ca-app-pub-5046753268407115/6607805135" // Production ID
        #endif
    }()
    
    static func configure() {
        GADMobileAds.sharedInstance().start(completionHandler: nil)
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = ["GADSimulatorID"]
    }
    
    override init() {
        super.init()
        loadRewardedAd()
    }
    
    func loadRewardedAd() {
        guard !isAdLoading else { return }
        
        // Cancel any pending retry
        retryWorkItem?.cancel()
        
        isAdLoading = true
        isAdReady = false
        lastError = nil
        
        let request = GADRequest()
        GADRewardedAd.load(withAdUnitID: rewardedAdUnitID, request: request) { [weak self] ad, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isAdLoading = false
                
                if let error = error {
                    self.lastError = error.localizedDescription
                    print("Failed to load rewarded ad (attempt \(self.loadAttempts + 1)): \(error.localizedDescription)")
                    self.isAdReady = false
                    self.loadAttempts += 1
                    
                    // Retry with exponential backoff
                    if self.loadAttempts < self.maxRetryAttempts {
                        let delay = Double(self.loadAttempts) * 5.0 // 5s, 10s, 15s
                        self.retryWorkItem = DispatchWorkItem { [weak self] in
                            self?.loadRewardedAd()
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: self.retryWorkItem!)
                    }
                    return
                }
                
                self.loadAttempts = 0 // Reset on success
                self.rewardedAd = ad
                self.rewardedAd?.fullScreenContentDelegate = self
                self.isAdReady = true
                self.lastError = nil
                print("Rewarded ad loaded successfully")
            }
        }
    }
    
    func showRewardedAd(completion: @escaping (Bool, RewardType?) -> Void) {
        guard let rewardedAd = rewardedAd, isAdReady else {
            // Provide feedback about why ad can't be shown
            if isAdLoading {
                lastError = L10n.shared.currentLanguage == .turkish ?
                    "Reklam yükleniyor, lütfen bekleyin..." :
                    "Ad is loading, please wait..."
            } else if loadAttempts >= maxRetryAttempts {
                lastError = L10n.shared.currentLanguage == .turkish ?
                    "Reklam yüklenemedi. İnternet bağlantınızı kontrol edin." :
                    "Could not load ad. Please check your internet connection."
            }
            
            // Try to load a new ad for next time
            if !isAdLoading {
                loadAttempts = 0 // Reset for fresh attempt
                loadRewardedAd()
            }
            completion(false, nil)
            return
        }
        
        rewardCompletion = completion
        rewardEarned = false
        lastError = nil
        
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            lastError = L10n.shared.currentLanguage == .turkish ?
                "Reklam gösterilemiyor" :
                "Cannot display ad"
            completion(false, nil)
            return
        }
        
        rewardedAd.present(fromRootViewController: rootViewController) {
            // Reward granted - user watched full ad
            self.rewardEarned = true
        }
    }
    
    /// Force retry loading ads (user-initiated)
    func retryLoadingAd() {
        loadAttempts = 0
        loadRewardedAd()
    }
}

// MARK: - GADFullScreenContentDelegate
extension AdManager: GADFullScreenContentDelegate {
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        // Ad was dismissed
        if rewardEarned {
            // User watched the full ad - grant reward
            let rewardTypes: [RewardType] = [
                .undoLastPlacement,
                .resetBalanceArea,
                .slowElementAppearance(duration: 15)
            ]
            let selectedReward = rewardTypes.randomElement() ?? .undoLastPlacement
            rewardCompletion?(true, selectedReward)
        } else {
            // Ad was skipped or failed
            rewardCompletion?(false, nil)
        }
        
        rewardCompletion = nil
        loadRewardedAd() // Preload next ad
    }
    
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("Failed to present ad: \(error.localizedDescription)")
        lastError = error.localizedDescription
        rewardCompletion?(false, nil)
        rewardCompletion = nil
        loadRewardedAd()
    }
}

