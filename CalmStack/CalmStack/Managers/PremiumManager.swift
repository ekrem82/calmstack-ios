//
//  PremiumManager.swift
//  CalmStack
//
//  In-App Purchase management for Premium features
//

import SwiftUI
import StoreKit
import Combine

@MainActor
class PremiumManager: ObservableObject {
    static let shared = PremiumManager()
    
    // Product IDs - these must match App Store Connect
    static let weeklyProductId = "com.calmstack.premium.weekly"
    static let monthlyProductId = "com.calmstack.premium.monthly"
    static let yearlyProductId = "com.calmstack.premium.yearly"
    
    @Published var isPremium: Bool {
        didSet {
            UserDefaults.standard.set(isPremium, forKey: "isPremium")
        }
    }
    
    @Published var products: [Product] = []
    @Published var purchasedProductIDs: Set<String> = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var restoreMessage: String?
    
    private var updateListenerTask: Task<Void, Error>?
    
    // Premium benefits
    var hasUnlimitedLives: Bool { isPremium }
    var hasNoAds: Bool { isPremium }
    var hasAllThemes: Bool { isPremium }
    var hasPrioritySupport: Bool { isPremium }
    
    // Current subscription plan name
    var currentPlanName: String {
        if purchasedProductIDs.contains(PremiumManager.yearlyProductId) {
            return L10n.shared.currentLanguage == .turkish ? "Yıllık Premium" : "Yearly Premium"
        } else if purchasedProductIDs.contains(PremiumManager.monthlyProductId) {
            return L10n.shared.currentLanguage == .turkish ? "Aylık Premium" : "Monthly Premium"
        } else if purchasedProductIDs.contains(PremiumManager.weeklyProductId) {
            return L10n.shared.currentLanguage == .turkish ? "Haftalık Premium" : "Weekly Premium"
        }
        return "CalmStack Premium"
    }
    
    var currentPlanPeriod: String {
        if purchasedProductIDs.contains(PremiumManager.yearlyProductId) {
            return L10n.shared.currentLanguage == .turkish ? "Yıllık olarak yenilenir" : "Renews yearly"
        } else if purchasedProductIDs.contains(PremiumManager.monthlyProductId) {
            return L10n.shared.currentLanguage == .turkish ? "Aylık olarak yenilenir" : "Renews monthly"
        } else if purchasedProductIDs.contains(PremiumManager.weeklyProductId) {
            return L10n.shared.currentLanguage == .turkish ? "Haftalık olarak yenilenir" : "Renews weekly"
        }
        return L10n.shared.currentLanguage == .turkish ? "Aboneliğiniz otomatik yenilenir" : "Your subscription renews automatically"
    }
    
    init() {
        self.isPremium = UserDefaults.standard.bool(forKey: "isPremium")
        
        // Listen for transaction updates
        updateListenerTask = listenForTransactions()
        
        // Load products
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }
    
    deinit {
        updateListenerTask?.cancel()
    }
    
    // MARK: - Load Products
    
    func loadProducts() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let productIDs = [
                PremiumManager.weeklyProductId,
                PremiumManager.monthlyProductId,
                PremiumManager.yearlyProductId
            ]
            
            products = try await Product.products(for: productIDs)
            products.sort { $0.price < $1.price }
        } catch {
            errorMessage = "Ürünler yüklenemedi: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    // MARK: - Purchase
    
    func purchase(_ product: Product) async throws -> Bool {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await updatePurchasedProducts()
                await transaction.finish()
                isLoading = false
                return true
                
            case .userCancelled:
                isLoading = false
                return false
                
            case .pending:
                isLoading = false
                return false
                
            @unknown default:
                isLoading = false
                return false
            }
        } catch {
            errorMessage = "Satın alma başarısız: \(error.localizedDescription)"
            isLoading = false
            throw error
        }
    }
    
    // MARK: - Restore Purchases
    
    func restorePurchases() async {
        isLoading = true
        restoreMessage = nil
        
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
            
            if purchasedProductIDs.isEmpty {
                restoreMessage = L10n.shared.currentLanguage == .turkish ?
                    "Geri yüklenecek satın alım bulunamadı" :
                    "No purchases to restore"
            } else {
                restoreMessage = L10n.shared.currentLanguage == .turkish ?
                    "Satın alımlar başarıyla geri yüklendi!" :
                    "Purchases restored successfully!"
            }
        } catch {
            restoreMessage = L10n.shared.currentLanguage == .turkish ?
                "Geri yükleme başarısız: \(error.localizedDescription)" :
                "Restore failed: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    // MARK: - Check Entitlements
    
    private func updatePurchasedProducts() async {
        var purchased: Set<String> = []
        
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                purchased.insert(transaction.productID)
            } catch {
                continue
            }
        }
        
        purchasedProductIDs = purchased
        isPremium = !purchased.isEmpty
    }
    
    nonisolated private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let signedType):
            return signedType
        case .unverified:
            throw StoreError.failedVerification
        }
    }
    
    private func listenForTransactions() -> Task<Void, Error> {
        return Task.detached {
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    await self.updatePurchasedProducts()
                    await transaction.finish()
                } catch {
                    continue
                }
            }
        }
    }
}

