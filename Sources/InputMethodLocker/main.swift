import AppKit

// 设置为 accessory 模式：不在 Dock 显示图标，仅在菜单栏显示
let app = NSApplication.shared
app.setActivationPolicy(.accessory)

let delegate = AppDelegate()
app.delegate = delegate

app.run()
