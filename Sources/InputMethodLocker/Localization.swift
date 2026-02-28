import Foundation

/// 应用内双语支持（中文 / English）
/// 根据系统语言自动选择，也支持用户手动切换
enum AppLanguage: String, CaseIterable {
    case chinese = "zh"
    case english = "en"
    
    var displayName: String {
        switch self {
        case .chinese: return "中文"
        case .english: return "English"
        }
    }
}

final class Localization {
    
    static let shared = Localization()
    
    private(set) var currentLanguage: AppLanguage
    
    private static let languageKey = "appLanguage"
    
    private init() {
        if let savedLanguage = UserDefaults.standard.string(forKey: Localization.languageKey),
           let language = AppLanguage(rawValue: savedLanguage) {
            currentLanguage = language
        } else {
            // 根据系统语言自动检测
            let preferredLanguage = Locale.preferredLanguages.first ?? "en"
            currentLanguage = preferredLanguage.hasPrefix("zh") ? .chinese : .english
        }
    }
    
    func setLanguage(_ language: AppLanguage) {
        currentLanguage = language
        UserDefaults.standard.set(language.rawValue, forKey: Localization.languageKey)
    }
    
    // MARK: - 菜单文字
    
    var appTitle: String {
        currentLanguage == .chinese ? "🔤 输入法锁定工具" : "🔤 Input Method Locker"
    }
    
    func lockedStatus(_ inputMethodName: String) -> String {
        currentLanguage == .chinese ? "✅ 已锁定: \(inputMethodName)" : "✅ Locked: \(inputMethodName)"
    }
    
    var unlockedStatus: String {
        currentLanguage == .chinese ? "🔓 未锁定" : "🔓 Unlocked"
    }
    
    var unlockAction: String {
        currentLanguage == .chinese ? "🔓 解除锁定" : "🔓 Unlock"
    }
    
    var selectAndLockHeader: String {
        currentLanguage == .chinese ? "选择并锁定输入法:" : "Select & Lock Input Method:"
    }
    
    var languageMenuHeader: String {
        currentLanguage == .chinese ? "🌐 语言 / Language" : "🌐 Language / 语言"
    }
    
    var quit: String {
        currentLanguage == .chinese ? "退出" : "Quit"
    }
    
    // MARK: - 提示文字
    
    func lockedTip(_ inputMethodName: String) -> String {
        currentLanguage == .chinese ? "已锁定为: \(inputMethodName)" : "Locked: \(inputMethodName)"
    }
    
    var unlockedTip: String {
        currentLanguage == .chinese ? "已解锁" : "Unlocked"
    }
    
    func languageSwitchedTip(_ language: AppLanguage) -> String {
        language == .chinese ? "已切换为中文" : "Switched to English"
    }
}