enum StoreError: Error {
    case failedVerification
}

// MARK: - Premium Benefits View
struct PremiumBenefitsView: View {
    @ObservedObject var premiumManager = PremiumManager.shared
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    @State private var animateCrown = false
    @State private var glowAnimation = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Animated gradient background
                LinearGradient(
                    colors: colorScheme == .dark
                        ? [Color(red: 0.05, green: 0.05, blue: 0.15), Color(red: 0.1, green: 0.05, blue: 0.2)]
                        : [Color(red: 0.98, green: 0.97, blue: 1.0), Color(red: 0.95, green: 0.93, blue: 1.0)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Premium users see subscription management
                        if premiumManager.isPremium {
                            subscriberView
                        } else {
                            // Non-premium users see purchase options
                            purchaseView
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                animateCrown = true
                glowAnimation = true
            }
        }
    }
    
    // MARK: - Subscriber View (Premium Active)
    private var subscriberView: some View {
        VStack(spacing: 24) {
            // Premium Active Header
            VStack(spacing: 16) {
                ZStack {
                    // Glow effect
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.yellow.opacity(0.4), Color.clear],
                                center: .center,
                                startRadius: 30,
                                endRadius: 80
                            )
                        )
                        .frame(width: 160, height: 160)
                        .scaleEffect(glowAnimation ? 1.2 : 1.0)
                    
                    Image(systemName: "crown.fill")
                        .font(.system(size: 70))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.yellow, .orange, .yellow],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .scaleEffect(animateCrown ? 1.1 : 1.0)
                        .shadow(color: .yellow.opacity(0.5), radius: 15, y: 5)
                }
                
                Text(L10n.shared.currentLanguage == .turkish ? "Premium Aktif" : "Premium Active")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.yellow, .orange],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text(L10n.shared.currentLanguage == .turkish ?
                     "Tüm premium özelliklerin kilidini açtın!" :
                     "You've unlocked all premium features!")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 30)
            
            // Current Plan Card
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(L10n.shared.currentLanguage == .turkish ? "Mevcut Planınız" : "Your Current Plan")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(premiumManager.currentPlanName)
                            .font(.title3.bold())
                    }
                    
                    Spacer()
                    
                    Image(systemName: "checkmark.seal.fill")
                        .font(.title)
                        .foregroundColor(.green)
                }
                
                Divider()
                
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.blue)
                    Text(premiumManager.currentPlanPeriod)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.white)
                    .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
            )
            .padding(.horizontal)
            
            // Active Benefits
            VStack(alignment: .leading, spacing: 12) {
                Text(L10n.shared.currentLanguage == .turkish ? "Aktif Ayrıcalıklarınız" : "Your Active Benefits")
                    .font(.headline)
                    .padding(.horizontal)
                
                VStack(spacing: 12) {
                    ActiveBenefitRow(icon: "heart.fill", color: .red,
                                    title: L10n.shared.currentLanguage == .turkish ? "Sınırsız Can" : "Unlimited Lives",
                                    status: "∞")
                    
                    ActiveBenefitRow(icon: "rectangle.slash", color: .green,
                                    title: L10n.shared.currentLanguage == .turkish ? "Reklamsız Deneyim" : "Ad-Free Experience",
                                    status: L10n.shared.currentLanguage == .turkish ? "Aktif" : "Active")
                    
                    ActiveBenefitRow(icon: "paintpalette.fill", color: .purple,
                                    title: L10n.shared.currentLanguage == .turkish ? "Premium Temalar" : "Premium Themes",
                                    status: "4")
                    
                    ActiveBenefitRow(icon: "star.fill", color: .orange,
                                    title: L10n.shared.currentLanguage == .turkish ? "Öncelikli Destek" : "Priority Support",
                                    status: "24/7")
                }
                .padding(.horizontal)
            }
            
            // Manage Subscription Button
            Button(action: {
                // Opens native App Store subscription management sheet
                Task {
                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                        try? await AppStore.showManageSubscriptions(in: windowScene)
                    }
                }
            }) {
                HStack {
                    Image(systemName: "gear")
                    Text(L10n.shared.currentLanguage == .turkish ? "Aboneliği Yönet" : "Manage Subscription")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        colors: [Color.blue, Color.purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(14)
            }
            .padding(.horizontal)
            
            // Other Plans Section
            VStack(alignment: .leading, spacing: 12) {
                Text(L10n.shared.currentLanguage == .turkish ? "Planı Değiştir" : "Change Plan")
                    .font(.headline)
                    .padding(.horizontal)
                
                Text(L10n.shared.currentLanguage == .turkish ?
                     "Farklı bir plana geçmek için aşağıdan seçin. Apple otomatik olarak farkı hesaplar." :
                     "Select below to switch plans. Apple will automatically calculate the difference.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                
                // Show other plan options
                VStack(spacing: 8) {
                    OtherPlanRow(
                        productId: PremiumManager.weeklyProductId,
                        name: L10n.shared.currentLanguage == .turkish ? "Haftalık" : "Weekly",
                        price: "$1.99",
                        isCurrent: premiumManager.purchasedProductIDs.contains(PremiumManager.weeklyProductId),
                        premiumManager: premiumManager
                    )
                    
                    OtherPlanRow(
                        productId: PremiumManager.monthlyProductId,
                        name: L10n.shared.currentLanguage == .turkish ? "Aylık" : "Monthly",
                        price: "$4.99",
                        isCurrent: premiumManager.purchasedProductIDs.contains(PremiumManager.monthlyProductId),
                        premiumManager: premiumManager
                    )
                    
                    OtherPlanRow(
                        productId: PremiumManager.yearlyProductId,
                        name: L10n.shared.currentLanguage == .turkish ? "Yıllık" : "Yearly",
                        price: "$29.99",
                        savings: L10n.shared.currentLanguage == .turkish ? "%50 tasarruf" : "Save 50%",
                        isCurrent: premiumManager.purchasedProductIDs.contains(PremiumManager.yearlyProductId),
                        premiumManager: premiumManager
                    )
                }
                .padding(.horizontal)
            }
            
            Spacer().frame(height: 40)
        }
    }
    
    // MARK: - Purchase View (Non-Premium)
    private var purchaseView: some View {
        VStack(spacing: 24) {
            // Header with animated crown
            VStack(spacing: 16) {
                ZStack {
                    // Glow effect
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.yellow.opacity(0.3), Color.clear],
                                center: .center,
                                startRadius: 20,
                                endRadius: 70
                            )
                        )
                        .frame(width: 140, height: 140)
                        .scaleEffect(glowAnimation ? 1.3 : 1.0)
                    
                    Image(systemName: "crown.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.yellow, .orange],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .scaleEffect(animateCrown ? 1.05 : 1.0)
                        .shadow(color: .orange.opacity(0.4), radius: 10, y: 3)
                }
                
                Text("CalmStack Premium")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                
                Text(L10n.shared.currentLanguage == .turkish ?
                     "Zihinsel antrenmanın tüm gücünü aç" :
                     "Unlock the full power of brain training")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 20)
            
            // Benefits with glow cards
            VStack(spacing: 12) {
                PremiumBenefitCard(icon: "heart.fill", color: .red,
                           title: L10n.shared.currentLanguage == .turkish ? "Sınırsız Can" : "Unlimited Lives",
                           subtitle: L10n.shared.currentLanguage == .turkish ? "Bekleme yok, istediğin kadar oyna" : "No waiting, play as much as you want")
                
                PremiumBenefitCard(icon: "rectangle.slash", color: .green,
                           title: L10n.shared.currentLanguage == .turkish ? "Reklamsız" : "No Ads",
                           subtitle: L10n.shared.currentLanguage == .turkish ? "Kesintisiz deneyim" : "Uninterrupted experience")
                
                PremiumBenefitCard(icon: "paintpalette.fill", color: .purple,
                           title: L10n.shared.currentLanguage == .turkish ? "Tüm Temalar" : "All Themes",
                           subtitle: L10n.shared.currentLanguage == .turkish ? "4 özel premium tema" : "4 exclusive premium themes")
                
                PremiumBenefitCard(icon: "star.fill", color: .orange,
                           title: L10n.shared.currentLanguage == .turkish ? "Öncelikli Destek" : "Priority Support",
                           subtitle: L10n.shared.currentLanguage == .turkish ? "7/24 destek" : "24/7 support")
            }
            .padding(.horizontal)
            
            // Products with enhanced styling
            if premiumManager.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
                    .padding(40)
            } else if let error = premiumManager.errorMessage {
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.title)
                        .foregroundColor(.orange)
                    Text(error)
                        .foregroundColor(.secondary)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                }
                .padding()
            } else if !premiumManager.products.isEmpty {
                VStack(spacing: 12) {
                    ForEach(premiumManager.products, id: \.id) { product in
                        EnhancedProductCard(product: product, premiumManager: premiumManager)
                    }
                }
                .padding(.horizontal)
            } else {
                // Fallback products
                VStack(spacing: 12) {
                    FallbackProductCard(title: L10n.shared.currentLanguage == .turkish ? "Haftalık" : "Weekly", price: "$1.99", period: "/week")
                    FallbackProductCard(title: L10n.shared.currentLanguage == .turkish ? "Aylık" : "Monthly", price: "$4.99", period: "/month", isPopular: true)
                    FallbackProductCard(title: L10n.shared.currentLanguage == .turkish ? "Yıllık" : "Yearly", price: "$29.99", period: "/year")
                }
                .padding(.horizontal)
            }
            
            // Restore purchases
            Button(action: {
                Task { await premiumManager.restorePurchases() }
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.clockwise")
                    Text(L10n.shared.currentLanguage == .turkish ? "Satın Alımları Geri Yükle" : "Restore Purchases")
                }
                .font(.subheadline)
                .foregroundColor(ThemeColors.primary)
            }
            
            if let restoreMsg = premiumManager.restoreMessage {
                Text(restoreMsg)
                    .font(.caption)
                    .foregroundColor(restoreMsg.contains("başarı") || restoreMsg.contains("success") ? .green : .orange)
            }
            
            // Legal text
            Text(L10n.shared.currentLanguage == .turkish ?
                 "Abonelik dönem sonunda otomatik yenilenir. İstediğiniz zaman iptal edebilirsiniz." :
                 "Subscription auto-renews at end of period. Cancel anytime.")
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer().frame(height: 30)
        }
    }
}

