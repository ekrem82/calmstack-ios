//
//  NotificationManager.swift
//  CalmStack
//
//  Push notifications and reminders for user engagement
//

import SwiftUI
import UserNotifications
import Combine

// MARK: - Notification Manager
@MainActor
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    @Published var isAuthorized = false
    @Published var livesFullReminderEnabled: Bool {
        didSet {
            UserDefaults.standard.set(livesFullReminderEnabled, forKey: "livesFullReminder")
            updateScheduledNotifications()
        }
    }
    
    @Published var dailyBonusReminderEnabled: Bool {
        didSet {
            UserDefaults.standard.set(dailyBonusReminderEnabled, forKey: "dailyBonusReminder")
            updateScheduledNotifications()
        }
    }
    
    @Published var streakReminderEnabled: Bool {
        didSet {
            UserDefaults.standard.set(streakReminderEnabled, forKey: "streakReminder")
            updateScheduledNotifications()
        }
    }
    
    @Published var reminderTime: Date {
        didSet {
            UserDefaults.standard.set(reminderTime, forKey: "reminderTime")
            updateScheduledNotifications()
        }
    }
    
    private let center = UNUserNotificationCenter.current()
    
    init() {
        self.livesFullReminderEnabled = UserDefaults.standard.bool(forKey: "livesFullReminder")
        self.dailyBonusReminderEnabled = UserDefaults.standard.bool(forKey: "dailyBonusReminder")
        self.streakReminderEnabled = UserDefaults.standard.bool(forKey: "streakReminder")
        
        // Default motivational to true if not set
        if UserDefaults.standard.object(forKey: "motivationalNotifications") == nil {
            self.motivationalNotificationsEnabled = true
        } else {
            self.motivationalNotificationsEnabled = UserDefaults.standard.bool(forKey: "motivationalNotifications")
        }
        
        if let savedTime = UserDefaults.standard.object(forKey: "reminderTime") as? Date {
            self.reminderTime = savedTime
        } else {
            // Default to 9:00 AM
            var components = DateComponents()
            components.hour = 9
            components.minute = 0
            self.reminderTime = Calendar.current.date(from: components) ?? Date()
        }
        
        checkAuthorizationStatus()
    }
    
    // MARK: - Authorization
    func requestAuthorization() async {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            await MainActor.run {
                self.isAuthorized = granted
                if granted {
                    self.livesFullReminderEnabled = true
                    self.dailyBonusReminderEnabled = true
                }
            }
        } catch {
            print("Notification authorization error: \(error)")
        }
    }
    
    private func checkAuthorizationStatus() {
        center.getNotificationSettings { settings in
            Task { @MainActor in
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    // MARK: - Scheduling
    private func updateScheduledNotifications() {
        // Remove all pending notifications first
        center.removeAllPendingNotificationRequests()
        
        guard isAuthorized else { return }
        
        if livesFullReminderEnabled {
            scheduleLivesFullReminder()
        }
        
        if dailyBonusReminderEnabled {
            scheduleDailyBonusReminder()
        }
        
        if streakReminderEnabled {
            scheduleStreakReminder()
        }
        
        if motivationalNotificationsEnabled {
            scheduleMotivationalNotifications()
        }
    }
    
    // MARK: - Localized Notification Strings
    private var livesFullTitle: String {
        switch L10n.shared.currentLanguage {
        case .turkish: return "Canlar Doldu! ❤️"
        case .spanish: return "¡Vidas Llenas! ❤️"
        case .german: return "Leben voll! ❤️"
        case .french: return "Vies Pleines! ❤️"
        case .arabic: return "الأرواح ممتلئة! ❤️"
        case .chinese: return "生命值已满！❤️"
        case .japanese: return "ライフ満タン！❤️"
        case .korean: return "생명 가득! ❤️"
        case .portuguese: return "Vidas Cheias! ❤️"
        default: return "Lives Full! ❤️"
        }
    }
    
    private var livesFullBody: String {
        switch L10n.shared.currentLanguage {
        case .turkish: return "Canların yenilendi. CalmStack oynamaya hazırsın!"
        case .spanish: return "Tus vidas se han regenerado. ¡Es hora de jugar!"
        case .german: return "Deine Leben haben sich regeneriert. Zeit zu spielen!"
        case .french: return "Tes vies sont régénérées. Prêt à jouer!"
        case .arabic: return "تجددت أرواحك. حان وقت اللعب!"
        case .chinese: return "你的生命值已恢复。准备开始游戏吧！"
        case .japanese: return "ライフが回復しました。プレイしよう！"
        case .korean: return "생명이 재생되었습니다. 플레이할 준비가 되었어요!"
        case .portuguese: return "Suas vidas foram regeneradas. Hora de jogar!"
        default: return "Your lives have regenerated. Time to play CalmStack!"
        }
    }
    
    private var dailyBonusTitle: String {
        switch L10n.shared.currentLanguage {
        case .turkish: return "Günlük Bonus Hazır! 🎁"
        case .spanish: return "¡Bono Diario Listo! 🎁"
        case .german: return "Täglicher Bonus bereit! 🎁"
        case .french: return "Bonus Quotidien Prêt! 🎁"
        case .arabic: return "المكافأة اليومية جاهزة! 🎁"
        case .chinese: return "每日奖励已准备好！🎁"
        case .japanese: return "デイリーボーナス準備完了！🎁"
        case .korean: return "일일 보너스 준비 완료! 🎁"
        case .portuguese: return "Bônus Diário Pronto! 🎁"
        default: return "Daily Bonus Ready! 🎁"
        }
    }
    
    private var dailyBonusBody: String {
        switch L10n.shared.currentLanguage {
        case .turkish: return "Bugün ücretsiz +2 bonus canını al!"
        case .spanish: return "¡Reclama tus +2 vidas bonus gratis hoy!"
        case .german: return "Hole dir heute deine +2 Bonusleben!"
        case .french: return "Réclame tes +2 vies bonus gratuites!"
        case .arabic: return "احصل على +2 أرواح إضافية مجانية اليوم!"
        case .chinese: return "今天领取免费+2奖励生命！"
        case .japanese: return "今日の無料+2ボーナスライフを受け取ろう！"
        case .korean: return "오늘 무료 +2 보너스 생명을 받으세요!"
        case .portuguese: return "Resgate suas +2 vidas bônus grátis hoje!"
        default: return "Claim your free +2 bonus lives today!"
        }
    }
    
    private var streakTitle: String {
        switch L10n.shared.currentLanguage {
        case .turkish: return "Serini Koru! 🔥"
        case .spanish: return "¡Mantén tu Racha! 🔥"
        case .german: return "Halte deine Serie! 🔥"
        case .french: return "Garde ta Série! 🔥"
        case .arabic: return "حافظ على سلسلتك! 🔥"
        case .chinese: return "保持连续！🔥"
        case .japanese: return "連続記録を維持しよう！🔥"
        case .korean: return "연속 기록을 유지하세요! 🔥"
        case .portuguese: return "Mantenha sua Sequência! 🔥"
        default: return "Keep Your Streak! 🔥"
        }
    }
    
    private var streakBody: String {
        switch L10n.shared.currentLanguage {
        case .turkish: return "Serisini bozma! Bugün hızlı bir oyun oyna."
        case .spanish: return "¡No pierdas tu racha! Juega hoy."
        case .german: return "Brich deine Serie nicht! Spiele heute."
        case .french: return "Ne perds pas ta série! Joue aujourd'hui."
        case .arabic: return "لا تكسر سلسلتك! العب اليوم."
        case .chinese: return "不要断开连续！今天玩一局吧。"
        case .japanese: return "連続記録を途切れさせないで！今日もプレイしよう。"
        case .korean: return "연속 기록을 깨지 마세요! 오늘 플레이하세요."
        case .portuguese: return "Não perca sua sequência! Jogue hoje."
        default: return "Don't break your streak! Play a quick game today."
        }
    }
    
    private func scheduleLivesFullReminder() {
        let content = UNMutableNotificationContent()
        content.title = livesFullTitle
        content.body = livesFullBody
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2 * 60 * 60, repeats: false)
        let request = UNNotificationRequest(identifier: "livesFull", content: content, trigger: trigger)
        center.add(request)
    }
    
    private func scheduleDailyBonusReminder() {
        let content = UNMutableNotificationContent()
        content.title = dailyBonusTitle
        content.body = dailyBonusBody
        content.sound = .default
        
        let dateComponents = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "dailyBonus", content: content, trigger: trigger)
        center.add(request)
    }
    
    private func scheduleStreakReminder() {
        let content = UNMutableNotificationContent()
        content.title = streakTitle
        content.body = streakBody
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = 20
        dateComponents.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "streak", content: content, trigger: trigger)
        center.add(request)
    }
    
    // MARK: - Schedule Lives Full After Use
    func scheduleLivesFullAfterRegeneration(minutes: Int) {
        guard isAuthorized && livesFullReminderEnabled else { return }
        center.removePendingNotificationRequests(withIdentifiers: ["livesFull"])
        
        let content = UNMutableNotificationContent()
        content.title = livesFullTitle
        content.body = livesFullBody
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: Double(minutes * 60), repeats: false)
        
        let request = UNNotificationRequest(identifier: "livesFull", content: content, trigger: trigger)
        center.add(request)
    }
    
    // MARK: - Motivational Notifications (Every 4 Hours)
    @Published var motivationalNotificationsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(motivationalNotificationsEnabled, forKey: "motivationalNotifications")
            updateScheduledNotifications()
        }
    }
    
    // Language-aware motivational messages (4 messages per language - one for each notification slot)
    private var motivationalMessages: [(title: String, body: String)] {
        switch L10n.shared.currentLanguage {
        case .turkish:
            return [
                ("🧠 Beyin Antrenmanı Zamanı!", "Birkaç dakikalık zihinsel egzersiz odaklanmanı artırır."),
                ("⭐ Harika Gidiyorsun!", "Serisini sürdür! Beynin sana teşekkür ediyor."),
                ("💪 Zihnini Çalıştır", "Zihinsel sağlık, fiziksel sağlık kadar önemli!"),
                ("🔥 Keskin Kal!", "Bugün hızlı bir beyin oyunu oyna.")
            ]
        case .spanish:
            return [
                ("🧠 ¡Hora de Entrenar!", "Unos minutos de ejercicio mental mejoran tu enfoque."),
                ("⭐ ¡Lo Estás Haciendo Genial!", "¡Mantén tu racha! Tu cerebro te lo agradece."),
                ("💪 Entrena Tu Mente", "¡La salud mental es tan importante como la física!"),
                ("🔥 ¡Mantente Agudo!", "Juega hoy un juego rápido.")
            ]
        case .german:
            return [
                ("🧠 Gehirntraining Zeit!", "Ein paar Minuten mentales Training verbessern deinen Fokus."),
                ("⭐ Du machst es toll!", "Halte deine Serie! Dein Gehirn dankt es dir."),
                ("💪 Trainiere Deinen Geist", "Mentale Gesundheit ist genauso wichtig wie körperliche!"),
                ("🔥 Bleib Scharf!", "Spiele heute ein schnelles Spiel.")
            ]
        case .french:
            return [
                ("🧠 C'est l'Heure!", "Quelques minutes d'exercice mental améliorent ta concentration."),
                ("⭐ Tu Gères!", "Garde ta série! Ton cerveau te remercie."),
                ("💪 Entraîne Ton Esprit", "La santé mentale est aussi importante que physique!"),
                ("🔥 Reste Vif!", "Joue un jeu rapide aujourd'hui.")
            ]
        case .arabic:
            return [
                ("🧠 وقت تدريب الدماغ!", "بضع دقائق من التمرين الذهني تحسن تركيزك."),
                ("⭐ أنت رائع!", "حافظ على سلسلتك! دماغك يشكرك."),
                ("💪 درب عقلك", "الصحة العقلية مهمة كالصحة الجسدية!"),
                ("🔥 ابق حادًا!", "العب لعبة سريعة اليوم.")
            ]
        case .chinese:
            return [
                ("🧠 大脑训练时间！", "几分钟的脑力锻炼可以提高你的专注力。"),
                ("⭐ 你做得很棒！", "保持连续！你的大脑感谢你。"),
                ("💪 训练你的大脑", "心理健康和身体健康同样重要！"),
                ("🔥 保持敏锐！", "今天来一局快速游戏吧。")
            ]
        case .japanese:
            return [
                ("🧠 脳トレの時間！", "数分の脳トレで集中力がアップします。"),
                ("⭐ 素晴らしい！", "連続記録を維持！脳が感謝しています。"),
                ("💪 脳を鍛えよう", "メンタルヘルスは身体の健康と同じくらい大切！"),
                ("🔥 シャープに！", "今日はクイックゲームをプレイしよう。")
            ]
        case .korean:
            return [
                ("🧠 두뇌 훈련 시간!", "몇 분의 정신 운동이 집중력을 높여줍니다."),
                ("⭐ 잘하고 있어요!", "연속 기록을 유지하세요! 두뇌가 고마워해요."),
                ("💪 마음을 훈련하세요", "정신 건강은 신체 건강만큼 중요해요!"),
                ("🔥 날카롭게!", "오늘 빠른 게임을 플레이하세요.")
            ]
        case .portuguese:
            return [
                ("🧠 Hora do Treino!", "Alguns minutos de exercício mental melhoram seu foco."),
                ("⭐ Você Está Indo Bem!", "Mantenha sua sequência! Seu cérebro agradece."),
                ("💪 Treine Sua Mente", "Saúde mental é tão importante quanto física!"),
                ("🔥 Fique Afiado!", "Jogue um jogo rápido hoje.")
            ]
        default: // English
            return [
                ("🧠 Brain Training Time!", "A few minutes of mental exercise can boost your focus."),
                ("⭐ You're Doing Great!", "Keep that streak going! Your brain thanks you."),
                ("💪 Train Your Mind", "Mental fitness is just as important as physical fitness!"),
                ("🔥 Stay Sharp!", "Play a quick brain game today.")
            ]
        }
    }
    
    func scheduleMotivationalNotifications() {
        guard isAuthorized && motivationalNotificationsEnabled else { return }
        
        // Schedule notifications every 4 hours (between 9 AM - 9 PM)
        let hoursToSchedule = [9, 13, 17, 21] // 9 AM, 1 PM, 5 PM, 9 PM
        let messages = motivationalMessages
        
        for (index, hour) in hoursToSchedule.enumerated() {
            let message = messages[index % messages.count]
            
            let content = UNMutableNotificationContent()
            content.title = message.title
            content.body = message.body
            content.sound = .default
            
            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = 0
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(identifier: "motivation_\(index)", content: content, trigger: trigger)
            center.add(request)
        }
    }
    
    // MARK: - Badge Update
    func updateBadge(count: Int) {
        center.setBadgeCount(count)
    }
    
    func clearBadge() {
        center.setBadgeCount(0)
    }
}

