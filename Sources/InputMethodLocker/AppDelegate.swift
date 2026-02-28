import AppKit
import Carbon

class AppDelegate: NSObject, NSApplicationDelegate {
    
    private var statusItem: NSStatusItem!
    private let inputMethodManager = InputMethodManager()
    private let localization = Localization.shared
    private var flashTimer: DispatchWorkItem?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusBar()
        inputMethodManager.restorePreviousLockState()
        updateStatusBarIcon()
    }
    
    // MARK: - 状态栏设置
    
    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: "InputMethodLocker")
            button.image?.size = NSSize(width: 18, height: 18)
        }
        
        rebuildMenu()
    }
    
    private func rebuildMenu() {
        let menu = NSMenu()
        
        // 标题
        let titleItem = NSMenuItem(title: localization.appTitle, action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)
        menu.addItem(NSMenuItem.separator())
        
        // 锁定状态
        let isLocked = inputMethodManager.isCurrentlyLocked()
        let lockedSource = inputMethodManager.getLockedInputSource()
        
        if isLocked, let source = lockedSource {
            let lockStatusItem = NSMenuItem(title: localization.lockedStatus(source.localizedName), action: nil, keyEquivalent: "")
            lockStatusItem.isEnabled = false
            menu.addItem(lockStatusItem)
            
            let unlockItem = NSMenuItem(title: localization.unlockAction, action: #selector(unlockInputMethod), keyEquivalent: "u")
            unlockItem.target = self
            menu.addItem(unlockItem)
        } else {
            let lockStatusItem = NSMenuItem(title: localization.unlockedStatus, action: nil, keyEquivalent: "")
            lockStatusItem.isEnabled = false
            menu.addItem(lockStatusItem)
        }
        
        menu.addItem(NSMenuItem.separator())
        
        // 输入法列表
        let headerItem = NSMenuItem(title: localization.selectAndLockHeader, action: nil, keyEquivalent: "")
        headerItem.isEnabled = false
        menu.addItem(headerItem)
        
        let availableSources = inputMethodManager.availableInputSources()
        for source in availableSources {
            let menuItem = NSMenuItem(
                title: source.localizedName,
                action: #selector(lockToInputMethod(_:)),
                keyEquivalent: ""
            )
            menuItem.target = self
            menuItem.representedObject = source
            
            if isLocked, let locked = lockedSource, locked == source {
                menuItem.state = .on
            }
            
            menu.addItem(menuItem)
        }
        
        menu.addItem(NSMenuItem.separator())
        
        // 语言切换子菜单
        let languageMenu = NSMenu()
        for language in AppLanguage.allCases {
            let languageItem = NSMenuItem(
                title: language.displayName,
                action: #selector(switchLanguage(_:)),
                keyEquivalent: ""
            )
            languageItem.target = self
            languageItem.representedObject = language
            if language == localization.currentLanguage {
                languageItem.state = .on
            }
            languageMenu.addItem(languageItem)
        }
        
        let languageMenuItem = NSMenuItem(title: localization.languageMenuHeader, action: nil, keyEquivalent: "")
        languageMenuItem.submenu = languageMenu
        menu.addItem(languageMenuItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // 退出
        let quitItem = NSMenuItem(title: localization.quit, action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        
        self.statusItem.menu = menu
    }
    
    // MARK: - 菜单操作
    
    @objc private func lockToInputMethod(_ sender: NSMenuItem) {
        guard let source = sender.representedObject as? InputMethodManager.InputSource else { return }
        inputMethodManager.lock(to: source)
        updateStatusBarIcon()
        rebuildMenu()
        showStatusBarTip(localization.lockedTip(source.localizedName))
    }
    
    @objc private func unlockInputMethod() {
        inputMethodManager.unlock()
        updateStatusBarIcon()
        rebuildMenu()
        showStatusBarTip(localization.unlockedTip)
    }
    
    @objc private func switchLanguage(_ sender: NSMenuItem) {
        guard let language = sender.representedObject as? AppLanguage else { return }
        localization.setLanguage(language)
        rebuildMenu()
        showStatusBarTip(localization.languageSwitchedTip(language))
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
    
    // MARK: - UI 更新
    
    private func updateStatusBarIcon() {
        guard let button = statusItem.button else { return }
        
        let isLocked = inputMethodManager.isCurrentlyLocked()
        let symbolName = isLocked ? "lock.fill" : "keyboard"
        
        if let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: "InputMethodLocker") {
            image.size = NSSize(width: 16, height: 16)
            image.isTemplate = true
            button.image = image
        }
    }
    
    // MARK: - 状态栏提示
    
    private func showStatusBarTip(_ message: String) {
        guard let button = statusItem.button else { return }
        
        flashTimer?.cancel()
        
        let originalTitle = button.title
        button.title = " \(message)"
        
        let workItem = DispatchWorkItem { [weak self] in
            button.title = originalTitle
            self?.updateStatusBarIcon()
        }
        flashTimer = workItem
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: workItem)
    }
}