// MARK: - Active Benefit Row (for subscribers)
struct ActiveBenefitRow: View {
    let icon: String
    let color: Color
    let title: String
    let status: String
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
            }
            
            Text(title)
                .font(.subheadline)
            
            Spacer()
            
            Text(status)
                .font(.headline)
                .foregroundColor(.green)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.white)
        )
    }
}

// MARK: - Premium Benefit Card (for non-subscribers)
struct PremiumBenefitCard: View {
    let icon: String
    let color: Color
    let title: String
    let subtitle: String
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [color.opacity(0.3), color.opacity(0.1)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 25
                        )
                    )
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundColor(.green)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.white)
                .shadow(color: color.opacity(0.15), radius: 8, y: 3)
        )
    }
}

// MARK: - Other Plan Row (for subscribers to upgrade/change plan)
struct OtherPlanRow: View {
    let productId: String
    let name: String
    let price: String
    var savings: String? = nil
    var isCurrent: Bool = false
    @ObservedObject var premiumManager: PremiumManager
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Button(action: {
            if !isCurrent {
                // Just trigger purchase - Apple handles the rest with native sheet
                Task {
                    if let product = premiumManager.products.first(where: { $0.id == productId }) {
                        _ = try? await premiumManager.purchase(product)
                    } else {
                        await premiumManager.loadProducts()
                        if let product = premiumManager.products.first(where: { $0.id == productId }) {
                            _ = try? await premiumManager.purchase(product)
                        }
                    }
                }
            }
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(name)
                            .font(.subheadline.bold())
                            .foregroundColor(.primary)
                        
                        if isCurrent {
                            Text(L10n.shared.currentLanguage == .turkish ? "MEVCUT" : "CURRENT")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.green)
                                .cornerRadius(4)
                        }
                    }
                    