// MARK: - Notification Settings View
struct NotificationSettingsView: View {
    @ObservedObject var notificationManager: NotificationManager
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        List {
            if !notificationManager.isAuthorized {
                Section {
                    Button {
                        Task {
                            await notificationManager.requestAuthorization()
                        }
                    } label: {
                        HStack {
                            Image(systemName: "bell.badge.fill")
                                .foregroundColor(.blue)
                            Text("Enable Notifications")
                        }
                    }
                } footer: {
                    Text("Allow notifications to get reminders about your lives, daily bonuses, and streaks.")
                }
            } else {
                Section("Reminders") {
                    Toggle(isOn: $notificationManager.livesFullReminderEnabled) {
                        Label("Lives Full", systemImage: "heart.fill")
                    }
                    
                    Toggle(isOn: $notificationManager.dailyBonusReminderEnabled) {
                        Label("Daily Bonus", systemImage: "gift.fill")
                    }
                    
                    Toggle(isOn: $notificationManager.streakReminderEnabled) {
                        Label("Streak Reminder", systemImage: "flame.fill")
                    }
                }
                
                Section {
                    Toggle(isOn: $notificationManager.motivationalNotificationsEnabled) {
                        Label("Motivational Messages", systemImage: "sparkles")
                    }
                } header: {
                    Text("Motivation")
                } footer: {
                    Text("Encouraging messages every 4 hours (9 AM, 1 PM, 5 PM, 9 PM)")
                }
                
                Section("Reminder Time") {
                    DatePicker(
                        "Daily Reminder",
                        selection: $notificationManager.reminderTime,
                        displayedComponents: .hourAndMinute
                    )
                }
            }
        }
        .navigationTitle("Notifications")
    }
}
