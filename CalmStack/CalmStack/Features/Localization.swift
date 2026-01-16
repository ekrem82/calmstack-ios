//
//  Localization.swift
//  CalmStack
//
//  Complete multi-language support
//

import SwiftUI
import Combine

// MARK: - Supported Languages
enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case turkish = "tr"
    case spanish = "es"
    case german = "de"
    case french = "fr"
    case arabic = "ar"
    case chinese = "zh"
    case japanese = "ja"
    case korean = "ko"
    case portuguese = "pt"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .english: return "English"
        case .turkish: return "Türkçe"
        case .spanish: return "Español"
        case .german: return "Deutsch"
        case .french: return "Français"
        case .arabic: return "العربية"
        case .chinese: return "中文"
        case .japanese: return "日本語"
        case .korean: return "한국어"
        case .portuguese: return "Português"
        }
    }
    
    var flag: String {
        switch self {
        case .english: return "🇺🇸"
        case .turkish: return "🇹🇷"
        case .spanish: return "🇪🇸"
        case .german: return "🇩🇪"
        case .french: return "🇫🇷"
        case .arabic: return "🇸🇦"
        case .chinese: return "🇨🇳"
        case .japanese: return "🇯🇵"
        case .korean: return "🇰🇷"
        case .portuguese: return "🇧🇷"
        }
    }
}

// MARK: - Localized Strings
class L10n: ObservableObject {
    static var shared = L10n()
    
