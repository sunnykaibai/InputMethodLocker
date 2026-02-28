import Carbon
import Foundation

/// 管理输入法的获取、切换和锁定逻辑
final class InputMethodManager {
    
    struct InputSource: Equatable, Hashable {
        let identifier: String
        let localizedName: String
        
        static func == (lhs: InputSource, rhs: InputSource) -> Bool {
            return lhs.identifier == rhs.identifier
        }
        
        func hash(into hasher: inout Hasher) {
            hasher.combine(identifier)
        }
    }
    
    private var isLocked = false
    private var lockedInputSource: InputSource?
    private var notificationObserver: NSObjectProtocol?
    
    var onInputSourceChanged: ((InputSource) -> Void)?
    var onLockStateChanged: ((Bool) -> Void)?
    
    // MARK: - 获取所有可用输入法
    
    func availableInputSources() -> [InputSource] {
        let conditions = [
            kTISPropertyInputSourceCategory!: kTISCategoryKeyboardInputSource!,
            kTISPropertyInputSourceIsEnabled!: true,
            kTISPropertyInputSourceIsSelectCapable!: true,
        ] as CFDictionary
        
        guard let sourceList = TISCreateInputSourceList(conditions, false)?.takeRetainedValue() as? [TISInputSource] else {
            return []
        }
        
        return sourceList.compactMap { source in
            guard let identifierRef = TISGetInputSourceProperty(source, kTISPropertyInputSourceID),
                  let nameRef = TISGetInputSourceProperty(source, kTISPropertyLocalizedName) else {
                return nil
            }
            let identifier = Unmanaged<CFString>.fromOpaque(identifierRef).takeUnretainedValue() as String
            let name = Unmanaged<CFString>.fromOpaque(nameRef).takeUnretainedValue() as String
            return InputSource(identifier: identifier, localizedName: name)
        }
    }
    
    // MARK: - 获取当前输入法
    
    func currentInputSource() -> InputSource? {
        guard let source = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue() else {
            return nil
        }
        guard let identifierRef = TISGetInputSourceProperty(source, kTISPropertyInputSourceID),
              let nameRef = TISGetInputSourceProperty(source, kTISPropertyLocalizedName) else {
            return nil
        }
        let identifier = Unmanaged<CFString>.fromOpaque(identifierRef).takeUnretainedValue() as String
        let name = Unmanaged<CFString>.fromOpaque(nameRef).takeUnretainedValue() as String
        return InputSource(identifier: identifier, localizedName: name)
    }
    
    // MARK: - 切换到指定输入法
    
    @discardableResult
    func switchTo(_ inputSource: InputSource) -> Bool {
        let conditions = [
            kTISPropertyInputSourceID!: inputSource.identifier
        ] as CFDictionary
        
        guard let sourceList = TISCreateInputSourceList(conditions, false)?.takeRetainedValue() as? [TISInputSource],
              let targetSource = sourceList.first else {
            return false
        }
        
        let status = TISSelectInputSource(targetSource)
        return status == noErr
    }
    
    // MARK: - 锁定/解锁
    
    func lock(to inputSource: InputSource) {
        lockedInputSource = inputSource
        isLocked = true
        switchTo(inputSource)
        startMonitoring()
        onLockStateChanged?(true)
        
        UserDefaults.standard.set(inputSource.identifier, forKey: "lockedInputSourceID")
        UserDefaults.standard.set(inputSource.localizedName, forKey: "lockedInputSourceName")
        UserDefaults.standard.set(true, forKey: "isLocked")
    }
    
    func unlock() {
        isLocked = false
        lockedInputSource = nil
        stopMonitoring()
        onLockStateChanged?(false)
        
        UserDefaults.standard.set(false, forKey: "isLocked")
        UserDefaults.standard.removeObject(forKey: "lockedInputSourceID")
        UserDefaults.standard.removeObject(forKey: "lockedInputSourceName")
    }
    
    func isCurrentlyLocked() -> Bool {
        return isLocked
    }
    
    func getLockedInputSource() -> InputSource? {
        return lockedInputSource
    }
    
    // MARK: - 恢复上次的锁定状态
    
    func restorePreviousLockState() {
        guard UserDefaults.standard.bool(forKey: "isLocked"),
              let savedIdentifier = UserDefaults.standard.string(forKey: "lockedInputSourceID"),
              let savedName = UserDefaults.standard.string(forKey: "lockedInputSourceName") else {
            return
        }
        let savedSource = InputSource(identifier: savedIdentifier, localizedName: savedName)
        lock(to: savedSource)
    }
    
    // MARK: - 监听输入法切换
    
    private func startMonitoring() {
        stopMonitoring()
        
        notificationObserver = DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleInputSourceChange()
        }
    }
    
    private func stopMonitoring() {
        if let observer = notificationObserver {
            DistributedNotificationCenter.default().removeObserver(observer)
            notificationObserver = nil
        }
    }
    
    private func handleInputSourceChange() {
        guard isLocked, let lockedSource = lockedInputSource else { return }
        
        guard let currentSource = currentInputSource() else { return }
        
        if currentSource != lockedSource {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
                self?.switchTo(lockedSource)
            }
        }
        
        onInputSourceChanged?(currentSource)
    }
    
    deinit {
        stopMonitoring()
    }
}