                    if let savings = savings {
                        Text(savings)
                            .font(.caption2)
                            .foregroundColor(.green)
                    }
                }
                
                Spacer()
                
                Text(price)
                    .font(.headline)
                    .foregroundColor(isCurrent ? .green : ThemeColors.primary)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.gray.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isCurrent ? Color.green : Color.clear, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(isCurrent)
    }
}

// MARK: - Enhanced Product Card
struct EnhancedProductCard: View {
    let product: Product
    @ObservedObject var premiumManager: PremiumManager
    @Environment(\.colorScheme) var colorScheme
    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var isPopular: Bool { product.id == PremiumManager.monthlyProductId }
    var isYearly: Bool { product.id == PremiumManager.yearlyProductId }
    
    var body: some View {
        Button(action: { purchase() }) {
            VStack(spacing: 0) {
                if isPopular {
                    Text(L10n.shared.currentLanguage == .turkish ? "EN POPÜLER" : "MOST POPULAR")
                        .font(.caption2.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(
                            LinearGradient(
                                colors: [.orange, .red],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
                
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(product.displayName)
                            .font(.headline)
                        
                        if isYearly {
                            Text(L10n.shared.currentLanguage == .turkish ? "En iyi değer! %50 tasarruf" : "Best value! Save 50%")
                                .font(.caption)
                                .foregroundColor(.green)
                        } else {
                            Text(product.description)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    if isPurchasing {
                        ProgressView()
                    } else {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(product.displayPrice)
                                .font(.title2.bold())
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: isPopular ? [.orange, .red] : [ThemeColors.primary, ThemeColors.primary],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            
                            if isYearly {
                                Text(L10n.shared.currentLanguage == .turkish ? "≈ $2.50/ay" : "≈ $2.50/mo")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .padding()
            }
            .background(
                RoundedRectangle(cornerRadius: isPopular ? 0 : 14)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.white)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        isPopular ?
                            LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing) :
                            LinearGradient(colors: [Color.clear], startPoint: .top, endPoint: .bottom),
                        lineWidth: isPopular ? 2 : 0
                    )
            )
            .shadow(color: isPopular ? .orange.opacity(0.2) : .black.opacity(0.05), radius: isPopular ? 10 : 5, y: 3)
        }
        .buttonStyle(.plain)
        .disabled(isPurchasing)
        .alert(L10n.shared.currentLanguage == .turkish ? "Hata" : "Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }
    
    private func purchase() {
        Task {
            isPurchasing = true
            do {
                _ = try await premiumManager.purchase(product)
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
            isPurchasing = false
        }
    }
}

struct BenefitRow: View {
    let icon: String
    let color: Color
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

struct ProductCard: View {
    let product: Product
    @ObservedObject var premiumManager: PremiumManager
    @Environment(\.colorScheme) var colorScheme
    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var isPopular: Bool {
        product.id == PremiumManager.monthlyProductId
    }
    
    var body: some View {
        Button(action: {
            Task {
                isPurchasing = true
                do {
                    let success = try await premiumManager.purchase(product)
                    if success {
                        // Purchase successful - premium status updated automatically
                    }
                } catch {
                    errorMessage = L10n.shared.currentLanguage == .turkish ?
                        "Satın alma başarısız: \(error.localizedDescription)" :
                        "Purchase failed: \(error.localizedDescription)"
                    showError = true
                }
                isPurchasing = false
            }
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(product.displayName)
                            .font(.headline)
                        
                        if isPopular {
                            Text(L10n.shared.currentLanguage == .turkish ? "EN POPÜLER" : "MOST POPULAR")
                                .font(.caption2.bold())
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.orange)
                                .cornerRadius(4)
                        }
                    }
                    
                    Text(product.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isPurchasing {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                } else {
                    Text(product.displayPrice)
                        .font(.title3.bold())
                        .foregroundColor(ThemeColors.primary)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isPopular ? Color.orange : Color.clear, lineWidth: 2)
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(premiumManager.isLoading || isPurchasing)
        .alert(L10n.shared.currentLanguage == .turkish ? "Hata" : "Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }
}

// MARK: - Fallback Product Card (when StoreKit products can't load)
struct FallbackProductCard: View {
    let title: String
    let price: String
    let period: String
    var isPopular: Bool = false
    @Environment(\.colorScheme) var colorScheme
    @State private var isLoading = false
    var onTap: (() -> Void)? = nil
    
    var body: some View {
        Button(action: {
            isLoading = true
            onTap?()
            // Reset loading after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                isLoading = false
            }
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(title)
                            .font(.headline)
                        
                        if isPopular {
                            Text(L10n.shared.currentLanguage == .turkish ? "EN POPÜLER" : "MOST POPULAR")
                                .font(.caption2.bold())
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.orange)
                                .cornerRadius(4)
                        }
                    }
                    
                    Text(L10n.shared.currentLanguage == .turkish ? 
                         "Bağlanmak için dokunun" : 
                         "Tap to connect to App Store")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
                
                Spacer()
                
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                } else {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(price)\(period)")
                            .font(.title3.bold())
                            .foregroundColor(ThemeColors.primary)
                        
                        Image(systemName: "arrow.clockwise")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.orange.opacity(0.5), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }
}