    @Published var currentLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: "appLanguage")
        }
    }
    
    init() {
        let saved = UserDefaults.standard.string(forKey: "appLanguage") ?? "en"
        currentLanguage = AppLanguage(rawValue: saved) ?? .english
    }
    
    // MARK: - General
    var appName: String { "CalmStack" }
    
    var start: String {
        switch currentLanguage {
        case .english: return "Start"
        case .turkish: return "Başla"
        case .spanish: return "Comenzar"
        case .german: return "Starten"
        case .french: return "Commencer"
        case .arabic: return "ابدأ"
        case .chinese: return "开始"
        case .japanese: return "始める"
        case .korean: return "시작"
        case .portuguese: return "Iniciar"
        }
    }
    
    var done: String {
        switch currentLanguage {
        case .english: return "Done"
        case .turkish: return "Tamam"
        case .spanish: return "Hecho"
        case .german: return "Fertig"
        case .french: return "Terminé"
        case .arabic: return "تم"
        case .chinese: return "完成"
        case .japanese: return "完了"
        case .korean: return "완료"
        case .portuguese: return "Feito"
        }
    }
    
    var cancel: String {
        switch currentLanguage {
        case .english: return "Cancel"
        case .turkish: return "İptal"
        case .spanish: return "Cancelar"
        case .german: return "Abbrechen"
        case .french: return "Annuler"
        case .arabic: return "إلغاء"
        case .chinese: return "取消"
        case .japanese: return "キャンセル"
        case .korean: return "취소"
        case .portuguese: return "Cancelar"
        }
    }
    
    var language: String {
        switch currentLanguage {
        case .english: return "Language"
        case .turkish: return "Dil"
        case .spanish: return "Idioma"
        case .german: return "Sprache"
        case .french: return "Langue"
        case .arabic: return "اللغة"
        case .chinese: return "语言"
        case .japanese: return "言語"
        case .korean: return "언어"
        case .portuguese: return "Idioma"
        }
    }
    
    var settings: String {
        switch currentLanguage {
        case .english: return "Settings"
        case .turkish: return "Ayarlar"
        case .spanish: return "Ajustes"
        case .german: return "Einstellungen"
        case .french: return "Paramètres"
        case .arabic: return "الإعدادات"
        case .chinese: return "设置"
        case .japanese: return "設定"
        case .korean: return "설정"
        case .portuguese: return "Configurações"
        }
    }
    
    var playAgain: String {
        switch currentLanguage {
        case .english: return "Play Again"
        case .turkish: return "Tekrar Oyna"
        case .spanish: return "Jugar de nuevo"
        case .german: return "Nochmal spielen"
        case .french: return "Rejouer"
        case .arabic: return "العب مجدداً"
        case .chinese: return "再玩一次"
        case .japanese: return "もう一度"
        case .korean: return "다시 플레이"
        case .portuguese: return "Jogar novamente"
        }
    }
    
    // MARK: - Exercise Type Translation Helper
    func localizedExerciseType(_ englishType: String) -> String {
        let lowerType = englishType.lowercased()
        
        // Game Mode exercises
        if lowerType.contains("reaction") { return reactionTap }
        if lowerType.contains("pattern") { return patternRecall }
        if lowerType.contains("tracking") { return visualTracking }
        if lowerType.contains("puzzle") || lowerType.contains("block") { return blockPuzzle }
        if lowerType.contains("color") { return colorMatch }
        if lowerType.contains("math") { return mathSprint }
        if lowerType.contains("word") { return wordFocus }
        
        // Calm Mode exercises (visual breathing, focus narrowing, etc.)
        if lowerType.contains("breathing") { return visualBreathing }
        if lowerType.contains("focus") { return focusNarrowing }
        if lowerType.contains("cooldown") { return attentionCooldown }
        if lowerType.contains("reset") { return mentalReset }
        
        return englishType
    }
    
    // MARK: - Dashboard
    var goodMorning: String {
        switch currentLanguage {
        case .english: return "Good morning"
        case .turkish: return "Günaydın"
        case .spanish: return "Buenos días"
        case .german: return "Guten Morgen"
        case .french: return "Bonjour"
        case .arabic: return "صباح الخير"
        case .chinese: return "早上好"
        case .japanese: return "おはようございます"
        case .korean: return "좋은 아침이에요"
        case .portuguese: return "Bom dia"
        }
    }
    
    var goodAfternoon: String {
        switch currentLanguage {
        case .english: return "Good afternoon"
        case .turkish: return "İyi öğlenler"
        case .spanish: return "Buenas tardes"
        case .german: return "Guten Tag"
        case .french: return "Bon après-midi"
        case .arabic: return "مساء الخير"
        case .chinese: return "下午好"
        case .japanese: return "こんにちは"
        case .korean: return "좋은 오후에요"
        case .portuguese: return "Boa tarde"
        }
    }
    
    var goodEvening: String {
        switch currentLanguage {
        case .english: return "Good evening"
        case .turkish: return "İyi akşamlar"
        case .spanish: return "Buenas noches"
        case .german: return "Guten Abend"
        case .french: return "Bonsoir"
        case .arabic: return "مساء الخير"
        case .chinese: return "晚上好"
        case .japanese: return "こんばんは"
        case .korean: return "좋은 저녁이에요"
        case .portuguese: return "Boa noite"
        }
    }
    
    var goodNight: String {
        switch currentLanguage {
        case .english: return "Good night"
        case .turkish: return "İyi geceler"
        case .spanish: return "Buenas noches"
        case .german: return "Gute Nacht"
        case .french: return "Bonne nuit"
        case .arabic: return "تصبح على خير"
        case .chinese: return "晚安"
        case .japanese: return "おやすみなさい"
        case .korean: return "좋은 밤이에요"
        case .portuguese: return "Boa noite"
        }
    }
    
    var readyForSession: String {
        switch currentLanguage {
        case .english: return "Ready for your session?"
        case .turkish: return "Seansa hazır mısın?"
        case .spanish: return "¿Listo para tu sesión?"
        case .german: return "Bereit für deine Sitzung?"
        case .french: return "Prêt pour ta session?"
        case .arabic: return "هل أنت مستعد لجلستك؟"
        case .chinese: return "准备好了吗？"
        case .japanese: return "セッションの準備はできましたか？"
        case .korean: return "세션 준비되셨나요?"
        case .portuguese: return "Pronto para sua sessão?"
        }
    }
    
    var dayStreak: String {
        switch currentLanguage {
        case .english: return "day streak"
        case .turkish: return "günlük seri"
        case .spanish: return "días seguidos"
        case .german: return "Tage Serie"
        case .french: return "jours consécutifs"
        case .arabic: return "سلسلة أيام"
        case .chinese: return "天连续"
        case .japanese: return "日連続"
        case .korean: return "일 연속"
        case .portuguese: return "dias seguidos"
        }
    }
    
    // MARK: - Modes
    var calmMode: String {
        switch currentLanguage {
        case .english: return "Calm Mode"
        case .turkish: return "Sakin Mod"
        case .spanish: return "Modo Calma"
        case .german: return "Ruhemodus"
        case .french: return "Mode Calme"
        case .arabic: return "وضع الهدوء"
        case .chinese: return "平静模式"
        case .japanese: return "カームモード"
        case .korean: return "평온 모드"
        case .portuguese: return "Modo Calmo"
        }
    }
    
    var gameMode: String {
        switch currentLanguage {
        case .english: return "Game Mode"
        case .turkish: return "Oyun Modu"
        case .spanish: return "Modo Juego"
        case .german: return "Spielmodus"
        case .french: return "Mode Jeu"
        case .arabic: return "وضع اللعب"
        case .chinese: return "游戏模式"
        case .japanese: return "ゲームモード"
        case .korean: return "게임 모드"
        case .portuguese: return "Modo Jogo"
        }
    }
    
    var mentalReset: String {
        switch currentLanguage {
        case .english: return "Mental reset exercises"
        case .turkish: return "Zihinsel sıfırlama egzersizleri"
        case .spanish: return "Ejercicios de reinicio mental"
        case .german: return "Mentale Reset-Übungen"
        case .french: return "Exercices de réinitialisation"
        case .arabic: return "تمارين إعادة التعيين الذهني"
        case .chinese: return "心理重置练习"
        case .japanese: return "メンタルリセット"
        case .korean: return "정신 리셋 운동"
        case .portuguese: return "Exercícios de reset mental"
        }
    }
    
    var focusChallenges: String {
        switch currentLanguage {
        case .english: return "Focus & reaction challenges"
        case .turkish: return "Odak ve tepki zorlukları"
        case .spanish: return "Desafíos de enfoque y reacción"
        case .german: return "Fokus- und Reaktionsübungen"
        case .french: return "Défis de concentration et réaction"
        case .arabic: return "تحديات التركيز ورد الفعل"
        case .chinese: return "专注力和反应挑战"
        case .japanese: return "集中力・反射チャレンジ"
        case .korean: return "집중력과 반응 도전"
        case .portuguese: return "Desafios de foco e reação"
        }
    }
    
    // MARK: - Games
    var blockPuzzle: String {
        switch currentLanguage {
        case .english: return "Block Puzzle"
        case .turkish: return "Blok Bulmaca"
        case .spanish: return "Puzzle de Bloques"
        case .german: return "Block-Puzzle"
        case .french: return "Puzzle de Blocs"
        case .arabic: return "لعبة الكتل"
        case .chinese: return "方块拼图"
        case .japanese: return "ブロックパズル"
        case .korean: return "블록 퍼즐"
        case .portuguese: return "Quebra-cabeça de Blocos"
        }
    }
    
    var reactionTap: String {
        switch currentLanguage {
        case .english: return "Reaction Tap"
        case .turkish: return "Tepki Testi"
        case .spanish: return "Test de Reacción"
        case .german: return "Reaktionstest"
        case .french: return "Test de Réaction"
        case .arabic: return "اختبار رد الفعل"
        case .chinese: return "反应测试"
        case .japanese: return "反応タップ"
        case .korean: return "반응 테스트"
        case .portuguese: return "Teste de Reação"
        }
    }
    
    var patternRecall: String {
        switch currentLanguage {
        case .english: return "Pattern Recall"
        case .turkish: return "Desen Hatırlama"
        case .spanish: return "Recordar Patrón"
        case .german: return "Muster merken"
        case .french: return "Mémoriser le Motif"
        case .arabic: return "تذكر النمط"
        case .chinese: return "图案记忆"
        case .japanese: return "パターン記憶"
        case .korean: return "패턴 기억"
        case .portuguese: return "Lembrar Padrão"
        }
    }
    
    var visualTracking: String {
        switch currentLanguage {
        case .english: return "Visual Tracking"
        case .turkish: return "Görsel İzleme"
        case .spanish: return "Seguimiento Visual"
        case .german: return "Visuelle Verfolgung"
        case .french: return "Suivi Visuel"
        case .arabic: return "التتبع البصري"
        case .chinese: return "视觉追踪"
        case .japanese: return "視覚追跡"
        case .korean: return "시각 추적"
        case .portuguese: return "Rastreamento Visual"
        }
    }
    
    // MARK: - Game UI
    var gameOver: String {
        switch currentLanguage {
        case .english: return "Game Over"
        case .turkish: return "Oyun Bitti"
        case .spanish: return "Fin del Juego"
        case .german: return "Spiel vorbei"
        case .french: return "Partie terminée"
        case .arabic: return "انتهت اللعبة"
        case .chinese: return "游戏结束"
        case .japanese: return "ゲームオーバー"
        case .korean: return "게임 오버"
        case .portuguese: return "Fim de Jogo"
        }
    }
    
    var score: String {
        switch currentLanguage {
        case .english: return "Score"
        case .turkish: return "Skor"
        case .spanish: return "Puntuación"
        case .german: return "Punktzahl"
        case .french: return "Score"
        case .arabic: return "النتيجة"
        case .chinese: return "得分"
        case .japanese: return "スコア"
        case .korean: return "점수"
        case .portuguese: return "Pontuação"
        }
    }
    
    var level: String {
        switch currentLanguage {
        case .english: return "Level"
        case .turkish: return "Seviye"
        case .spanish: return "Nivel"
        case .german: return "Level"
        case .french: return "Niveau"
        case .arabic: return "المستوى"
        case .chinese: return "等级"
        case .japanese: return "レベル"
        case .korean: return "레벨"
        case .portuguese: return "Nível"
        }
    }
    
    var lines: String {
        switch currentLanguage {
        case .english: return "Lines"
        case .turkish: return "Satır"
        case .spanish: return "Líneas"
        case .german: return "Linien"
        case .french: return "Lignes"
        case .arabic: return "الخطوط"
        case .chinese: return "行数"
        case .japanese: return "ライン"
        case .korean: return "라인"
        case .portuguese: return "Linhas"
        }
    }
    
    var watchAdToContinue: String {
        switch currentLanguage {
        case .english: return "Watch Ad to Continue"
        case .turkish: return "Devam İçin Reklam İzle"
        case .spanish: return "Ver Anuncio para Continuar"
        case .german: return "Werbung für Fortsetzung"
        case .french: return "Pub pour continuer"
        case .arabic: return "شاهد إعلان للمتابعة"
        case .chinese: return "观看广告继续"
        case .japanese: return "広告を見て続ける"
        case .korean: return "광고 보고 계속하기"
        case .portuguese: return "Ver Anúncio para Continuar"
        }
    }
    
    // MARK: - Stats
    var today: String {
        switch currentLanguage {
        case .english: return "Today"
        case .turkish: return "Bugün"
        case .spanish: return "Hoy"
        case .german: return "Heute"
        case .french: return "Aujourd'hui"
        case .arabic: return "اليوم"
        case .chinese: return "今天"
        case .japanese: return "今日"
        case .korean: return "오늘"
        case .portuguese: return "Hoje"
        }
    }
    
    var thisWeek: String {
        switch currentLanguage {
        case .english: return "This Week"
        case .turkish: return "Bu Hafta"
        case .spanish: return "Esta Semana"
        case .german: return "Diese Woche"
        case .french: return "Cette Semaine"
        case .arabic: return "هذا الأسبوع"
        case .chinese: return "本周"
        case .japanese: return "今週"
        case .korean: return "이번 주"
        case .portuguese: return "Esta Semana"
        }
    }
    
    var sessions: String {
        switch currentLanguage {
        case .english: return "sessions"
        case .turkish: return "oturum"
        case .spanish: return "sesiones"
        case .german: return "Sitzungen"
        case .french: return "sessions"
        case .arabic: return "جلسات"
        case .chinese: return "次"
        case .japanese: return "セッション"
        case .korean: return "세션"
        case .portuguese: return "sessões"
        }
    }
    
    var minutes: String {
        switch currentLanguage {
        case .english: return "minutes"
        case .turkish: return "dakika"
        case .spanish: return "minutos"
        case .german: return "Minuten"
        case .french: return "minutes"
        case .arabic: return "دقائق"
        case .chinese: return "分钟"
        case .japanese: return "分"
        case .korean: return "분"
        case .portuguese: return "minutos"
        }
    }
    
    var recentActivity: String {
        switch currentLanguage {
        case .english: return "Recent Activity"
        case .turkish: return "Son Aktiviteler"
        case .spanish: return "Actividad Reciente"
        case .german: return "Letzte Aktivität"
        case .french: return "Activité Récente"
        case .arabic: return "النشاط الأخير"
        case .chinese: return "最近活动"
        case .japanese: return "最近のアクティビティ"
        case .korean: return "최근 활동"
        case .portuguese: return "Atividade Recente"
        }
    }
    
    // MARK: - Features
    var achievements: String {
        switch currentLanguage {
        case .english: return "Achievements"
        case .turkish: return "Başarımlar"
        case .spanish: return "Logros"
        case .german: return "Erfolge"
        case .french: return "Réussites"
        case .arabic: return "الإنجازات"
        case .chinese: return "成就"
        case .japanese: return "実績"
        case .korean: return "업적"
        case .portuguese: return "Conquistas"
        }
    }
    
    // MARK: - Motivational Quotes
    var motivationalQuotes: [(String, String)] {
        switch currentLanguage {
        case .english:
            return [
                ("Focus on progress, not perfection.", "💪"),
                ("Small steps lead to big changes.", "🎯"),
                ("Your mind is your greatest asset.", "🧠"),
                ("Consistency beats intensity.", "🔥"),
                ("Calm mind, sharp focus.", "🌿"),
                ("Every session makes you stronger.", "⭐"),
                ("Breathe. Focus. Achieve.", "✨"),
                ("Train your brain daily.", "📈")
            ]
        case .turkish:
            return [
                ("Mükemmelliğe değil, ilerlemeye odaklan.", "💪"),
                ("Küçük adımlar büyük değişimlere yol açar.", "🎯"),
                ("Aklın en büyük varlığın.", "🧠"),
                ("Tutarlılık yoğunluğu yener.", "🔥"),
                ("Sakin zihin, keskin odak.", "🌿"),
                ("Her seans seni güçlendirir.", "⭐"),
                ("Nefes al. Odaklan. Başar.", "✨"),
                ("Beynini her gün eğit.", "📈")
            ]
        case .spanish:
            return [
                ("Enfócate en el progreso, no en la perfección.", "💪"),
                ("Pequeños pasos llevan a grandes cambios.", "🎯"),
                ("Tu mente es tu mayor activo.", "🧠"),
                ("La consistencia vence a la intensidad.", "🔥"),
                ("Mente tranquila, enfoque agudo.", "🌿"),
                ("Cada sesión te hace más fuerte.", "⭐"),
                ("Respira. Enfoca. Logra.", "✨"),
                ("Entrena tu cerebro diariamente.", "📈")
            ]
        case .german:
            return [
                ("Fokussiere auf Fortschritt, nicht Perfektion.", "💪"),
                ("Kleine Schritte führen zu großen Veränderungen.", "🎯"),
                ("Dein Geist ist dein größtes Gut.", "🧠"),
                ("Beständigkeit schlägt Intensität.", "🔥"),
                ("Ruhiger Geist, scharfer Fokus.", "🌿"),
                ("Jede Sitzung macht dich stärker.", "⭐"),
                ("Atme. Fokussiere. Erreiche.", "✨"),
                ("Trainiere dein Gehirn täglich.", "📈")
            ]
        case .french:
            return [
                ("Concentre-toi sur le progrès, pas la perfection.", "💪"),
                ("Les petits pas mènent aux grands changements.", "🎯"),
                ("Ton esprit est ton plus grand atout.", "🧠"),
                ("La régularité bat l'intensité.", "🔥"),
                ("Esprit calme, concentration aiguë.", "🌿"),
                ("Chaque session te rend plus fort.", "⭐"),
                ("Respire. Concentre. Réussis.", "✨"),
                ("Entraîne ton cerveau quotidiennement.", "📈")
            ]
        case .arabic:
            return [
                ("ركز على التقدم وليس الكمال.", "💪"),
                ("الخطوات الصغيرة تؤدي لتغييرات كبيرة.", "🎯"),
                ("عقلك هو أعظم أصولك.", "🧠"),
                ("الثبات يتغلب على الشدة.", "🔥"),
                ("عقل هادئ، تركيز حاد.", "🌿"),
                ("كل جلسة تجعلك أقوى.", "⭐"),
                ("تنفس. ركز. حقق.", "✨"),
                ("درب عقلك يومياً.", "📈")
            ]
        case .chinese:
            return [
                ("专注于进步，而非完美。", "💪"),
                ("小步前进，大有改变。", "🎯"),
                ("你的头脑是你最大的财富。", "🧠"),
                ("坚持胜过强度。", "🔥"),
                ("心静则专注。", "🌿"),
                ("每次训练都让你更强。", "⭐"),
                ("呼吸。专注。成就。", "✨"),
                ("每天训练你的大脑。", "📈")
            ]
        case .japanese:
            return [
                ("完璧ではなく、進歩に集中しよう。", "💪"),
                ("小さな一歩が大きな変化につながる。", "🎯"),
                ("あなたの心は最大の資産。", "🧠"),
                ("継続は力なり。", "🔥"),
                ("穏やかな心、鋭い集中。", "🌿"),
                ("セッションごとに強くなる。", "⭐"),
                ("呼吸。集中。達成。", "✨"),
                ("毎日脳をトレーニング。", "📈")
            ]
        case .korean:
            return [
                ("완벽이 아닌 진보에 집중하세요.", "💪"),
                ("작은 걸음이 큰 변화로 이어집니다.", "🎯"),
                ("당신의 마음은 가장 큰 자산입니다.", "🧠"),
                ("꾸준함이 강렬함을 이깁니다.", "🔥"),
                ("고요한 마음, 날카로운 집중.", "🌿"),
                ("세션마다 더 강해집니다.", "⭐"),
                ("숨쉬고. 집중하고. 성취하세요.", "✨"),
                ("매일 두뇌를 훈련하세요.", "📈")
            ]
        case .portuguese:
            return [
                ("Foque no progresso, não na perfeição.", "💪"),
                ("Pequenos passos levam a grandes mudanças.", "🎯"),
                ("Sua mente é seu maior ativo.", "🧠"),
                ("Consistência supera intensidade.", "🔥"),
                ("Mente calma, foco aguçado.", "🌿"),
                ("Cada sessão te deixa mais forte.", "⭐"),
                ("Respire. Foque. Conquiste.", "✨"),
                ("Treine seu cérebro diariamente.", "📈")
            ]
        }
    }
    
    var dailyChallenges: String {
        switch currentLanguage {
        case .english: return "Daily Challenges"
        case .turkish: return "Günlük Görevler"
        case .spanish: return "Desafíos Diarios"
        case .german: return "Tägliche Herausforderungen"
        case .french: return "Défis Quotidiens"
        case .arabic: return "التحديات اليومية"
        case .chinese: return "每日挑战"
        case .japanese: return "デイリーチャレンジ"
        case .korean: return "일일 도전"
        case .portuguese: return "Desafios Diários"
        }
    }
    
    var weeklyReport: String {
        switch currentLanguage {
        case .english: return "Weekly Report"
        case .turkish: return "Haftalık Rapor"
        case .spanish: return "Informe Semanal"
        case .german: return "Wochenbericht"
        case .french: return "Rapport Hebdomadaire"
        case .arabic: return "التقرير الأسبوعي"
        case .chinese: return "周报"
        case .japanese: return "週間レポート"
        case .korean: return "주간 보고서"
        case .portuguese: return "Relatório Semanal"
        }
    }
    
    var totalScore: String {
        switch currentLanguage {
        case .english: return "Total Score"
        case .turkish: return "Toplam Puan"
        case .spanish: return "Puntuación Total"
        case .german: return "Gesamtpunktzahl"
        case .french: return "Score Total"
        case .arabic: return "النتيجة الإجمالية"
        case .chinese: return "总分"
        case .japanese: return "合計スコア"
        case .korean: return "총 점수"
        case .portuguese: return "Pontuação Total"
        }
    }
    
    var favorite: String {
        switch currentLanguage {
        case .english: return "Favorite"
        case .turkish: return "Favori"
        case .spanish: return "Favorito"
        case .german: return "Favorit"
        case .french: return "Favori"
        case .arabic: return "المفضل"
        case .chinese: return "最爱"
        case .japanese: return "お気に入り"
        case .korean: return "즐겨찾기"
        case .portuguese: return "Favorito"
        }
    }
    
    var dailyActivity: String {
        switch currentLanguage {
        case .english: return "Daily Activity"
        case .turkish: return "Günlük Aktivite"
        case .spanish: return "Actividad Diaria"
        case .german: return "Tägliche Aktivität"
        case .french: return "Activité Quotidienne"
        case .arabic: return "النشاط اليومي"
        case .chinese: return "每日活动"
        case .japanese: return "毎日のアクティビティ"
        case .korean: return "일일 활동"
        case .portuguese: return "Atividade Diária"
        }
    }
    
    var insights: String {
        switch currentLanguage {
        case .english: return "Insights"
        case .turkish: return "İçgörüler"
        case .spanish: return "Perspectivas"
        case .german: return "Einblicke"
        case .french: return "Aperçus"
        case .arabic: return "رؤى"
        case .chinese: return "洞察"
        case .japanese: return "インサイト"
        case .korean: return "인사이트"
        case .portuguese: return "Insights"
        }
    }
    
    var vsLastWeek: String {
        switch currentLanguage {
        case .english: return "vs last week"
        case .turkish: return "geçen haftaya göre"
        case .spanish: return "vs semana pasada"
        case .german: return "vs letzte Woche"
        case .french: return "vs semaine dernière"
        case .arabic: return "مقارنة بالأسبوع الماضي"
        case .chinese: return "与上周相比"
        case .japanese: return "先週比"
        case .korean: return "지난주 대비"
        case .portuguese: return "vs semana passada"
        }
    }
    
    var clearingYourMind: String {
        switch currentLanguage {
        case .english: return "Clearing your mind..."
        case .turkish: return "Zihninizi temizliyorsunuz..."
        case .spanish: return "Despejando tu mente..."
        case .german: return "Gedanken werden gelöscht..."
        case .french: return "Libération de l'esprit..."
        case .arabic: return "تصفية ذهنك..."
        case .chinese: return "清空思绪中..."
        case .japanese: return "心をクリア中..."
        case .korean: return "마음을 정리하는 중..."
        case .portuguese: return "Limpando sua mente..."
        }
    }
    
    var pressBeginToStart: String {
        switch currentLanguage {
        case .english: return "Press Begin to start"
        case .turkish: return "Başlamak için Başla'ya basın"
        case .spanish: return "Presiona Comenzar"
        case .german: return "Drücke Start zum Beginnen"
        case .french: return "Appuie sur Commencer"
        case .arabic: return "اضغط ابدأ للبدء"
        case .chinese: return "按开始按钮"
        case .japanese: return "開始を押してください"
        case .korean: return "시작을 누르세요"
        case .portuguese: return "Pressione Começar"
        }
    }
    
    // MARK: - Weekly Report Insights
    var insightAmazing: String {
        switch currentLanguage {
        case .english: return "🔥 Amazing! You practiced every day this week!"
        case .turkish: return "🔥 Harika! Bu hafta her gün pratik yaptınız!"
        case .spanish: return "🔥 ¡Increíble! ¡Practicaste todos los días!"
        case .german: return "🔥 Toll! Du hast jeden Tag geübt!"
        case .french: return "🔥 Incroyable! Tu as pratiqué chaque jour!"
        case .arabic: return "🔥 رائع! تدربت كل يوم هذا الأسبوع!"
        case .chinese: return "🔥 太棒了！你这周每天都练习了！"
        case .japanese: return "🔥 すごい！毎日練習しました！"
        case .korean: return "🔥 대단해요! 이번 주 매일 연습했어요!"
        case .portuguese: return "🔥 Incrível! Você praticou todos os dias!"
        }
    }
    
    func insightGreatConsistency(_ sessions: Int) -> String {
        switch currentLanguage {
        case .english: return "👏 Great consistency with \(sessions) sessions!"
        case .turkish: return "👏 \(sessions) oturumla harika tutarlılık!"
        case .spanish: return "👏 ¡Gran consistencia con \(sessions) sesiones!"
        case .german: return "👏 Tolle Beständigkeit mit \(sessions) Sitzungen!"
        case .french: return "👏 Super régularité avec \(sessions) sessions!"
        case .arabic: return "👏 اتساق رائع مع \(sessions) جلسات!"
        case .chinese: return "👏 坚持不懈！完成了\(sessions)次训练！"
        case .japanese: return "👏 \(sessions)セッションで素晴らしい一貫性！"
        case .korean: return "👏 \(sessions)세션으로 훌륭한 꾸준함!"
        case .portuguese: return "👏 Ótima consistência com \(sessions) sessões!"
        }
    }
    
    var insightGoodStart: String {
        switch currentLanguage {
        case .english: return "💪 Good start! Aim for 5+ sessions next week."
        case .turkish: return "💪 İyi başlangıç! Gelecek hafta 5+ oturum hedefleyin."
        case .spanish: return "💪 ¡Buen comienzo! Apunta a 5+ sesiones."
        case .german: return "💪 Guter Start! Ziel: 5+ Sitzungen."
        case .french: return "💪 Bon début! Vise 5+ sessions."
        case .arabic: return "💪 بداية جيدة! استهدف 5+ جلسات."
        case .chinese: return "💪 好的开始！下周争取5+次。"
        case .japanese: return "💪 良いスタート！来週は5+を目指して。"
        case .korean: return "💪 좋은 시작! 다음 주 5+ 세션 목표!"
        case .portuguese: return "💪 Bom começo! Mire 5+ sessões."
        }
    }
    
    var insightPracticeMore: String {
        switch currentLanguage {
        case .english: return "🎯 Try to practice more regularly next week."
        case .turkish: return "🎯 Gelecek hafta daha düzenli pratik yapın."
        case .spanish: return "🎯 Intenta practicar más regularmente."
        case .german: return "🎯 Übe nächste Woche regelmäßiger."
        case .french: return "🎯 Essaie de pratiquer plus régulièrement."
        case .arabic: return "🎯 حاول التدرب بانتظام أكثر."
        case .chinese: return "🎯 下周尝试更规律地练习。"
        case .japanese: return "🎯 来週はもっと定期的に練習を。"
        case .korean: return "🎯 다음 주 더 규칙적으로 연습해보세요."
        case .portuguese: return "🎯 Tente praticar mais regularmente."
        }
    }
    
    func insightImprovement(_ percent: Int) -> String {
        switch currentLanguage {
        case .english: return "📈 Impressive \(percent)% improvement!"
        case .turkish: return "📈 Etkileyici %\(percent) ilerleme!"
        case .spanish: return "📈 ¡Impresionante mejora del \(percent)%!"
        case .german: return "📈 Beeindruckende \(percent)% Verbesserung!"
        case .french: return "📈 Impressionnante amélioration de \(percent)%!"
        case .arabic: return "📈 تحسن مذهل بنسبة \(percent)%!"
        case .chinese: return "📈 惊人的\(percent)%进步！"
        case .japanese: return "📈 素晴らしい\(percent)%の改善！"
        case .korean: return "📈 인상적인 \(percent)% 향상!"
        case .portuguese: return "📈 Impressionante melhoria de \(percent)%!"
        }
    }
    
    var insightImproving: String {
        switch currentLanguage {
        case .english: return "📊 You're improving! Keep it up!"
        case .turkish: return "📊 Gelişiyorsunuz! Devam edin!"
        case .spanish: return "📊 ¡Estás mejorando! ¡Sigue así!"
        case .german: return "📊 Du verbesserst dich! Weiter so!"
        case .french: return "📊 Tu progresses! Continue!"
        case .arabic: return "📊 أنت تتحسن! استمر!"
        case .chinese: return "📊 你在进步！继续加油！"
        case .japanese: return "📊 上達中！この調子！"
        case .korean: return "📊 발전하고 있어요! 계속하세요!"
        case .portuguese: return "📊 Você está melhorando! Continue!"
        }
    }
    
    func insightFavorite(_ activity: String) -> String {
        switch currentLanguage {
        case .english: return "❤️ Your favorite: \(activity)"
        case .turkish: return "❤️ Favoriniz: \(activity)"
        case .spanish: return "❤️ Tu favorito: \(activity)"
        case .german: return "❤️ Dein Favorit: \(activity)"
        case .french: return "❤️ Ton favori: \(activity)"
        case .arabic: return "❤️ المفضل لديك: \(activity)"
        case .chinese: return "❤️ 你的最爱：\(activity)"
        case .japanese: return "❤️ お気に入り：\(activity)"
        case .korean: return "❤️ 당신의 즐겨찾기: \(activity)"
        case .portuguese: return "❤️ Seu favorito: \(activity)"
        }
    }
    
    // MARK: - Breathing Phases
    var breatheIn: String {
        switch currentLanguage {
        case .english: return "Breathe in"
        case .turkish: return "Nefes al"
        case .spanish: return "Inhala"
        case .german: return "Einatmen"
        case .french: return "Inspirez"
        case .arabic: return "تنفس للداخل"
        case .chinese: return "吸气"
        case .japanese: return "息を吸う"
        case .korean: return "숨을 들이쉬세요"
        case .portuguese: return "Inspire"
        }
    }
    
    var breatheOut: String {
        switch currentLanguage {
        case .english: return "Breathe out"
        case .turkish: return "Nefes ver"
        case .spanish: return "Exhala"
        case .german: return "Ausatmen"
        case .french: return "Expirez"
        case .arabic: return "تنفس للخارج"
        case .chinese: return "呼气"
        case .japanese: return "息を吐く"
        case .korean: return "숨을 내쉬세요"
        case .portuguese: return "Expire"
        }
    }
    
    var hold: String {
        switch currentLanguage {
        case .english: return "Hold"
        case .turkish: return "Tut"
        case .spanish: return "Mantén"
        case .german: return "Halten"
        case .french: return "Retenez"
        case .arabic: return "احتفظ"
        case .chinese: return "屏住"
        case .japanese: return "止める"
        case .korean: return "멈추세요"
        case .portuguese: return "Segure"
        }
    }
    
    var ready: String {
        switch currentLanguage {
        case .english: return "Ready"
        case .turkish: return "Hazır"
        case .spanish: return "Listo"
        case .german: return "Bereit"
        case .french: return "Prêt"
        case .arabic: return "جاهز"
        case .chinese: return "准备"
        case .japanese: return "準備完了"
        case .korean: return "준비"
        case .portuguese: return "Pronto"
        }
    }
    
    // MARK: - Daily Challenge Titles
    var dailyFocus: String {
        switch currentLanguage {
        case .english: return "Daily Focus"
        case .turkish: return "Günlük Odak"
        case .spanish: return "Enfoque Diario"
        case .german: return "Tagesfokus"
        case .french: return "Focus Quotidien"
        case .arabic: return "التركيز اليومي"
        case .chinese: return "每日专注"
        case .japanese: return "デイリーフォーカス"
        case .korean: return "일일 집중"
        case .portuguese: return "Foco Diário"
        }
    }
    
    var pointHunter: String {
        switch currentLanguage {
        case .english: return "Point Hunter"
        case .turkish: return "Puan Avcısı"
        case .spanish: return "Cazador de Puntos"
        case .german: return "Punktejäger"
        case .french: return "Chasseur de Points"
        case .arabic: return "صياد النقاط"
        case .chinese: return "积分猎人"
        case .japanese: return "ポイントハンター"
        case .korean: return "포인트 헌터"
        case .portuguese: return "Caçador de Pontos"
        }
    }
    
    var timeInvestor: String {
        switch currentLanguage {
        case .english: return "Time Investor"
        case .turkish: return "Zaman Yatırımcısı"
        case .spanish: return "Inversor de Tiempo"
        case .german: return "Zeit-Investor"
        case .french: return "Investisseur de Temps"
        case .arabic: return "مستثمر الوقت"
        case .chinese: return "时间投资者"
        case .japanese: return "タイムインベスター"
        case .korean: return "시간 투자자"
        case .portuguese: return "Investidor de Tempo"
        }
    }
    
    var completeSessions: String {
        switch currentLanguage {
        case .english: return "Complete 3 sessions today"
        case .turkish: return "Bugün 3 oturum tamamla"
        case .spanish: return "Completa 3 sesiones hoy"
        case .german: return "Schließe heute 3 Sitzungen ab"
        case .french: return "Terminez 3 sessions aujourd'hui"
        case .arabic: return "أكمل 3 جلسات اليوم"
        case .chinese: return "今天完成3次训练"
        case .japanese: return "今日3セッションを完了"
        case .korean: return "오늘 3개 세션 완료"
        case .portuguese: return "Complete 3 sessões hoje"
        }
    }
    
    var scorePointsTotal: String {
        switch currentLanguage {
        case .english: return "Score 500 points total"
        case .turkish: return "Toplam 500 puan topla"
        case .spanish: return "Consigue 500 puntos en total"
        case .german: return "Erreiche 500 Punkte insgesamt"
        case .french: return "Marquez 500 points au total"
        case .arabic: return "سجل 500 نقطة إجمالاً"
        case .chinese: return "总共获得500分"
        case .japanese: return "合計500ポイント獲得"
        case .korean: return "총 500점 달성"
        case .portuguese: return "Marque 500 pontos no total"
        }
    }
    
    var playForMinutes: String {
        switch currentLanguage {
        case .english: return "Play for 10 minutes"
        case .turkish: return "10 dakika oyna"
        case .spanish: return "Juega durante 10 minutos"
        case .german: return "Spiele 10 Minuten"
        case .french: return "Jouez pendant 10 minutes"
        case .arabic: return "العب لمدة 10 دقائق"
        case .chinese: return "玩10分钟"
        case .japanese: return "10分プレイ"
        case .korean: return "10분 플레이"
        case .portuguese: return "Jogue por 10 minutos"
        }
    }
    
    // MARK: - Score Boost
    var scoreBoost: String {
        switch currentLanguage {
        case .english: return "2x Score Boost"
        case .turkish: return "2x Skor Artışı"
        case .spanish: return "Bonificación 2x"
        case .german: return "2x Punktebonus"
        case .french: return "Bonus 2x"
        case .arabic: return "مضاعفة النتيجة"
        case .chinese: return "双倍积分"
        case .japanese: return "2倍スコア"
        case .korean: return "2배 점수 부스트"
        case .portuguese: return "Bônus 2x"
        }
    }
    
    var watchAdForBoost: String {
        switch currentLanguage {
        case .english: return "Watch ad for 5 min boost"
        case .turkish: return "5 dk güçlendirme için reklam izle"
        case .spanish: return "Ver anuncio para 5 min de bonificación"
        case .german: return "Werbung für 5 Min Boost ansehen"
        case .french: return "Regardez une pub pour 5 min de bonus"
        case .arabic: return "شاهد إعلان للحصول على تعزيز 5 دقائق"
        case .chinese: return "观看广告获得5分钟加成"
        case .japanese: return "広告を見て5分ブースト"
        case .korean: return "광고 시청으로 5분 부스트"
        case .portuguese: return "Assista anúncio para 5 min de bônus"
        }
    }
    
    var boostActive: String {
        switch currentLanguage {
        case .english: return "2x BOOST ACTIVE!"
        case .turkish: return "2x HIZLANDIRMA AKTİF!"
        case .spanish: return "¡BONIFICACIÓN 2x ACTIVA!"
        case .german: return "2x BOOST AKTIV!"
        case .french: return "BONUS 2x ACTIF!"
        case .arabic: return "التعزيز المزدوج نشط!"
        case .chinese: return "双倍加成生效中！"
        case .japanese: return "2倍ブースト発動中！"
        case .korean: return "2배 부스트 활성화!"
        case .portuguese: return "BÔNUS 2x ATIVO!"
        }
    }
    
    var remaining: String {
        switch currentLanguage {
        case .english: return "remaining"
        case .turkish: return "kalan"
        case .spanish: return "restante"
        case .german: return "verbleibend"
        case .french: return "restant"
        case .arabic: return "متبقي"
        case .chinese: return "剩余"
        case .japanese: return "残り"
        case .korean: return "남음"
        case .portuguese: return "restante"
        }
    }
    
    // MARK: - Achievements
    var unlocked: String {
        switch currentLanguage {
        case .english: return "unlocked"
        case .turkish: return "açıldı"
        case .spanish: return "desbloqueado"
        case .german: return "freigeschaltet"
        case .french: return "débloqué"
        case .arabic: return "مفتوح"
        case .chinese: return "已解锁"
        case .japanese: return "達成"
        case .korean: return "달성"
        case .portuguese: return "desbloqueado"
        }
    }
    
    var points: String {
        switch currentLanguage {
        case .english: return "pts"
        case .turkish: return "puan"
        case .spanish: return "pts"
        case .german: return "Pkt"
        case .french: return "pts"
        case .arabic: return "نقطة"
        case .chinese: return "分"
        case .japanese: return "pt"
        case .korean: return "점"
        case .portuguese: return "pts"
        }
    }
    
    var themes: String {
        switch currentLanguage {
        case .english: return "Themes"
        case .turkish: return "Temalar"
        case .spanish: return "Temas"
        case .german: return "Themen"
        case .french: return "Thèmes"
        case .arabic: return "السمات"
        case .chinese: return "主题"
        case .japanese: return "テーマ"
        case .korean: return "테마"
        case .portuguese: return "Temas"
        }
    }
    
    var appearance: String {
        switch currentLanguage {
        case .english: return "Appearance"
        case .turkish: return "Görünüm"
        case .spanish: return "Apariencia"
        case .german: return "Erscheinung"
        case .french: return "Apparence"
        case .arabic: return "المظهر"
        case .chinese: return "外观"
        case .japanese: return "外観"
        case .korean: return "모양"
        case .portuguese: return "Aparência"
        }
    }
    
    var preferences: String {
        switch currentLanguage {
        case .english: return "Preferences"
        case .turkish: return "Tercihler"
        case .spanish: return "Preferencias"
        case .german: return "Einstellungen"
        case .french: return "Préférences"
        case .arabic: return "التفضيلات"
        case .chinese: return "偏好设置"
        case .japanese: return "設定"
        case .korean: return "환경설정"
        case .portuguese: return "Preferências"
        }
    }
    
    var hapticFeedback: String {
        switch currentLanguage {
        case .english: return "Haptic Feedback"
        case .turkish: return "Dokunsal Geri Bildirim"
        case .spanish: return "Retroalimentación Háptica"
        case .german: return "Haptisches Feedback"
        case .french: return "Retour Haptique"
        case .arabic: return "ردود الفعل اللمسية"
        case .chinese: return "触觉反馈"
        case .japanese: return "触覚フィードバック"
        case .korean: return "햅틱 피드백"
        case .portuguese: return "Feedback Tátil"
        }
    }
    
    var soundEffects: String {
        switch currentLanguage {
        case .english: return "Sound Effects"
        case .turkish: return "Ses Efektleri"
        case .spanish: return "Efectos de Sonido"
        case .german: return "Soundeffekte"
        case .french: return "Effets Sonores"
        case .arabic: return "المؤثرات الصوتية"
        case .chinese: return "音效"
        case .japanese: return "効果音"
        case .korean: return "음향 효과"
        case .portuguese: return "Efeitos Sonoros"
        }
    }
    
    var data: String {
        switch currentLanguage {
        case .english: return "Data"
        case .turkish: return "Veri"
        case .spanish: return "Datos"
        case .german: return "Daten"
        case .french: return "Données"
        case .arabic: return "البيانات"
        case .chinese: return "数据"
        case .japanese: return "データ"
        case .korean: return "데이터"
        case .portuguese: return "Dados"
        }
    }
    
    var clearSessionHistory: String {
        switch currentLanguage {
        case .english: return "Clear Session History"
        case .turkish: return "Oturum Geçmişini Temizle"
        case .spanish: return "Borrar Historial"
        case .german: return "Verlauf löschen"
        case .french: return "Effacer l'historique"
        case .arabic: return "مسح السجل"
        case .chinese: return "清除历史记录"
        case .japanese: return "履歴をクリア"
        case .korean: return "세션 기록 지우기"
        case .portuguese: return "Limpar Histórico"
        }
    }
    
    var about: String {
        switch currentLanguage {
        case .english: return "About"
        case .turkish: return "Hakkında"
        case .spanish: return "Acerca de"
        case .german: return "Über"
        case .french: return "À propos"
        case .arabic: return "حول"
        case .chinese: return "关于"
        case .japanese: return "アプリについて"
        case .korean: return "정보"
        case .portuguese: return "Sobre"
        }
    }
    
    var version: String {
        switch currentLanguage {
        case .english: return "Version"
        case .turkish: return "Sürüm"
        case .spanish: return "Versión"
        case .german: return "Version"
        case .french: return "Version"
        case .arabic: return "الإصدار"
        case .chinese: return "版本"
        case .japanese: return "バージョン"
        case .korean: return "버전"
        case .portuguese: return "Versão"
        }
    }
    
    var privacyPolicy: String {
        switch currentLanguage {
        case .english: return "Privacy Policy"
        case .turkish: return "Gizlilik Politikası"
        case .spanish: return "Política de Privacidad"
        case .german: return "Datenschutz"
        case .french: return "Confidentialité"
        case .arabic: return "سياسة الخصوصية"
        case .chinese: return "隐私政策"
        case .japanese: return "プライバシーポリシー"
        case .korean: return "개인정보 처리방침"
        case .portuguese: return "Política de Privacidade"
        }
    }
    
    var termsOfService: String {
        switch currentLanguage {
        case .english: return "Terms of Service"
        case .turkish: return "Hizmet Şartları"
        case .spanish: return "Términos de Servicio"
        case .german: return "Nutzungsbedingungen"
        case .french: return "Conditions d'utilisation"
        case .arabic: return "شروط الخدمة"
        case .chinese: return "服务条款"
        case .japanese: return "利用規約"
        case .korean: return "서비스 약관"
        case .portuguese: return "Termos de Serviço"
        }
    }
    
    var legal: String {
        switch currentLanguage {
        case .english: return "Legal"
        case .turkish: return "Yasal"
        case .spanish: return "Legal"
        case .german: return "Rechtliches"
        case .french: return "Mentions légales"
        case .arabic: return "قانوني"
        case .chinese: return "法律信息"
        case .japanese: return "法的情報"
        case .korean: return "법적 고지"
        case .portuguese: return "Legal"
        }
    }
    
    var legalDisclaimer: String {
        switch currentLanguage {
        case .english: return "This app is not a medical device and does not provide medical advice. It is designed for general cognitive wellbeing and entertainment purposes only."
        case .turkish: return "Bu uygulama tıbbi bir cihaz değildir ve tıbbi tavsiye vermez. Yalnızca genel bilişsel sağlık ve eğlence amaçlıdır."
        case .spanish: return "Esta aplicación no es un dispositivo médico y no proporciona asesoramiento médico. Está diseñada únicamente para el bienestar cognitivo general y entretenimiento."
        case .german: return "Diese App ist kein medizinisches Gerät und gibt keine medizinischen Ratschläge. Sie dient nur der allgemeinen kognitiven Gesundheit und Unterhaltung."
        case .french: return "Cette application n'est pas un dispositif médical et ne fournit pas de conseils médicaux. Elle est conçue uniquement pour le bien-être cognitif général et le divertissement."
        case .arabic: return "هذا التطبيق ليس جهازًا طبيًا ولا يقدم نصائح طبية. تم تصميمه فقط للرفاهية المعرفية العامة والترفيه."
        case .chinese: return "此应用程序不是医疗设备，不提供医疗建议。它仅用于一般认知健康和娱乐目的。"
        case .japanese: return "このアプリは医療機器ではなく、医学的アドバイスを提供するものではありません。一般的な認知的健康と娯楽のみを目的としています。"
        case .korean: return "이 앱은 의료 기기가 아니며 의학적 조언을 제공하지 않습니다. 일반적인 인지 건강과 오락 목적으로만 설계되었습니다."
        case .portuguese: return "Este aplicativo não é um dispositivo médico e não fornece aconselhamento médico. É projetado apenas para bem-estar cognitivo geral e entretenimento."
        }
    }
    
    // MARK: - UI Actions
    var continueButton: String {
        switch currentLanguage {
        case .english: return "Continue"
        case .turkish: return "Devam"
        case .spanish: return "Continuar"
        case .german: return "Weiter"
        case .french: return "Continuer"
        case .arabic: return "متابعة"
        case .chinese: return "继续"
        case .japanese: return "続ける"
        case .korean: return "계속"
        case .portuguese: return "Continuar"
        }
    }
    
    var begin: String {
        switch currentLanguage {
        case .english: return "Begin"
        case .turkish: return "Başla"
        case .spanish: return "Comenzar"
        case .german: return "Beginnen"
        case .french: return "Commencer"
        case .arabic: return "ابدأ"
        case .chinese: return "开始"
        case .japanese: return "始める"
        case .korean: return "시작"
        case .portuguese: return "Iniciar"
        }
    }
    
    var pause: String {
        switch currentLanguage {
        case .english: return "Pause"
        case .turkish: return "Duraklat"
        case .spanish: return "Pausar"
        case .german: return "Pause"
        case .french: return "Pause"
        case .arabic: return "إيقاف مؤقت"
        case .chinese: return "暂停"
        case .japanese: return "一時停止"
        case .korean: return "일시정지"
        case .portuguese: return "Pausar"
        }
    }
    
    var yes: String {
        switch currentLanguage {
        case .english: return "YES"
        case .turkish: return "EVET"
        case .spanish: return "SÍ"
        case .german: return "JA"
        case .french: return "OUI"
        case .arabic: return "نعم"
        case .chinese: return "是"
        case .japanese: return "はい"
        case .korean: return "예"
        case .portuguese: return "SIM"
        }
    }
    
    var no: String {
        switch currentLanguage {
        case .english: return "NO"
        case .turkish: return "HAYIR"
        case .spanish: return "NO"
        case .german: return "NEIN"
        case .french: return "NON"
        case .arabic: return "لا"
        case .chinese: return "否"
        case .japanese: return "いいえ"
        case .korean: return "아니오"
        case .portuguese: return "NÃO"
        }
    }
    
    // MARK: - More Games
    var colorMatch: String {
        switch currentLanguage {
        case .english: return "Color Match"
        case .turkish: return "Renk Eşleştirme"
        case .spanish: return "Combinar Colores"
        case .german: return "Farb-Zuordnung"
        case .french: return "Correspondance Couleurs"
        case .arabic: return "مطابقة الألوان"
        case .chinese: return "颜色匹配"
        case .japanese: return "カラーマッチ"
        case .korean: return "색상 매칭"
        case .portuguese: return "Combinar Cores"
        }
    }
    
    var mathSprint: String {
        switch currentLanguage {
        case .english: return "Math Sprint"
        case .turkish: return "Matematik Yarışı"
        case .spanish: return "Sprint Matemático"
        case .german: return "Mathe-Sprint"
        case .french: return "Sprint Mathématique"
        case .arabic: return "سباق الرياضيات"
        case .chinese: return "数学冲刺"
        case .japanese: return "算数スプリント"
        case .korean: return "수학 스프린트"
        case .portuguese: return "Sprint Matemático"
        }
    }
    
    var wordFocus: String {
        switch currentLanguage {
        case .english: return "Word Focus"
        case .turkish: return "Kelime Odağı"
        case .spanish: return "Enfoque de Palabras"
        case .german: return "Wort-Fokus"
        case .french: return "Focus Mots"
        case .arabic: return "تركيز الكلمات"
        case .chinese: return "单词聚焦"
        case .japanese: return "ワードフォーカス"
        case .korean: return "단어 집중"
        case .portuguese: return "Foco em Palavras"
        }
    }
    
    // MARK: - Calm Exercises
    var visualBreathing: String {
        switch currentLanguage {
        case .english: return "Visual Breathing"
        case .turkish: return "Görsel Nefes"
        case .spanish: return "Respiración Visual"
        case .german: return "Visuelle Atmung"
        case .french: return "Respiration Visuelle"
        case .arabic: return "التنفس البصري"
        case .chinese: return "视觉呼吸"
        case .japanese: return "ビジュアル呼吸"
        case .korean: return "시각적 호흡"
        case .portuguese: return "Respiração Visual"
        }
    }
    
    var focusNarrowing: String {
        switch currentLanguage {
        case .english: return "Focus Narrowing"
        case .turkish: return "Odak Daraltma"
        case .spanish: return "Enfoque Concentrado"
        case .german: return "Fokus-Verengung"
        case .french: return "Concentration Focalisée"
        case .arabic: return "تضييق التركيز"
        case .chinese: return "聚焦收窄"
        case .japanese: return "フォーカス集中"
        case .korean: return "집중력 좁히기"
        case .portuguese: return "Foco Concentrado"
        }
    }
    
    var attentionCooldown: String {
        switch currentLanguage {
        case .english: return "Attention Cooldown"
        case .turkish: return "Dikkat Gevşetme"
        case .spanish: return "Enfriamiento de Atención"
        case .german: return "Aufmerksamkeits-Cooldown"
        case .french: return "Refroidissement Attention"
        case .arabic: return "تهدئة الانتباه"
        case .chinese: return "注意力冷却"
        case .japanese: return "注意力クールダウン"
        case .korean: return "주의력 쿨다운"
        case .portuguese: return "Esfriamento de Atenção"
        }
    }
    
    var cognitiveReset: String {
        switch currentLanguage {
        case .english: return "Cognitive Reset"
        case .turkish: return "Bilişsel Sıfırlama"
        case .spanish: return "Reinicio Cognitivo"
        case .german: return "Kognitiver Reset"
        case .french: return "Réinitialisation Cognitive"
        case .arabic: return "إعادة التعيين الإدراكي"
        case .chinese: return "认知重置"
        case .japanese: return "認知リセット"
        case .korean: return "인지 리셋"
        case .portuguese: return "Reset Cognitivo"
        }
    }
    
    var shortMentalReset: String {
        switch currentLanguage {
        case .english: return "Short mental reset exercises"
        case .turkish: return "Kısa zihinsel sıfırlama egzersizleri"
        case .spanish: return "Ejercicios cortos de reinicio mental"
        case .german: return "Kurze mentale Reset-Übungen"
        case .french: return "Exercices de réinitialisation mentale"
        case .arabic: return "تمارين إعادة التعيين الذهني"
        case .chinese: return "短时心理重置练习"
        case .japanese: return "短時間メンタルリセット"
        case .korean: return "짧은 정신 리셋 운동"
        case .portuguese: return "Exercícios de reset mental"
        }
    }
    
    // MARK: - Exercise Descriptions
    var breathingDesc: String {
        switch currentLanguage {
        case .english: return "Follow the visual guide to regulate your breathing pattern."
        case .turkish: return "Nefes düzenini ayarlamak için görsel rehberi takip et."
        case .spanish: return "Sigue la guía visual para regular tu patrón de respiración."
        case .german: return "Folge der visuellen Anleitung zur Atemregulierung."
        case .french: return "Suis le guide visuel pour réguler ta respiration."
        case .arabic: return "اتبع الدليل البصري لتنظيم نمط تنفسك."
        case .chinese: return "跟随视觉引导调节呼吸节奏。"
        case .japanese: return "ビジュアルガイドに従って呼吸を調整。"
        case .korean: return "시각적 가이드를 따라 호흡 패턴을 조절하세요."
        case .portuguese: return "Siga o guia visual para regular seu padrão de respiração."
        }
    }
    
    var focusNarrowingDesc: String {
        switch currentLanguage {
        case .english: return "Track the moving object to sharpen your attention."
        case .turkish: return "Dikkatini keskinleştirmek için hareketli nesneyi takip et."
        case .spanish: return "Sigue el objeto en movimiento para agudizar tu atención."
        case .german: return "Verfolge das bewegliche Objekt um deine Aufmerksamkeit zu schärfen."
        case .french: return "Suis l'objet en mouvement pour aiguiser ton attention."
        case .arabic: return "تتبع الجسم المتحرك لتشحذ انتباهك."
        case .chinese: return "跟踪移动物体来锐化你的注意力。"
        case .japanese: return "動くオブジェクトを追跡して注意力を研ぎ澄まそう。"
        case .korean: return "움직이는 물체를 추적하여 집중력을 날카롭게 하세요."
        case .portuguese: return "Rastreie o objeto em movimento para aguçar sua atenção."
        }
    }
    
    var attentionCooldownDesc: String {
        switch currentLanguage {
        case .english: return "Slow reaction tasks to reduce mental overload."
        case .turkish: return "Zihinsel aşırı yükü azaltmak için yavaş tepki görevleri."
        case .spanish: return "Tareas de reacción lenta para reducir la sobrecarga mental."
        case .german: return "Langsame Reaktionsaufgaben zur Reduzierung mentaler Überlastung."
        case .french: return "Tâches de réaction lente pour réduire la surcharge mentale."
        case .arabic: return "مهام رد الفعل البطيء لتقليل الحمل الذهني."
        case .chinese: return "慢速反应任务以减轻心理负担。"
        case .japanese: return "ゆっくり反応タスクで精神的負荷を軽減。"
        case .korean: return "정신적 과부하를 줄이기 위한 느린 반응 작업."
        case .portuguese: return "Tarefas de reação lenta para reduzir sobrecarga mental."
        }
    }
    
    var cognitiveResetDesc: String {
        switch currentLanguage {
        case .english: return "Timed pause to clear working memory."
        case .turkish: return "Çalışma belleğini temizlemek için zamanlı mola."
        case .spanish: return "Pausa cronometrada para limpiar la memoria de trabajo."
        case .german: return "Zeitgesteuerte Pause zum Leeren des Arbeitsgedächtnisses."
        case .french: return "Pause minutée pour vider la mémoire de travail."
        case .arabic: return "توقف مؤقت لتفريغ الذاكرة العاملة."
        case .chinese: return "定时暂停以清空工作记忆。"
        case .japanese: return "ワーキングメモリをクリアするタイム休憩。"
        case .korean: return "작업 기억을 정리하기 위한 타이머 휴식."
        case .portuguese: return "Pausa cronometrada para limpar a memória de trabalho."
        }
    }
    
    // MARK: - Game Descriptions
    var reactionTapDesc: String {
        switch currentLanguage {
        case .english: return "Test your reflexes with precision taps"
        case .turkish: return "Hassas dokunuşlarla reflekslerini test et"
        case .spanish: return "Prueba tus refiejos con toques precisos"
        case .german: return "Teste deine Reflexe mit präzisen Tipps"
        case .french: return "Teste tes réflexes avec des taps précis"
        case .arabic: return "اختبر ردود فعلك بالنقرات الدقيقة"
        case .chinese: return "用精准点击测试你的反应能力"
        case .japanese: return "正確なタップで反射神経をテスト"
        case .korean: return "정밀한 탭으로 반사 신경을 테스트하세요"
        case .portuguese: return "Teste seus reflexos com toques precisos"
        }
    }
    
    var patternRecallDesc: String {
        switch currentLanguage {
        case .english: return "Remember and reproduce sequences"
        case .turkish: return "Dizileri hatırla ve tekrarla"
        case .spanish: return "Recuerda y reproduce secuencias"
        case .german: return "Merke und reproduziere Sequenzen"
        case .french: return "Mémorise et reproduis les séquences"
        case .arabic: return "تذكر وأعد إنتاج التسلسلات"
        case .chinese: return "记住并重现序列"
        case .japanese: return "シーケンスを覚えて再現"
        case .korean: return "시퀀스를 기억하고 재현하세요"
        case .portuguese: return "Lembre e reproduza sequências"
        }
    }
    
    var visualTrackingDesc: String {
        switch currentLanguage {
        case .english: return "Track multiple objects at once"
        case .turkish: return "Aynı anda birden fazla nesneyi takip et"
        case .spanish: return "Rastrea múltiples objetos a la vez"
        case .german: return "Verfolge mehrere Objekte gleichzeitig"
        case .french: return "Suis plusieurs objets à la fois"
        case .arabic: return "تتبع عدة أجسام في وقت واحد"
        case .chinese: return "同时追踪多个物体"
        case .japanese: return "複数のオブジェクトを同時に追跡"
        case .korean: return "한 번에 여러 물체를 추적하세요"
        case .portuguese: return "Rastreie múltiplos objetos de uma vez"
        }
    }
    
    var blockPuzzleDesc: String {
        switch currentLanguage {
        case .english: return "Arrange falling blocks to clear lines"
        case .turkish: return "Satırları temizlemek için düşen blokları düzenle"
        case .spanish: return "Organiza bloques que caen para limpiar líneas"
        case .german: return "Ordne fallende Blöcke um Linien zu räumen"
        case .french: return "Arrange les blocs qui tombent pour effacer des lignes"
        case .arabic: return "رتب الكتل المتساقطة لمسح الخطوط"
        case .chinese: return "排列下落方块以消除行"
        case .japanese: return "落下ブロックを並べてラインを消す"
        case .korean: return "떨어지는 블록을 배열하여 라인을 지우세요"
        case .portuguese: return "Organize blocos caindo para limpar linhas"
        }
    }
    
    var colorMatchDesc: String {
        switch currentLanguage {
        case .english: return "Match colors with word meanings (Stroop)"
        case .turkish: return "Renkleri kelime anlamlarıyla eşleştir (Stroop)"
        case .spanish: return "Empareja colores con significados de palabras"
        case .german: return "Ordne Farben Wortbedeutungen zu (Stroop)"
        case .french: return "Associe les couleurs aux sens des mots"
        case .arabic: return "طابق الألوان مع معاني الكلمات"
        case .chinese: return "将颜色与词义匹配（斯特鲁普）"
        case .japanese: return "色と単語の意味をマッチング"
        case .korean: return "색상과 단어 의미를 매칭 (스트룹)"
        case .portuguese: return "Combine cores com significados de palavras"
        }
    }
    
    var mathSprintDesc: String {
        switch currentLanguage {
        case .english: return "Solve math problems quickly"
        case .turkish: return "Matematik problemlerini hızlıca çöz"
        case .spanish: return "Resuelve problemas matemáticos rápidamente"
        case .german: return "Löse Matheaufgaben schnell"
        case .french: return "Résous des problèmes de maths rapidement"
        case .arabic: return "حل مسائل الرياضيات بسرعة"
        case .chinese: return "快速解决数学问题"
        case .japanese: return "数学問題を素早く解く"
        case .korean: return "수학 문제를 빠르게 풀어요"
        case .portuguese: return "Resolva problemas matemáticos rapidamente"
        }
    }
    
    var wordFocusDesc: String {
        switch currentLanguage {
        case .english: return "Count word appearances in a grid"
        case .turkish: return "Izgarada kelime görünümlerini say"
        case .spanish: return "Cuenta apariciones de palabras en una cuadrícula"
        case .german: return "Zähle Worterscheinungen im Raster"
        case .french: return "Compte les apparitions de mots dans une grille"
        case .arabic: return "عد ظهور الكلمات في الشبكة"
        case .chinese: return "计算网格中单词出现的次数"
        case .japanese: return "グリッド内の単語出現回数を数える"
        case .korean: return "그리드에서 단어 출현 횟수 세기"
        case .portuguese: return "Conte aparições de palavras em uma grade"
        }
    }
    
    // MARK: - Game UI Strings
    var finalScore: String {
        switch currentLanguage {
        case .english: return "Final Score"
        case .turkish: return "Son Skor"
        case .spanish: return "Puntuación Final"
        case .german: return "Endstand"
        case .french: return "Score Final"
        case .arabic: return "النتيجة النهائية"
        case .chinese: return "最终得分"
        case .japanese: return "最終スコア"
        case .korean: return "최종 점수"
        case .portuguese: return "Pontuação Final"
        }
    }
    
    var bestLevel: String {
        switch currentLanguage {
        case .english: return "Best Level"
        case .turkish: return "En İyi Seviye"
        case .spanish: return "Mejor Nivel"
        case .german: return "Bestes Level"
        case .french: return "Meilleur Niveau"
        case .arabic: return "أفضل مستوى"
        case .chinese: return "最佳等级"
        case .japanese: return "ベストレベル"
        case .korean: return "최고 레벨"
        case .portuguese: return "Melhor Nível"
        }
    }
    
    var averageReaction: String {
        switch currentLanguage {
        case .english: return "Average Reaction"
        case .turkish: return "Ortalama Tepki"
        case .spanish: return "Reacción Promedio"
        case .german: return "Durchschnittliche Reaktion"
        case .french: return "Réaction Moyenne"
        case .arabic: return "متوسط رد الفعل"
        case .chinese: return "平均反应"
        case .japanese: return "平均反応時間"
        case .korean: return "평균 반응"
        case .portuguese: return "Reação Média"
        }
    }
    
    var roundText: String {
        switch currentLanguage {
        case .english: return "Round"
        case .turkish: return "Tur"
        case .spanish: return "Ronda"
        case .german: return "Runde"
        case .french: return "Tour"
        case .arabic: return "جولة"
        case .chinese: return "回合"
        case .japanese: return "ラウンド"
        case .korean: return "라운드"
        case .portuguese: return "Rodada"
        }
    }
    
    var yourTurn: String {
        switch currentLanguage {
        case .english: return "Your turn"
        case .turkish: return "Senin sıran"
        case .spanish: return "Tu turno"
        case .german: return "Du bist dran"
        case .french: return "Ton tour"
        case .arabic: return "دورك"
        case .chinese: return "轮到你了"
        case .japanese: return "あなたの番"
        case .korean: return "당신 차례"
        case .portuguese: return "Sua vez"
        }
    }
    
    var watchPhase: String {
        switch currentLanguage {
        case .english: return "Watch..."
        case .turkish: return "İzle..."
        case .spanish: return "Mira..."
        case .german: return "Schau..."
        case .french: return "Regarde..."
        case .arabic: return "شاهد..."
        case .chinese: return "观看..."
        case .japanese: return "見て..."
        case .korean: return "봐..."
        case .portuguese: return "Observe..."
        }
    }
    
    var tooEarly: String {
        switch currentLanguage {
        case .english: return "Too early!"
        case .turkish: return "Çok erken!"
        case .spanish: return "¡Muy pronto!"
        case .german: return "Zu früh!"
        case .french: return "Trop tôt!"
        case .arabic: return "مبكر جداً!"
        case .chinese: return "太早了！"
        case .japanese: return "早すぎ！"
        case .korean: return "너무 빨라요!"
        case .portuguese: return "Muito cedo!"
        }
    }
    
    var rememberThePattern: String {
        switch currentLanguage {
        case .english: return "Remember the pattern"
        case .turkish: return "Deseni hatırla"
        case .spanish: return "Recuerda el patrón"
        case .german: return "Merke dir das Muster"
        case .french: return "Mémorise le motif"
        case .arabic: return "تذكر النمط"
        case .chinese: return "记住图案"
        case .japanese: return "パターンを覚えて"
        case .korean: return "패턴을 기억하세요"
        case .portuguese: return "Lembre o padrão"
        }
    }
    
    var tapWhenGreen: String {
        switch currentLanguage {
        case .english: return "Tap when the circle turns green"
        case .turkish: return "Daire yeşile dönünce dokun"
        case .spanish: return "Toca cuando el círculo se ponga verde"
        case .german: return "Tippe wenn der Kreis grün wird"
        case .french: return "Appuie quand le cercle devient vert"
        case .arabic: return "انقر عندما تتحول الدائرة للأخضر"
        case .chinese: return "圆圈变绿时点击"
        case .japanese: return "円が緑になったらタップ"
        case .korean: return "원이 녹색으로 변하면 탭하세요"
        case .portuguese: return "Toque quando o círculo ficar verde"
        }
    }
    
    var trackHighlightedBalls: String {
        switch currentLanguage {
        case .english: return "Track the highlighted balls"
        case .turkish: return "Vurgulanan topları takip et"
        case .spanish: return "Sigue las bolas resaltadas"
        case .german: return "Verfolge die markierten Bälle"
        case .french: return "Suis les balles en surbrillance"
        case .arabic: return "تتبع الكرات المميزة"
        case .chinese: return "追踪高亮的球"
        case .japanese: return "ハイライトされたボールを追跡"
        case .korean: return "강조된 공을 추적하세요"
        case .portuguese: return "Rastreie as bolas destacadas"
        }
    }
    
    // MARK: - Game Instructions
    var doesColorMatch: String {
        switch currentLanguage {
        case .english: return "Does the COLOR match the WORD?"
        case .turkish: return "RENK, KELİME ile eşleşiyor mu?"
        case .spanish: return "¿El COLOR coincide con la PALABRA?"
        case .german: return "Passt die FARBE zum WORT?"
        case .french: return "La COULEUR correspond-elle au MOT?"
        case .arabic: return "هل يتطابق اللون مع الكلمة؟"
        case .chinese: return "颜色与单词匹配吗？"
        case .japanese: return "色は単語と一致していますか？"
        case .korean: return "색상이 단어와 일치하나요?"
        case .portuguese: return "A COR corresponde à PALAVRA?"
        }
    }
    
    var solveMathFast: String {
        switch currentLanguage {
        case .english: return "Solve math problems fast!"
        case .turkish: return "Matematik problemlerini hızlı çöz!"
        case .spanish: return "¡Resuelve problemas matemáticos rápido!"
        case .german: return "Löse Mathe-Aufgaben schnell!"
        case .french: return "Résous les problèmes de maths vite!"
        case .arabic: return "حل مسائل الرياضيات بسرعة!"
        case .chinese: return "快速解决数学问题！"
        case .japanese: return "数学問題を素早く解こう！"
        case .korean: return "수학 문제를 빠르게 풀어보세요!"
        case .portuguese: return "Resolva problemas de matemática rápido!"
        }
    }
    
    var countWordAppearances: String {
        switch currentLanguage {
        case .english: return "Count how many times a word appears"
        case .turkish: return "Bir kelimenin kaç kez göründüğünü say"
        case .spanish: return "Cuenta cuántas veces aparece una palabra"
        case .german: return "Zähle wie oft ein Wort erscheint"
        case .french: return "Compte combien de fois un mot apparaît"
        case .arabic: return "عد كم مرة تظهر الكلمة"
        case .chinese: return "数一数单词出现了多少次"
        case .japanese: return "単語が何回出るか数えよう"
        case .korean: return "단어가 몇 번 나타나는지 세어보세요"
        case .portuguese: return "Conte quantas vezes a palavra aparece"
        }
    }
    
    var howManyTimes: String {
        switch currentLanguage {
        case .english: return "How many times does it appear?"
        case .turkish: return "Kaç kez görünüyor?"
        case .spanish: return "¿Cuántas veces aparece?"
        case .german: return "Wie oft erscheint es?"
        case .french: return "Combien de fois apparaît-il?"
        case .arabic: return "كم مرة تظهر؟"
        case .chinese: return "出现了多少次？"
        case .japanese: return "何回現れますか？"
        case .korean: return "몇 번 나타나나요?"
        case .portuguese: return "Quantas vezes aparece?"
        }
    }
    
    var find: String {
        switch currentLanguage {
        case .english: return "Find"
        case .turkish: return "Bul"
        case .spanish: return "Encuentra"
        case .german: return "Finde"
        case .french: return "Trouve"
        case .arabic: return "اعثر على"
        case .chinese: return "找到"
        case .japanese: return "探す"
        case .korean: return "찾기"
        case .portuguese: return "Encontre"
        }
    }
    
    // MARK: - Color Words for Stroop Game
    var colorRed: String {
        switch currentLanguage {
        case .english: return "RED"
        case .turkish: return "KIRMIZI"
        case .spanish: return "ROJO"
        case .german: return "ROT"
        case .french: return "ROUGE"
        case .arabic: return "أحمر"
        case .chinese: return "红色"
        case .japanese: return "赤"
        case .korean: return "빨강"
        case .portuguese: return "VERMELHO"
        }
    }
    
    var colorBlue: String {
        switch currentLanguage {
        case .english: return "BLUE"
        case .turkish: return "MAVİ"
        case .spanish: return "AZUL"
        case .german: return "BLAU"
        case .french: return "BLEU"
        case .arabic: return "أزرق"
        case .chinese: return "蓝色"
        case .japanese: return "青"
        case .korean: return "파랑"
        case .portuguese: return "AZUL"
        }
    }
    
    var colorGreen: String {
        switch currentLanguage {
        case .english: return "GREEN"
        case .turkish: return "YEŞİL"
        case .spanish: return "VERDE"
        case .german: return "GRÜN"
        case .french: return "VERT"
        case .arabic: return "أخضر"
        case .chinese: return "绿色"
        case .japanese: return "緑"
        case .korean: return "초록"
        case .portuguese: return "VERDE"
        }
    }
    
    var colorYellow: String {
        switch currentLanguage {
        case .english: return "YELLOW"
        case .turkish: return "SARI"
        case .spanish: return "AMARILLO"
        case .german: return "GELB"
        case .french: return "JAUNE"
        case .arabic: return "أصفر"
        case .chinese: return "黄色"
        case .japanese: return "黄"
        case .korean: return "노랑"
        case .portuguese: return "AMARELO"
        }
    }
    
    var colorPurple: String {
        switch currentLanguage {
        case .english: return "PURPLE"
        case .turkish: return "MOR"
        case .spanish: return "PÚRPURA"
        case .german: return "LILA"
        case .french: return "VIOLET"
        case .arabic: return "بنفسجي"
        case .chinese: return "紫色"
        case .japanese: return "紫"
        case .korean: return "보라"
        case .portuguese: return "ROXO"
        }
    }
    
    var colorOrange: String {
        switch currentLanguage {
        case .english: return "ORANGE"
        case .turkish: return "TURUNCU"
        case .spanish: return "NARANJA"
        case .german: return "ORANGE"
        case .french: return "ORANGE"
        case .arabic: return "برتقالي"
        case .chinese: return "橙色"
        case .japanese: return "オレンジ"
        case .korean: return "주황"
        case .portuguese: return "LARANJA"
        }
    }
    
    var colorTextMatchQuestion: String {
        switch currentLanguage {
        case .english: return "Does the color of the text match the word?"
        case .turkish: return "Yazının rengi kelimeyle eşleşiyor mu?"
        case .spanish: return "¿El color del texto coincide con la palabra?"
        case .german: return "Passt die Textfarbe zum Wort?"
        case .french: return "La couleur du texte correspond-elle au mot?"
        case .arabic: return "هل لون النص يتطابق مع الكلمة؟"
        case .chinese: return "文字的颜色与单词匹配吗？"
        case .japanese: return "文字の色は単語と一致していますか？"
        case .korean: return "텍스트 색상이 단어와 일치하나요?"
        case .portuguese: return "A cor do texto corresponde à palavra?"
        }
    }
    
    // Color array helper for games
    func localizedColors() -> [(Color, String)] {
        return [
            (.red, colorRed),
            (.blue, colorBlue),
            (.green, colorGreen),
            (.yellow, colorYellow),
            (.purple, colorPurple),
            (.orange, colorOrange)
        ]
    }
    
    // MARK: - Word Bank for Word Focus Game
    var gameWordFocus: String {
        switch currentLanguage {
        case .english: return "FOCUS"
        case .turkish: return "ODAK"
        case .spanish: return "ENFOQUE"
        case .german: return "FOKUS"
        case .french: return "FOCUS"
        case .arabic: return "تركيز"
        case .chinese: return "专注"
        case .japanese: return "集中"
        case .korean: return "집중"
        case .portuguese: return "FOCO"
        }
    }
    
    var gameWordCalm: String {
        switch currentLanguage {
        case .english: return "CALM"
        case .turkish: return "SAKİN"
        case .spanish: return "CALMA"
        case .german: return "RUHE"
        case .french: return "CALME"
        case .arabic: return "هدوء"
        case .chinese: return "平静"
        case .japanese: return "静か"
        case .korean: return "평온"
        case .portuguese: return "CALMO"
        }
    }
    
    var gameWordMind: String {
        switch currentLanguage {
        case .english: return "MIND"
        case .turkish: return "ZİHİN"
        case .spanish: return "MENTE"
        case .german: return "GEIST"
        case .french: return "ESPRIT"
        case .arabic: return "عقل"
        case .chinese: return "思想"
        case .japanese: return "心"
        case .korean: return "마음"
        case .portuguese: return "MENTE"
        }
    }
    
    var gameWordThink: String {
        switch currentLanguage {
        case .english: return "THINK"
        case .turkish: return "DÜŞÜN"
        case .spanish: return "PIENSA"
        case .german: return "DENKE"
        case .french: return "PENSE"
        case .arabic: return "فكر"
        case .chinese: return "思考"
        case .japanese: return "考える"
        case .korean: return "생각"
        case .portuguese: return "PENSE"
        }
    }
    
    var gameWordBrain: String {
        switch currentLanguage {
        case .english: return "BRAIN"
        case .turkish: return "BEYİN"
        case .spanish: return "CEREBRO"
        case .german: return "GEHIRN"
        case .french: return "CERVEAU"
        case .arabic: return "دماغ"
        case .chinese: return "大脑"
        case .japanese: return "脳"
        case .korean: return "뇌"
        case .portuguese: return "CÉREBRO"
        }
    }
    
    var gameWordPeace: String {
        switch currentLanguage {
        case .english: return "PEACE"
        case .turkish: return "HUZUR"
        case .spanish: return "PAZ"
        case .german: return "FRIEDEN"
        case .french: return "PAIX"
        case .arabic: return "سلام"
        case .chinese: return "和平"
        case .japanese: return "平和"
        case .korean: return "평화"
        case .portuguese: return "PAZ"
        }
    }
    
    var gameWordZen: String {
        switch currentLanguage {
        case .english: return "ZEN"
        case .turkish: return "ZEN"
        case .spanish: return "ZEN"
        case .german: return "ZEN"
        case .french: return "ZEN"
        case .arabic: return "زين"
        case .chinese: return "禅"
        case .japanese: return "禅"
        case .korean: return "선"
        case .portuguese: return "ZEN"
        }
    }
    
    var gameWordFlow: String {
        switch currentLanguage {
        case .english: return "FLOW"
        case .turkish: return "AKIŞ"
        case .spanish: return "FLUJO"
        case .german: return "FLUSS"
        case .french: return "FLUX"
        case .arabic: return "تدفق"
        case .chinese: return "流动"
        case .japanese: return "流れ"
        case .korean: return "흐름"
        case .portuguese: return "FLUXO"
        }
    }
    
    var gameWordClear: String {
        switch currentLanguage {
        case .english: return "CLEAR"
        case .turkish: return "BERRAK"
        case .spanish: return "CLARO"
        case .german: return "KLAR"
        case .french: return "CLAIR"
        case .arabic: return "واضح"
        case .chinese: return "清晰"
        case .japanese: return "明確"
        case .korean: return "명확"
        case .portuguese: return "CLARO"
        }
    }
    
    var gameWordSharp: String {
        switch currentLanguage {
        case .english: return "SHARP"
        case .turkish: return "KESKİN"
        case .spanish: return "AGUDO"
        case .german: return "SCHARF"
        case .french: return "VIF"
        case .arabic: return "حاد"
        case .chinese: return "敏锐"
        case .japanese: return "鋭い"
        case .korean: return "날카로운"
        case .portuguese: return "AFIADO"
        }
    }
    
    // Word bank array helper for games
    func localizedWordBank() -> [String] {
        return [gameWordFocus, gameWordCalm, gameWordMind, gameWordThink, gameWordBrain, gameWordPeace, gameWordZen, gameWordFlow, gameWordClear, gameWordSharp]
    }
    
    var time: String {
        switch currentLanguage {
        case .english: return "Time"
        case .turkish: return "Süre"
        case .spanish: return "Tiempo"
        case .german: return "Zeit"
        case .french: return "Temps"
        case .arabic: return "الوقت"
        case .chinese: return "时间"
        case .japanese: return "時間"
        case .korean: return "시간"
        case .portuguese: return "Tempo"
        }
    }
    
    var exerciseComplete: String {
        switch currentLanguage {
        case .english: return "Exercise Complete"
        case .turkish: return "Egzersiz Tamamlandı"
        case .spanish: return "Ejercicio Completo"
        case .german: return "Übung abgeschlossen"
        case .french: return "Exercice terminé"
        case .arabic: return "اكتمل التمرين"
        case .chinese: return "练习完成"
        case .japanese: return "エクササイズ完了"
        case .korean: return "운동 완료"
        case .portuguese: return "Exercício Concluído"
        }
    }
    
    var seconds: String {
        switch currentLanguage {
        case .english: return "seconds"
        case .turkish: return "saniye"
        case .spanish: return "segundos"
        case .german: return "Sekunden"
        case .french: return "secondes"
        case .arabic: return "ثواني"
        case .chinese: return "秒"
        case .japanese: return "秒"
        case .korean: return "초"
        case .portuguese: return "segundos"
        }
    }
    
    // MARK: - Lives System
    var lives: String {
        switch currentLanguage {
        case .english: return "Lives"
        case .turkish: return "Can"
        case .spanish: return "Vidas"
        case .german: return "Leben"
        case .french: return "Vies"
        case .arabic: return "أرواح"
        case .chinese: return "生命"
        case .japanese: return "ライフ"
        case .korean: return "생명"
        case .portuguese: return "Vidas"
        }
    }
    
    var noLivesLeft: String {
        switch currentLanguage {
        case .english: return "No Lives Left!"
        case .turkish: return "Can Kalmadı!"
        case .spanish: return "¡Sin Vidas!"
        case .german: return "Keine Leben mehr!"
        case .french: return "Plus de vies!"
        case .arabic: return "لا أرواح متبقية!"
        case .chinese: return "没有生命了！"
        case .japanese: return "ライフがありません！"
        case .korean: return "생명이 없습니다!"
        case .portuguese: return "Sem Vidas!"
        }
    }
    
    var nextLifeIn: String {
        switch currentLanguage {
        case .english: return "Next life in"
        case .turkish: return "Sonraki can"
        case .spanish: return "Próxima vida en"
        case .german: return "Nächstes Leben in"
        case .french: return "Prochaine vie dans"
        case .arabic: return "الحياة التالية في"
        case .chinese: return "下一条命"
        case .japanese: return "次のライフまで"
        case .korean: return "다음 생명까지"
        case .portuguese: return "Próxima vida em"
        }
    }
    
    var watchAdForLife: String {
        switch currentLanguage {
        case .english: return "Watch Ad (+1 Life)"
        case .turkish: return "Reklam İzle (+1 Can)"
        case .spanish: return "Ver Anuncio (+1 Vida)"
        case .german: return "Werbung ansehen (+1 Leben)"
        case .french: return "Regarder pub (+1 Vie)"
        case .arabic: return "شاهد إعلان (+1 روح)"
        case .chinese: return "观看广告 (+1生命)"
        case .japanese: return "広告を見る (+1ライフ)"
        case .korean: return "광고 보기 (+1생명)"
        case .portuguese: return "Ver Anúncio (+1 Vida)"
        }
    }
    
    var dailyBonus: String {
        switch currentLanguage {
        case .english: return "Daily Bonus!"
        case .turkish: return "Günlük Bonus!"
        case .spanish: return "¡Bono Diario!"
        case .german: return "Tagesbonus!"
        case .french: return "Bonus Quotidien!"
        case .arabic: return "مكافأة يومية!"
        case .chinese: return "每日奖励！"
        case .japanese: return "デイリーボーナス！"
        case .korean: return "일일 보너스!"
        case .portuguese: return "Bônus Diário!"
        }
    }
    
    var waitOrWatch: String {
        switch currentLanguage {
        case .english: return "Wait for regeneration or watch an ad"
        case .turkish: return "Yenilenmesini bekle veya reklam izle"
        case .spanish: return "Espera la regeneración o mira un anuncio"
        case .german: return "Warte auf Regeneration oder schau Werbung"
        case .french: return "Attends la régénération ou regarde une pub"
        case .arabic: return "انتظر التجديد أو شاهد إعلان"
        case .chinese: return "等待恢复或观看广告"
        case .japanese: return "回復を待つか広告を見る"
        case .korean: return "재생성을 기다리거나 광고 보기"
        case .portuguese: return "Espere regenerar ou assista um anúncio"
        }
    }
    
    var getExtraLife: String {
        switch currentLanguage {
        case .english: return "Get Extra Life"
        case .turkish: return "Ekstra Can Al"
        case .spanish: return "Obtener Vida Extra"
        case .german: return "Extra Leben erhalten"
        case .french: return "Obtenir vie supplémentaire"
        case .arabic: return "احصل على حياة إضافية"
        case .chinese: return "获得额外生命"
        case .japanese: return "追加ライフを獲得"
        case .korean: return "추가 생명 얻기"
        case .portuguese: return "Obter Vida Extra"
        }
    }
    
    var adsRemainingToday: String {
        switch currentLanguage {
        case .english: return "ads remaining today"
        case .turkish: return "reklam hakkı kaldı"
        case .spanish: return "anuncios restantes hoy"
        case .german: return "Werbungen heute übrig"
        case .french: return "pubs restantes aujourd'hui"
        case .arabic: return "إعلانات متبقية اليوم"
        case .chinese: return "今日剩余广告"
        case .japanese: return "本日の残り広告"
        case .korean: return "오늘 남은 광고"
        case .portuguese: return "anúncios restantes hoje"
        }
    }
    
    var wait: String {
        switch currentLanguage {
        case .english: return "Wait"
        case .turkish: return "Bekle"
        case .spanish: return "Esperar"
        case .german: return "Warten"
        case .french: return "Attendre"
        case .arabic: return "انتظر"
        case .chinese: return "等待"
        case .japanese: return "待つ"
        case .korean: return "기다리기"
        case .portuguese: return "Esperar"
        }
    }
    
    // MARK: - User Profile
    var whatShouldWeCallYou: String {
        switch currentLanguage {
        case .english: return "What should we call you?"
        case .turkish: return "Sana ne diyelim?"
        case .spanish: return "¿Cómo debemos llamarte?"
        case .german: return "Wie sollen wir dich nennen?"
        case .french: return "Comment devons-nous t'appeler?"
        case .arabic: return "ماذا يجب أن نناديك؟"
        case .chinese: return "我们应该怎么称呼你？"
        case .japanese: return "どう呼べばいいですか？"
        case .korean: return "뭐라고 부를까요?"
        case .portuguese: return "Como devemos te chamar?"
        }
    }
    
    var yourName: String {
        switch currentLanguage {
        case .english: return "Your name"
        case .turkish: return "Adın"
        case .spanish: return "Tu nombre"
        case .german: return "Dein Name"
        case .french: return "Ton nom"
        case .arabic: return "اسمك"
        case .chinese: return "你的名字"
        case .japanese: return "お名前"
        case .korean: return "이름"
        case .portuguese: return "Seu nome"
        }
    }
    
    var chooseYourAvatar: String {
        switch currentLanguage {
        case .english: return "Choose your avatar"
        case .turkish: return "Avatarını seç"
        case .spanish: return "Elige tu avatar"
        case .german: return "Wähle deinen Avatar"
        case .french: return "Choisis ton avatar"
        case .arabic: return "اختر صورتك الرمزية"
        case .chinese: return "选择你的头像"
        case .japanese: return "アバターを選んでください"
        case .korean: return "아바타를 선택하세요"
        case .portuguese: return "Escolha seu avatar"
        }
    }
    
    var dailyGoal: String {
        switch currentLanguage {
        case .english: return "Daily goal"
        case .turkish: return "Günlük hedef"
        case .spanish: return "Meta diaria"
        case .german: return "Tagesziel"
        case .french: return "Objectif quotidien"
        case .arabic: return "الهدف اليومي"
        case .chinese: return "每日目标"
        case .japanese: return "目標"
        case .korean: return "일일 목표"
        case .portuguese: return "Meta diária"
        }
    }
    
    var howManyMinutesPerDay: String {
        switch currentLanguage {
        case .english: return "How many minutes per day?"
        case .turkish: return "Günde kaç dakika?"
        case .spanish: return "¿Cuántos minutos al día?"
        case .german: return "Wie viele Minuten pro Tag?"
        case .french: return "Combien de minutes par jour?"
        case .arabic: return "كم دقيقة في اليوم؟"
        case .chinese: return "每天多少分钟？"
        case .japanese: return "1日何分？"
        case .korean: return "하루에 몇 분?"
        case .portuguese: return "Quantos minutos por dia?"
        }
    }
    
    var letsBegin: String {
        switch currentLanguage {
        case .english: return "Let's Begin!"
        case .turkish: return "Başlayalım!"
        case .spanish: return "¡Comencemos!"
        case .german: return "Los geht's!"
        case .french: return "Commençons!"
        case .arabic: return "لنبدأ!"
        case .chinese: return "开始吧！"
        case .japanese: return "始めましょう！"
        case .korean: return "시작해볼까요!"
        case .portuguese: return "Vamos começar!"
        }
    }
    
    var skipForNow: String {
        switch currentLanguage {
        case .english: return "Skip for now"
        case .turkish: return "Şimdilik atla"
        case .spanish: return "Saltar por ahora"
        case .german: return "Vorerst überspringen"
        case .french: return "Passer pour l'instant"
        case .arabic: return "تخطي الآن"
        case .chinese: return "暂时跳过"
        case .japanese: return "今はスキップ"
        case .korean: return "지금은 건너뛰기"
        case .portuguese: return "Pular por agora"
        }
    }
    
    // MARK: - Greetings with time
    var lateNightFocus: String {
        switch currentLanguage {
        case .english: return "Late night focus?"
        case .turkish: return "Gece geç odaklanma?"
        case .spanish: return "¿Enfoque nocturno?"
        case .german: return "Späte Nachtfokus?"
        case .french: return "Focus de fin de soirée?"
        case .arabic: return "تركيز في وقت متأخر؟"
        case .chinese: return "深夜专注？"
        case .japanese: return "夜遅くの集中？"
        case .korean: return "늦은 밤 집중?"
        case .portuguese: return "Foco noturno?"
        }
    }
    
    // MARK: - Session Recommendations
    var morningActivation: String {
        switch currentLanguage {
        case .english: return "Morning Activation"
        case .turkish: return "Sabah Aktivasyonu"
        case .spanish: return "Activación Matutina"
        case .german: return "Morgenaktivierung"
        case .french: return "Activation Matinale"
        case .arabic: return "تنشيط الصباح"
        case .chinese: return "晨间激活"
        case .japanese: return "朝の活性化"
        case .korean: return "아침 활성화"
        case .portuguese: return "Ativação Matinal"
        }
    }
    
    var peakFocusTime: String {
        switch currentLanguage {
        case .english: return "Peak Focus Time"
        case .turkish: return "En Yoğun Odak Zamanı"
        case .spanish: return "Hora Pico de Enfoque"
        case .german: return "Spitzenfokuszeit"
        case .french: return "Heure de Concentration Maximale"
        case .arabic: return "وقت الذروة للتركيز"
        case .chinese: return "专注力巅峰时刻"
        case .japanese: return "集中力ピークタイム"
        case .korean: return "최고 집중 시간"
        case .portuguese: return "Horário de Pico de Foco"
        }
    }
    
    var afternoonReset: String {
        switch currentLanguage {
        case .english: return "Afternoon Reset"
        case .turkish: return "Öğleden Sonra Yenileme"
        case .spanish: return "Reinicio de la Tarde"
        case .german: return "Nachmittags-Reset"
        case .french: return "Reset de l'Après-midi"
        case .arabic: return "إعادة تعيين بعد الظهر"
        case .chinese: return "下午重置"
        case .japanese: return "午後のリセット"
        case .korean: return "오후 리셋"
        case .portuguese: return "Reset da Tarde"
        }
    }
    
    var eveningWindDown: String {
        switch currentLanguage {
        case .english: return "Evening Wind-Down"
        case .turkish: return "Akşam Gevşeme"
        case .spanish: return "Relajación Nocturna"
        case .german: return "Abend-Entspannung"
        case .french: return "Détente du Soir"
        case .arabic: return "استرخاء المساء"
        case .chinese: return "晚间放松"
        case .japanese: return "夜のリラックス"
        case .korean: return "저녁 휴식"
        case .portuguese: return "Relaxamento Noturno"
        }
    }
    
    var nightCalm: String {
        switch currentLanguage {
        case .english: return "Night Calm"
        case .turkish: return "Gece Sakinliği"
        case .spanish: return "Calma Nocturna"
        case .german: return "Nachtruhe"
        case .french: return "Calme Nocturne"
        case .arabic: return "هدوء الليل"
        case .chinese: return "夜间平静"
        case .japanese: return "夜の静けさ"
        case .korean: return "밤의 평온"
        case .portuguese: return "Calma Noturna"
        }
    }
    
    // Session recommendation descriptions
    var morningActivationDesc: String {
        switch currentLanguage {
        case .english: return "Start your day with quick reaction games"
        case .turkish: return "Güne hızlı reaksiyon oyunlarıyla başla"
        case .spanish: return "Comienza el día con juegos de reacción rápida"
        case .german: return "Starte den Tag mit schnellen Reaktionsspielen"
        case .french: return "Commence ta journée avec des jeux de réaction"
        case .arabic: return "ابدأ يومك بألعاب رد الفعل السريع"
        case .chinese: return "以快速反应游戏开始新的一天"
        case .japanese: return "反射ゲームで1日をスタート"
        case .korean: return "빠른 반응 게임으로 하루를 시작하세요"
        case .portuguese: return "Comece o dia com jogos de reação rápida"
        }
    }
    
    var peakFocusTimeDesc: String {
        switch currentLanguage {
        case .english: return "Your brain is sharp - tackle challenges!"
        case .turkish: return "Beynin keskin - zorluklara meydan oku!"
        case .spanish: return "Tu cerebro está afilado - ¡acepta desafíos!"
        case .german: return "Dein Gehirn ist scharf - nimm Herausforderungen an!"
        case .french: return "Ton cerveau est vif - relève des défis!"
        case .arabic: return "عقلك حاد - واجه التحديات!"
        case .chinese: return "你的大脑很敏锐 - 接受挑战吧！"
        case .japanese: return "頭が冴えてる - チャレンジしよう！"
        case .korean: return "뇌가 예리해요 - 도전하세요!"
        case .portuguese: return "Seu cérebro está afiado - aceite desafios!"
        }
    }
    
    var afternoonResetDesc: String {
        switch currentLanguage {
        case .english: return "Beat the slump with a quick mental reset"
        case .turkish: return "Öğle çöküntüsünü hızlı bir zihinsel reset ile yen"
        case .spanish: return "Supera la caída con un rápido reinicio mental"
        case .german: return "Überwinde das Tief mit einem schnellen Mental-Reset"
        case .french: return "Surmonte le creux avec un reset mental rapide"
        case .arabic: return "تغلب على الركود بإعادة ضبط ذهني سريع"
        case .chinese: return "通过快速的心理重置克服低迷"
        case .japanese: return "素早いメンタルリセットで午後の眠気を克服"
        case .korean: return "빠른 정신 리셋으로 슬럼프를 극복하세요"
        case .portuguese: return "Vença a queda com um reset mental rápido"
        }
    }
    
    var eveningWindDownDesc: String {
        switch currentLanguage {
        case .english: return "Transition to relaxation mode"
        case .turkish: return "Rahatlama moduna geç"
        case .spanish: return "Transición al modo relajación"
        case .german: return "Übergang in den Entspannungsmodus"
        case .french: return "Passe en mode détente"
        case .arabic: return "انتقل إلى وضع الاسترخاء"
        case .chinese: return "过渡到放松模式"
        case .japanese: return "リラックスモードへ移行"
        case .korean: return "휴식 모드로 전환"
        case .portuguese: return "Transição para o modo relaxamento"
        }
    }
    
    var nightCalmDesc: String {
        switch currentLanguage {
        case .english: return "Prepare your mind for rest"
        case .turkish: return "Zihnini dinlenmeye hazırla"
        case .spanish: return "Prepara tu mente para descansar"
        case .german: return "Bereite deinen Geist auf Ruhe vor"
        case .french: return "Prépare ton esprit au repos"
        case .arabic: return "جهز عقلك للراحة"
        case .chinese: return "让大脑准备休息"
        case .japanese: return "心を休息に備える"
        case .korean: return "마음을 휴식에 준비시키세요"
        case .portuguese: return "Prepare sua mente para descansar"
        }
    }
    
    var minutesDaily: String {
        switch currentLanguage {
        case .english: return "minutes daily"
        case .turkish: return "dakika/gün"
        case .spanish: return "minutos diarios"
        case .german: return "Minuten täglich"
        case .french: return "minutes par jour"
        case .arabic: return "دقيقة يومياً"
        case .chinese: return "分钟/天"
        case .japanese: return "分/日"
        case .korean: return "분/일"
        case .portuguese: return "minutos diários"
        }
    }
    
    // MARK: - Ambient Sounds
    var ambientSounds: String {
        switch currentLanguage {
        case .english: return "Ambient Sounds"
        case .turkish: return "Ortam Sesleri"
        case .spanish: return "Sonidos Ambientales"
        case .german: return "Umgebungsgeräusche"
        case .french: return "Sons Ambiants"
        case .arabic: return "أصوات محيطة"
        case .chinese: return "环境音"
        case .japanese: return "環境音"
        case .korean: return "환경 소리"
        case .portuguese: return "Sons Ambiente"
        }
    }
    
    var addSound: String {
        switch currentLanguage {
        case .english: return "Add Sound"
        case .turkish: return "Ses Ekle"
        case .spanish: return "Agregar Sonido"
        case .german: return "Ton hinzufügen"
        case .french: return "Ajouter un Son"
        case .arabic: return "إضافة صوت"
        case .chinese: return "添加声音"
        case .japanese: return "サウンドを追加"
        case .korean: return "소리 추가"
        case .portuguese: return "Adicionar Som"
        }
    }
    
    var none: String {
        switch currentLanguage {
        case .english: return "None"
        case .turkish: return "Yok"
        case .spanish: return "Ninguno"
        case .german: return "Keine"
        case .french: return "Aucun"
        case .arabic: return "لا شيء"
        case .chinese: return "无"
        case .japanese: return "なし"
        case .korean: return "없음"
        case .portuguese: return "Nenhum"
        }
    }
    
    var rain: String {
        switch currentLanguage {
        case .english: return "Rain"
        case .turkish: return "Yağmur"
        case .spanish: return "Lluvia"
        case .german: return "Regen"
        case .french: return "Pluie"
        case .arabic: return "مطر"
        case .chinese: return "雨声"
        case .japanese: return "雨"
        case .korean: return "비"
        case .portuguese: return "Chuva"
        }
    }
    
    var ocean: String {
        switch currentLanguage {
        case .english: return "Ocean"
        case .turkish: return "Okyanus"
        case .spanish: return "Océano"
        case .german: return "Ozean"
        case .french: return "Océan"
        case .arabic: return "محيط"
        case .chinese: return "海洋"
        case .japanese: return "海"
        case .korean: return "바다"
        case .portuguese: return "Oceano"
        }
    }
    
    var forest: String {
        switch currentLanguage {
        case .english: return "Forest"
        case .turkish: return "Orman"
        case .spanish: return "Bosque"
        case .german: return "Wald"
        case .french: return "Forêt"
        case .arabic: return "غابة"
        case .chinese: return "森林"
        case .japanese: return "森"
        case .korean: return "숲"
        case .portuguese: return "Floresta"
        }
    }
    
    var fireplace: String {
        switch currentLanguage {
        case .english: return "Fireplace"
        case .turkish: return "Şömine"
        case .spanish: return "Chimenea"
        case .german: return "Kamin"
        case .french: return "Cheminée"
        case .arabic: return "موقد"
        case .chinese: return "壁炉"
        case .japanese: return "暖炉"
        case .korean: return "벽난로"
        case .portuguese: return "Lareira"
        }
    }
    
    var whiteNoise: String {
        switch currentLanguage {
        case .english: return "White Noise"
        case .turkish: return "Beyaz Gürültü"
        case .spanish: return "Ruido Blanco"
        case .german: return "Weißes Rauschen"
        case .french: return "Bruit Blanc"
        case .arabic: return "ضوضاء بيضاء"
        case .chinese: return "白噪音"
        case .japanese: return "ホワイトノイズ"
        case .korean: return "백색 소음"
        case .portuguese: return "Ruído Branco"
        }
    }
    
    var lofi: String {
        switch currentLanguage {
        case .english: return "Lo-Fi"
        case .turkish: return "Lo-Fi"
        case .spanish: return "Lo-Fi"
        case .german: return "Lo-Fi"
        case .french: return "Lo-Fi"
        case .arabic: return "لو-فاي"
        case .chinese: return "Lo-Fi"
        case .japanese: return "Lo-Fi"
        case .korean: return "Lo-Fi"
        case .portuguese: return "Lo-Fi"
        }
    }
    
    // MARK: - Splash Screen & Onboarding
    var tagline: String {
        switch currentLanguage {
        case .english: return "Reset your mind. Sharpen your focus."
        case .turkish: return "Zihnini sıfırla. Odağını keskinleştir."
        case .spanish: return "Reinicia tu mente. Agudiza tu enfoque."
        case .german: return "Setz deinen Geist zurück. Schärfe deinen Fokus."
        case .french: return "Réinitialise ton esprit. Affûte ta concentration."
        case .arabic: return "أعد ضبط عقلك. اشحذ تركيزك."
        case .chinese: return "重置思维。锐化专注。"
        case .japanese: return "心をリセット。集中力を研ぎ澄ます。"
        case .korean: return "마음을 리셋하세요. 집중력을 날카롭게."
        case .portuguese: return "Reinicie sua mente. Aguçe seu foco."
        }
    }
    
    var days: String {
        switch currentLanguage {
        case .english: return "days"
        case .turkish: return "gün"
        case .spanish: return "días"
        case .german: return "Tage"
        case .french: return "jours"
        case .arabic: return "أيام"
        case .chinese: return "天"
        case .japanese: return "日"
        case .korean: return "일"
        case .portuguese: return "dias"
        }
    }
    
    var streakMilestone: String {
        switch currentLanguage {
        case .english: return "🔥 Streak Milestone!"
        case .turkish: return "🔥 Seri Başarısı!"
        case .spanish: return "🔥 ¡Hito de Racha!"
        case .german: return "🔥 Streak-Meilenstein!"
        case .french: return "🔥 Jalon de série!"
        case .arabic: return "🔥 إنجاز السلسلة!"
        case .chinese: return "🔥 连续里程碑！"
        case .japanese: return "🔥 ストリークマイルストーン!"
        case .korean: return "🔥 연속 기록 달성!"
        case .portuguese: return "🔥 Marco de Sequência!"
        }
    }
    
    func streakConsistentMessage(_ days: Int) -> String {
        switch currentLanguage {
        case .english: return "You've been consistent for \(days) days.\nKeep up the amazing work!"
        case .turkish: return "\(days) gündür tutarlısın.\nHarika çalışmaya devam et!"
        case .spanish: return "Has sido constante durante \(days) días.\n¡Sigue con el increíble trabajo!"
        case .german: return "Du warst \(days) Tage lang konsequent.\nWeiter so!"
        case .french: return "Tu as été régulier pendant \(days) jours.\nContinue ce travail incroyable!"
        case .arabic: return "لقد كنت ثابتاً لمدة \(days) أيام.\nواصل العمل المذهل!"
        case .chinese: return "你已经坚持了\(days)天。\n继续保持！"
        case .japanese: return "\(days)日間継続しています。\n素晴らしい仕事を続けてください！"
        case .korean: return "\(days)일 동안 꾸준히 했습니다.\n훌륭한 작업을 계속하세요!"
        case .portuguese: return "Você tem sido consistente por \(days) dias.\nContinue o incrível trabalho!"
        }
    }
    
    var shortCognitiveExercises: String {
        switch currentLanguage {
        case .english: return "Short cognitive exercises designed to improve attention and reaction."
        case .turkish: return "Dikkat ve tepki süresini geliştirmek için tasarlanmış kısa bilişsel egzersizler."
        case .spanish: return "Ejercicios cognitivos cortos diseñados para mejorar la atención y la reacción."
        case .german: return "Kurze kognitive Übungen zur Verbesserung von Aufmerksamkeit und Reaktion."
        case .french: return "Courts exercices cognitifs conçus pour améliorer l'attention et la réaction."
        case .arabic: return "تمارين معرفية قصيرة مصممة لتحسين الانتباه ورد الفعل."
        case .chinese: return "旨在提高注意力和反应能力的短期认知练习。"
        case .japanese: return "注意力と反応を向上させるための短い認知エクササイズ。"
        case .korean: return "주의력과 반응을 향상시키도록 설계된 짧은 인지 운동."
        case .portuguese: return "Exercícios cognitivos curtos projetados para melhorar atenção e reação."
        }
    }
    
    var twoModesOneGoal: String {
        switch currentLanguage {
        case .english: return "Two modes. One goal."
        case .turkish: return "İki mod. Tek hedef."
        case .spanish: return "Dos modos. Un objetivo."
        case .german: return "Zwei Modi. Ein Ziel."
        case .french: return "Deux modes. Un objectif."
        case .arabic: return "وضعان. هدف واحد."
        case .chinese: return "两种模式。一个目标。"
        case .japanese: return "2つのモード。1つの目標。"
        case .korean: return "두 가지 모드. 하나의 목표."
        case .portuguese: return "Dois modos. Um objetivo."
        }
    }
    
    var fairOptionalRewards: String {
        switch currentLanguage {
        case .english: return "Fair & optional rewards"
        case .turkish: return "Adil ve isteğe bağlı ödüller"
        case .spanish: return "Recompensas justas y opcionales"
        case .german: return "Faire & optionale Belohnungen"
        case .french: return "Récompenses équitables et optionnelles"
        case .arabic: return "مكافآت عادلة واختيارية"
        case .chinese: return "公平且可选的奖励"
        case .japanese: return "公平でオプションの報酬"
        case .korean: return "공정하고 선택적인 보상"
        case .portuguese: return "Recompensas justas e opcionais"
        }
    }
    
    var youreInControl: String {
        switch currentLanguage {
        case .english: return "You're in control."
        case .turkish: return "Kontrol sende."
        case .spanish: return "Tú tienes el control."
        case .german: return "Du hast die Kontrolle."
        case .french: return "Tu as le contrôle."
        case .arabic: return "أنت المتحكم."
        case .chinese: return "由你掌控。"
        case .japanese: return "あなたがコントロールしています。"
        case .korean: return "당신이 통제합니다."
        case .portuguese: return "Você está no controle."
        }
    }
    
    var allDataStaysOnDevice: String {
        switch currentLanguage {
        case .english: return "All data stays on your device."
        case .turkish: return "Tüm veriler cihazında kalır."
        case .spanish: return "Todos los datos permanecen en tu dispositivo."
        case .german: return "Alle Daten bleiben auf deinem Gerät."
        case .french: return "Toutes les données restent sur ton appareil."
        case .arabic: return "جميع البيانات تبقى على جهازك."
        case .chinese: return "所有数据都保存在您的设备上。"
        case .japanese: return "すべてのデータはデバイスに残ります。"
        case .korean: return "모든 데이터는 기기에 유지됩니다."
        case .portuguese: return "Todos os dados ficam no seu dispositivo."
        }
    }
    
    var noTrackingNoPressure: String {
        switch currentLanguage {
        case .english: return "No tracking. No pressure."
        case .turkish: return "Takip yok. Baskı yok."
        case .spanish: return "Sin rastreo. Sin presión."
        case .german: return "Kein Tracking. Kein Druck."
        case .french: return "Pas de suivi. Pas de pression."
        case .arabic: return "بدون تتبع. بدون ضغط."
        case .chinese: return "无追踪。无压力。"
        case .japanese: return "追跡なし。プレッシャーなし。"
        case .korean: return "추적 없음. 압박 없음."
        case .portuguese: return "Sem rastreamento. Sem pressão."
        }
    }
    
    var useItWhenYouNeedIt: String {
        switch currentLanguage {
        case .english: return "Use it when you need it."
        case .turkish: return "İhtiyacın olduğunda kullan."
        case .spanish: return "Úsalo cuando lo necesites."
        case .german: return "Benutze es, wenn du es brauchst."
        case .french: return "Utilise-le quand tu en as besoin."
        case .arabic: return "استخدمه عندما تحتاجه."
        case .chinese: return "需要时使用。"
        case .japanese: return "必要なときに使用してください。"
        case .korean: return "필요할 때 사용하세요."
        case .portuguese: return "Use quando precisar."
        }
    }
    
    var noSubscriptions: String {
        switch currentLanguage {
        case .english: return "Start free"
        case .turkish: return "Ücretsiz başla"
        case .spanish: return "Empieza gratis"
        case .german: return "Kostenlos starten"
        case .french: return "Commencez gratuitement"
        case .arabic: return "ابدأ مجاناً"
        case .chinese: return "免费开始"
        case .japanese: return "無料で開始"
        case .korean: return "무료로 시작"
        case .portuguese: return "Comece grátis"
        }
    }
    
    var noForcedAds: String {
        switch currentLanguage {
        case .english: return "No forced ads"
        case .turkish: return "Zorunlu reklam yok"
        case .spanish: return "Sin anuncios forzados"
        case .german: return "Keine Zwangswerbung"
        case .french: return "Pas de pubs forcées"
        case .arabic: return "بدون إعلانات إجبارية"
        case .chinese: return "无强制广告"
        case .japanese: return "強制広告なし"
        case .korean: return "강제 광고 없음"
        case .portuguese: return "Sem anúncios forçados"
        }
    }
    
    // MARK: - Onboarding Ad Info
    var adInfo1: String {
        switch currentLanguage {
        case .english: return "We use optional rewarded ads."
        case .turkish: return "İsteğe bağlı ödüllü reklamlar kullanıyoruz."
        case .spanish: return "Usamos anuncios opcionales con recompensas."
        case .german: return "Wir nutzen optionale Werbevideos."
        case .french: return "Nous utilisons des pubs optionnelles."
        case .arabic: return "نستخدم إعلانات اختيارية مكافأة."
        case .chinese: return "我们使用可选的奖励广告。"
        case .japanese: return "オプションのリワード広告を使用しています。"
        case .korean: return "선택적 보상 광고를 사용합니다."
        case .portuguese: return "Usamos anúncios opcionais com recompensas."
        }
    }
    
    var adInfo2: String {
        switch currentLanguage {
        case .english: return "You choose when to watch them."
        case .turkish: return "Ne zaman izleyeceğinizi siz seçersiniz."
        case .spanish: return "Tú decides cuándo verlos."
        case .german: return "Du entscheidest, wann du sie siehst."
        case .french: return "Vous choisissez quand les regarder."
        case .arabic: return "أنت تختار متى تشاهدها."
        case .chinese: return "您选择何时观看。"
        case .japanese: return "いつ視聴するかはあなたが選びます。"
        case .korean: return "언제 시청할지 선택하세요."
        case .portuguese: return "Você escolhe quando assistir."
        }
    }
    
    var adInfo3: String {
        switch currentLanguage {
        case .english: return "They unlock extra sessions or retries."
        case .turkish: return "Ekstra oturum veya yeniden deneme açarlar."
        case .spanish: return "Desbloquean sesiones extra o reintentos."
        case .german: return "Sie schalten Extra-Sessions oder Wiederholungen frei."
        case .french: return "Ils débloquent des sessions ou des essais supplémentaires."
        case .arabic: return "تفتح جلسات إضافية أو إعادة المحاولة."
        case .chinese: return "它们可解锁额外课程或重试次数。"
        case .japanese: return "追加セッションやリトライを解除できます。"
        case .korean: return "추가 세션이나 재시도를 잠금 해제합니다."
        case .portuguese: return "Eles desbloqueiam sessões extras ou tentativas."
        }
    }
    
    var adInfo4: String {
        switch currentLanguage {
        case .english: return "Nothing is blocked behind payment."
        case .turkish: return "Hiçbir şey ödeme gerektirmez."
        case .spanish: return "Nada está bloqueado tras un pago."
        case .german: return "Nichts ist hinter einer Bezahlschranke."
        case .french: return "Rien n'est bloqué derrière un paiement."
        case .arabic: return "لا شيء محظور خلف الدفع."
        case .chinese: return "没有任何内容需要付费解锁。"
        case .japanese: return "有料でブロックされるものはありません。"
        case .korean: return "결제 뒤에 차단된 것은 없습니다."
        case .portuguese: return "Nada está bloqueado atrás de pagamento."
        }
    }
    
    // MARK: - HealthKit
    var healthKit: String {
        switch currentLanguage {
        case .english: return "Apple Health"
        case .turkish: return "Apple Health"
        case .spanish: return "Apple Salud"
        case .german: return "Apple Health"
        case .french: return "Apple Santé"
        case .arabic: return "صحة Apple"
        case .chinese: return "Apple 健康"
        case .japanese: return "Apple ヘルスケア"
        case .korean: return "Apple 건강"
        case .portuguese: return "Apple Saúde"
        }
    }
    
    var healthKitDescription: String {
        switch currentLanguage {
        case .english: return "Sync mindfulness minutes"
        case .turkish: return "Farkındalık dakikalarını senkronize et"
        case .spanish: return "Sincronizar minutos de atención plena"
        case .german: return "Achtsamkeitsminuten synchronisieren"
        case .french: return "Synchroniser les minutes de pleine conscience"
        case .arabic: return "مزامنة دقائق اليقظة"
        case .chinese: return "同步正念分钟"
        case .japanese: return "マインドフルネスの分数を同期"
        case .korean: return "마음챙김 시간 동기화"
        case .portuguese: return "Sincronizar minutos de mindfulness"
        }
    }
    
    var connect: String {
        switch currentLanguage {
        case .english: return "Connect"
        case .turkish: return "Bağla"
        case .spanish: return "Conectar"
        case .german: return "Verbinden"
        case .french: return "Connecter"
        case .arabic: return "اتصال"
        case .chinese: return "连接"
        case .japanese: return "接続"
        case .korean: return "연결"
        case .portuguese: return "Conectar"
        }
    }
    
    // MARK: - Dashboard
    var noDataYet: String {
        switch currentLanguage {
        case .english: return "No data yet"
        case .turkish: return "Henüz veri yok"
        case .spanish: return "Aún no hay datos"
        case .german: return "Noch keine Daten"
        case .french: return "Pas encore de données"
        case .arabic: return "لا توجد بيانات بعد"
        case .chinese: return "暂无数据"
        case .japanese: return "まだデータがありません"
        case .korean: return "아직 데이터 없음"
        case .portuguese: return "Ainda sem dados"
        }
    }
    
    var completeSomeSessions: String {
        switch currentLanguage {
        case .english: return "Complete some sessions to see your report"
        case .turkish: return "Raporunu görmek için birkaç seans tamamla"
        case .spanish: return "Completa algunas sesiones para ver tu informe"
        case .german: return "Schließe einige Sitzungen ab, um deinen Bericht zu sehen"
        case .french: return "Termine quelques sessions pour voir ton rapport"
        case .arabic: return "أكمل بعض الجلسات لرؤية تقريرك"
        case .chinese: return "完成一些课程以查看您的报告"
        case .japanese: return "レポートを見るためにいくつかのセッションを完了してください"
        case .korean: return "보고서를 보려면 세션을 완료하세요"
        case .portuguese: return "Complete algumas sessões para ver seu relatório"
        }
    }
    
    // MARK: - Block Puzzle (Additional)
    var holdPuzzle: String {
        switch currentLanguage {
        case .english: return "HOLD"
        case .turkish: return "TUT"
        case .spanish: return "GUARDAR"
        case .german: return "HALTEN"
        case .french: return "TENIR"
        case .arabic: return "احتفظ"
        case .chinese: return "保持"
        case .japanese: return "ホールド"
        case .korean: return "홀드"
        case .portuguese: return "SEGURAR"
        }
    }
    
    var nextPuzzle: String {
        switch currentLanguage {
        case .english: return "NEXT"
        case .turkish: return "SONRAKİ"
        case .spanish: return "SIGUIENTE"
        case .german: return "NÄCHSTE"
        case .french: return "SUIVANT"
        case .arabic: return "التالي"
        case .chinese: return "下一个"
        case .japanese: return "次"
        case .korean: return "다음"
        case .portuguese: return "PRÓXIMO"
        }
    }
    

    
    func levelAndLines(_ level: Int, _ lines: Int) -> String {
        switch currentLanguage {
        case .english: return "Level \(level) • \(lines) Lines"
        case .turkish: return "Seviye \(level) • \(lines) Satır"
        case .spanish: return "Nivel \(level) • \(lines) Líneas"
        case .german: return "Level \(level) • \(lines) Linien"
        case .french: return "Niveau \(level) • \(lines) Lignes"
        case .arabic: return "المستوى \(level) • \(lines) خطوط"
        case .chinese: return "等级 \(level) • \(lines) 行"
        case .japanese: return "レベル \(level) • \(lines) ライン"
        case .korean: return "레벨 \(level) • \(lines) 라인"
        case .portuguese: return "Nível \(level) • \(lines) Linhas"
        }
    }
    
    // MARK: - Calm Mode
    var min: String {
        switch currentLanguage {
        case .english: return "min"
        case .turkish: return "dk"
        case .spanish: return "min"
        case .german: return "Min"
        case .french: return "min"
        case .arabic: return "د"
        case .chinese: return "分钟"
        case .japanese: return "分"
        case .korean: return "분"
        case .portuguese: return "min"
        }
    }
    
    var tapWhenCircleAppears: String {
        switch currentLanguage {
        case .english: return "Tap when the circle appears"
        case .turkish: return "Daire göründüğünde dokun"
        case .spanish: return "Toca cuando aparezca el círculo"
        case .german: return "Tippe, wenn der Kreis erscheint"
        case .french: return "Appuie quand le cercle apparaît"
        case .arabic: return "انقر عند ظهور الدائرة"
        case .chinese: return "当圆圈出现时点击"
        case .japanese: return "円が表示されたらタップ"
        case .korean: return "원이 나타나면 탭하세요"
        case .portuguese: return "Toque quando o círculo aparecer"
        }
    }
    
    func minCompleted(_ minutes: Int) -> String {
        switch currentLanguage {
        case .english: return "\(minutes) min completed"
        case .turkish: return "\(minutes) dk tamamlandı"
        case .spanish: return "\(minutes) min completados"
        case .german: return "\(minutes) Min abgeschlossen"
        case .french: return "\(minutes) min terminées"
        case .arabic: return "اكتمل \(minutes) دقيقة"
        case .chinese: return "已完成 \(minutes) 分钟"
        case .japanese: return "\(minutes)分完了"
        case .korean: return "\(minutes)분 완료"
        case .portuguese: return "\(minutes) min concluídos"
        }
    }
    
    // MARK: - Premium
    var premiumTitle: String {
        switch currentLanguage {
        case .english: return "CalmStack Premium"
        case .turkish: return "CalmStack Premium"
        case .spanish: return "CalmStack Premium"
        case .german: return "CalmStack Premium"
        case .french: return "CalmStack Premium"
        case .arabic: return "CalmStack بريميوم"
        case .chinese: return "CalmStack 高级版"
        case .japanese: return "CalmStack プレミアム"
        case .korean: return "CalmStack 프리미엄"
        case .portuguese: return "CalmStack Premium"
        }
    }
    
    var premiumSubtitle: String {
        switch currentLanguage {
        case .english: return "Unlimited lives, no ads"
        case .turkish: return "Sınırsız can, reklamsız"
        case .spanish: return "Vidas ilimitadas, sin anuncios"
        case .german: return "Unbegrenzte Leben, keine Werbung"
        case .french: return "Vies illimitées, sans publicité"
        case .arabic: return "حياة غير محدودة، بدون إعلانات"
        case .chinese: return "无限生命，无广告"
        case .japanese: return "無制限のライフ、広告なし"
        case .korean: return "무제한 생명, 광고 없음"
        case .portuguese: return "Vidas ilimitadas, sem anúncios"
        }
    }
}

// MARK: - Language Selection View
struct LanguageSelectionView: View {
    @Binding var language: AppLanguage
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        List {
            ForEach(AppLanguage.allCases) { lang in
                Button(action: {
                    language = lang
                    L10n.shared.currentLanguage = lang
                    dismiss()
                }) {
                    HStack {
                        Text(lang.flag)
                            .font(.system(size: 28))
                        
                        Text(lang.displayName)
                            .font(AppTypography.body)
                            .foregroundColor(colorScheme == .dark ? AppColors.textPrimaryDark : AppColors.textPrimary)
                        
                        Spacer()
                        
                        if language == lang {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(ThemeColors.primary)
                                .font(.system(size: 20))
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle(L10n.shared.language)
    }
}
