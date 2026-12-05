# SoulCanvasTheme

一套基于**面向协议（Protocol-Oriented Programming）**与**最小必要 Token 契约**设计的轻量、**零第三方依赖** iOS 动态氛围渐变与磨砂玻璃主题 SDK（Swift Package），同时支持 **UIKit**、**SwiftUI** 与 **WidgetKit**。

---

## 设计理念：面向协议 + 必要 Token

不同 App 对主题的存储方式（UserDefaults / App Group / iCloud / Keychain）、主题枚举类型以及 UI 框架（UIKit / SwiftUI / WidgetKit）各不相同。因此 `SoulCanvasTheme` 将**主题定义、存储、提供者与可换肤视图**全部抽象为协议：

```text
SoulCanvasCore (纯 Foundation 协议与 Token 契约)
├── SoulCanvasColorToken          # 跨平台 RGBA 原子色值 Token
├── SoulCanvasSurfaceTokens       # 必要背景/光斑/玻璃表面 Token 协议
├── SoulCanvasSemanticTokens      # 语义文字/边框/状态强调色 Token 协议（带默认值）
├── SoulCanvasThemeProtocol       # 核心主题协议（组合 Surface + Semantic + 元信息）
├── SoulCanvasThemeStorage        # 持久化存储协议（默认 UserDefaultsThemeStorage）
└── SoulCanvasThemeProviding      # 主题提供者协议（默认 SoulCanvasThemeManager）

SoulCanvasUIKit (UIKit 适配层)
└── SoulCanvasThemeable           # 可实时换肤视图协议（AmbientCanvasView / FrostedGlassView 等均遵循）

SoulCanvasSwiftUI (SwiftUI & WidgetKit 适配层)
├── @Environment(\.soulCanvasTheme) / .soulCanvasTheme(_:)
└── SoulCanvasAmbientBackground / .soulCanvasGlass(theme:)
```

> 宿主 App 只需让自己的 `struct` 或 `enum` 遵循 `SoulCanvasThemeProtocol`（只需补齐 6 个必要的 `SoulCanvasSurfaceTokens`），即可直接驱动全部 UIKit、SwiftUI 与 WidgetKit 组件，语义 Token 与玻璃边框均有开箱即用的默认实现。

---

## 环境要求

| 项目 | 最低要求 |
| :--- | :--- |
| iOS | 16.0+ |
| Swift | 6.0+（Strict Concurrency / `Sendable`） |
| Xcode | 16.0+ |
| 第三方依赖 | 无 |

---

## 安装方式

### Xcode（Swift Package Manager）
**File → Add Package Dependencies…** 输入仓库地址，选择 `1.1.0` 起：
```text
https://github.com/sweetloser/SoulCanvasTheme.git
```

### `Package.swift`
```swift
dependencies: [
    .package(url: "https://github.com/sweetloser/SoulCanvasTheme.git", from: "1.1.0")
]
```

### XcodeGen（`project.yml`）
```yaml
packages:
  SoulCanvasTheme:
    url: https://github.com/sweetloser/SoulCanvasTheme.git
    from: 1.1.0

targets:
  MyApp:
    dependencies:
      - package: SoulCanvasTheme
        product: SoulCanvasTheme

  MyWidgetExtension:
    dependencies:
      - package: SoulCanvasTheme
        product: SoulCanvasSwiftUI   # 仅含 SwiftUI + Core，零 UIKit 依赖
```

---

## 快速上手

### 1. 用协议定义专属主题（最小必要 Token）

```swift
import SoulCanvasCore

struct OceanMistTheme: SoulCanvasThemeProtocol {
    let id = "oceanMist"
    let displayTitle = "海雾微蓝"
    let baseColor = SoulCanvasColorToken(hex: 0x1E3A4C)
    let deepColor = SoulCanvasColorToken(hex: 0x132633)
    let overlayColor = SoulCanvasColorToken(hex: 0x2B4D63, alpha: 0.40)
    let glassTintColor = SoulCanvasColorToken(hex: 0xFFFFFF, alpha: 0.16)
    let blobColors = [
        SoulCanvasColorToken(hex: 0x5B92AD, alpha: 0.60),
        SoulCanvasColorToken(hex: 0xA8CCD9, alpha: 0.38),
        SoulCanvasColorToken(hex: 0x132633, alpha: 0.75)
    ]
    let swatchColor = SoulCanvasColorToken(hex: 0x5B92AD)
    // primaryText / secondaryText / positiveAccent / destructiveAccent 等语义 Token 自动继承协议默认值
}
```

### 2. UIKit 面向协议批量换肤（`SoulCanvasThemeable`）

```swift
import SoulCanvasTheme
import UIKit

final class DemoViewController: UIViewController {
    private let backgroundView = AmbientCanvasView(theme: SoulCanvasPreset.oliveMoss)
    private let card = FrostedGlassView(theme: SoulCanvasPreset.oliveMoss)
    private let settingsButton = GlassCircleButton(systemName: "gearshape", theme: SoulCanvasPreset.oliveMoss)

    private var themeables: [any SoulCanvasThemeable] {
        [backgroundView, card, settingsButton]
    }

    func switchTheme(to theme: any SoulCanvasThemeProtocol) {
        themeables.forEach { $0.applyTheme(theme, animated: true) }
    }
}
```

### 3. SwiftUI & WidgetKit（直接传协议或 Environment 注入）

```swift
import SoulCanvasSwiftUI
import SwiftUI

struct FocusCardView: View {
    @Environment(\.soulCanvasTheme) private var theme

    var body: some View {
        ZStack {
            SoulCanvasAmbientBackground(theme: theme)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 8) {
                Text("此刻很轻松")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.swiftUIPositiveAccent)
                Text("把重要的小事温柔交给它")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(theme.swiftUIPrimaryText)
            }
            .padding(20)
            .soulCanvasGlass(theme: theme)
            .padding(22)
        }
    }
}
```

---

## 详细文档导航

- [设计规范与 Token 协议体系（Design Tokens）](docs/design-tokens.md)：`SoulCanvasSurfaceTokens` / `SoulCanvasSemanticTokens` 全量协议定义与三套内置预设色表
- [UIKit 组件与 `SoulCanvasThemeable` 指南](docs/uikit-guide.md)：面向协议的组件 API、批量换肤模式与入场动效
- [SwiftUI 与 WidgetKit 接入指南](docs/swiftui-and-widgetkit.md)：`@Environment(\.soulCanvasTheme)`、iOS 16/17 小组件背景适配与 App Group 跨进程同步
- [自定义主题与存储协议扩展指南](docs/custom-themes.md)：自定义 `SoulCanvasThemeProtocol`、`SoulCanvasThemeStorage`（iCloud / Keychain / App Group / 内存 Mock）与对比度自查清单
- [版本变更记录（CHANGELOG）](CHANGELOG.md)

---

## 运行测试

```bash
xcodebuild test \
  -scheme SoulCanvasTheme-Package \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## License

基于 [MIT License](LICENSE) 开源发布。
