# 🔒 InputMethodLocker

[中文](#中文) | [English](#english)

---

<a name="中文"></a>

## 中文

**一个轻量级的 macOS 菜单栏工具，帮助你锁定输入法，防止系统自动切换。**

你是否经常遇到这样的问题：在不同软件之间切换或者过了一段时间，Mac OS 偷偷把你的输入法切成系统自带输入法。InputMethodLocker 可以帮你彻底解决这个烦恼。

![macOS](https://img.shields.io/badge/macOS-12.0%2B-blue?logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-5.9-orange?logo=swift&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

### ✨ 功能特性

- 🔒 **一键锁定输入法** — 选择一个输入法后锁定，系统无法自动切换
- 🔓 **随时解锁** — 需要切换时一键解锁，恢复自由切换
- 💾 **状态持久化** — 重启应用后自动恢复上次的锁定设置
- 🖥️ **菜单栏常驻** — 不占用 Dock 栏，仅在菜单栏显示小图标
- 🌐 **中英文双语** — 自动跟随系统语言，也可手动切换
- ⚡ **极致轻量** — 纯 Swift 原生实现，无任何第三方依赖，内存占用极低

### 📋 系统要求

- **macOS 12.0 (Monterey)** 或更高版本
- **Xcode Command Line Tools**（用于编译）

### 🚀 安装与使用

#### 方式一：从源码编译（推荐）

**1. 安装 Xcode Command Line Tools（如果尚未安装）**

```bash
xcode-select --install
```

**2. 克隆仓库**

```bash
git clone https://github.com/YOUR_USERNAME/InputMethodLocker.git
cd InputMethodLocker
```

**3. 编译**

```bash
swift build -c release
```

**4. 运行**

```bash
.build/release/InputMethodLocker
```

#### 方式二：一键安装

```bash
git clone https://github.com/YOUR_USERNAME/InputMethodLocker.git
cd InputMethodLocker
swift build -c release
cp .build/release/InputMethodLocker /usr/local/bin/InputMethodLocker
```

之后可以在终端直接输入 `InputMethodLocker` 启动。

### 📖 使用方法

1. 启动后，菜单栏会出现一个 ⌨️ **键盘图标**
2. 点击图标，在下拉菜单中**选择你想锁定的输入法**（如 "ABC"、"简体拼音" 等）
3. 锁定后，图标变为 🔒，此时**系统无论如何都无法自动切换输入法**
4. 需要切换时，点击菜单中的「🔓 解除锁定」即可恢复自由切换
5. 通过菜单中的「🌐 语言 / Language」子菜单可以切换界面语言

### 🏗️ 项目结构

```
InputMethodLocker/
├── Package.swift                              # Swift Package Manager 配置
├── Sources/
│   └── InputMethodLocker/
│       ├── main.swift                         # 应用入口
│       ├── AppDelegate.swift                  # 菜单栏 UI 和交互逻辑
│       ├── InputMethodManager.swift           # 输入法管理核心逻辑
│       └── Localization.swift                 # 中英文双语支持
├── LICENSE
└── README.md
```

### 🔧 技术实现

- 使用 **Carbon 框架** 的 `TISCopyCurrentKeyboardInputSource` / `TISSelectInputSource` API 获取和切换输入法
- 通过 **DistributedNotificationCenter** 监听系统级输入法切换事件 (`kTISNotifySelectedKeyboardInputSourceChanged`)
- 当检测到输入法被切换且处于锁定状态时，**立即自动切换回锁定的输入法**
- 使用 **UserDefaults** 持久化锁定状态和语言偏好，重启后自动恢复

### 🤝 开机自启动（可选）

如果希望开机自动启动 InputMethodLocker：

1. 打开 **系统设置 → 通用 → 登录项**
2. 点击 **+** 号，找到 `.build/release/InputMethodLocker`（或 `/usr/local/bin/InputMethodLocker`）添加即可

---

<a name="english"></a>

## English

**A lightweight macOS menu bar utility that locks your input method, preventing the system from switching it automatically.**

Tired of your macOS randomly switches your input method? InputMethodLocker solves this problem once and for all.

![macOS](https://img.shields.io/badge/macOS-12.0%2B-blue?logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-5.9-orange?logo=swift&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

### ✨ Features

- 🔒 **One-click lock** — Select an input method and lock it; the system can no longer switch it
- 🔓 **Instant unlock** — Unlock anytime to restore free switching
- 💾 **Persistent state** — Automatically restores your last lock setting after restart
- 🖥️ **Menu bar app** — Lives in the menu bar only, no Dock icon
- 🌐 **Bilingual UI** — Auto-detects system language (Chinese/English), with manual override
- ⚡ **Ultra lightweight** — Pure Swift, zero third-party dependencies, minimal memory usage

### 📋 Requirements

- **macOS 12.0 (Monterey)** or later
- **Xcode Command Line Tools** (for building)

### 🚀 Installation

#### Option 1: Build from source (recommended)

**1. Install Xcode Command Line Tools (if not already installed)**

```bash
xcode-select --install
```

**2. Clone the repository**

```bash
git clone https://github.com/YOUR_USERNAME/InputMethodLocker.git
cd InputMethodLocker
```

**3. Build**

```bash
swift build -c release
```

**4. Run**

```bash
.build/release/InputMethodLocker
```

#### Option 2: Quick install

```bash
git clone https://github.com/YOUR_USERNAME/InputMethodLocker.git
cd InputMethodLocker
swift build -c release
cp .build/release/InputMethodLocker /usr/local/bin/InputMethodLocker
```

Then simply type `InputMethodLocker` in your terminal to launch.

### 📖 Usage

1. After launching, a ⌨️ **keyboard icon** appears in the menu bar
2. Click the icon and **select the input method you want to lock** (e.g., "ABC", "Pinyin", etc.)
3. Once locked, the icon changes to 🔒 — **the system can no longer auto-switch your input method**
4. To switch again, click "🔓 Unlock" in the menu
5. Use the "🌐 Language / 语言" submenu to switch the UI language

### 🏗️ Project Structure

```
InputMethodLocker/
├── Package.swift                              # Swift Package Manager config
├── Sources/
│   └── InputMethodLocker/
│       ├── main.swift                         # App entry point
│       ├── AppDelegate.swift                  # Menu bar UI and interactions
│       ├── InputMethodManager.swift           # Input method management core
│       └── Localization.swift                 # Chinese/English bilingual support
├── LICENSE
└── README.md
```

### 🔧 How It Works

- Uses the **Carbon framework**'s `TISCopyCurrentKeyboardInputSource` / `TISSelectInputSource` APIs to get and set input methods
- Monitors system-level input method change events via **DistributedNotificationCenter** (`kTISNotifySelectedKeyboardInputSourceChanged`)
- When a switch is detected while locked, **immediately switches back** to the locked input method
- Uses **UserDefaults** to persist lock state and language preference across restarts

### 🤝 Launch at Login (optional)

To auto-start InputMethodLocker on login:

1. Open **System Settings → General → Login Items**
2. Click **+** and add `.build/release/InputMethodLocker` (or `/usr/local/bin/InputMethodLocker`)

---

## 📄 License

[MIT License](LICENSE)

## 🙏 Contributing

Issues and Pull Requests are welcome! If this tool helped you, please give it a ⭐ Star :)
