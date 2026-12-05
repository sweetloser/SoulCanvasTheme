# SoulCanvasTheme

一套轻量、**零第三方依赖**的 iOS 动态氛围渐变与磨砂玻璃主题 SDK（Swift Package），同时覆盖 **UIKit**、**SwiftUI** 与 **WidgetKit**，面向需要柔和沉浸视觉体验与实时无刷新换肤的个人与团队 App。

---

## 核心特性

- **零依赖 & 轻量拆分**：按需引入 `SoulCanvasCore`、`SoulCanvasUIKit`、`SoulCanvasSwiftUI` 或一站式 `SoulCanvasTheme`，Widget Extension 可仅引入 `SoulCanvasSwiftUI` 避免任何 UIKit 体积与 Extension API 风险。
- **动态有机光斑背景**：`AmbientCanvasView` 通过三层径向渐变光斑 + 平滑呼吸漂移动画营造低饱和静谧氛围，支持 `applyPalette(_:animated:)` 实时平滑过渡换肤，无需重建页面。
- **开箱即用的磨砂玻璃组件库**：提供玻璃卡片、圆形图标按钮、胶囊分段器、高对比纯白 CTA / 悬浮按钮、用户头像胶囊以及可直接嵌入设置页的主题切换卡片 `SoulCanvasThemePickerView`。
- **Swift 6 严格并发安全**：所有配色 Token、主题规范与预设枚举均遵循 `Sendable` / `Codable` / `Equatable`，UI 组件严格标记 `@MainActor`。
- **内置三套精调主题 + 完整自定义扩展**：内置「橄榄苔藓」「薰衣草暮色」「暖沙晨光」，同时支持通过 `SoulCanvasThemeSpec` 自由扩展任意品牌配色。

---

## 环境要求

| 项目 | 最低要求 |
| :--- | :--- |
| iOS | 16.0+ |
| Swift | 6.0+（Swift Tools Version 6.0） |
| Xcode | 16.0+ |
| 第三方依赖 | 无 |

---

## 模块架构

```text
SoulCanvasTheme (Umbrella)
├── SoulCanvasCore       # 纯 Foundation：ColorToken / ThemeSpec / Preset / ThemeManager
├── SoulCanvasUIKit      # UIKit：AmbientCanvasView / FrostedGlassView / 控件 / 动效
└── SoulCanvasSwiftUI    # SwiftUI & WidgetKit：SoulCanvasAmbientBackground / .soulCanvasGlass()
```

| Product | 依赖 | 推荐接入场景 |
| :--- | :--- | :--- |
| `SoulCanvasCore` | Foundation | 共享数据模型层、偏好设置存储、跨进程配置 |
| `SoulCanvasUIKit` | `SoulCanvasCore`, UIKit | 纯 UIKit 项目 |
| `SoulCanvasSwiftUI` | `SoulCanvasCore`, SwiftUI | 纯 SwiftUI 项目、WidgetKit / Live Activity 扩展 |
| `SoulCanvasTheme` | 全部以上模块 | 混合项目或主 App 一站式导入（`@_exported` 导出全部子模块） |

---

## 内置主题速览

| 预设枚举 (`SoulCanvasPreset`) | 中文名称 | 视觉气质 | 主基底色 (`baseColor`) | 预览点色 (`swatchColor`) |
| :--- | :--- | :--- | :--- | :--- |
| `.oliveMoss` | 橄榄苔藓 | 松柏与晨雾的静谧绿意 | `#3A4524` | `#8BA259` |
| `.lavenderDusk` | 薰衣草暮色 | 日落后温柔沉静的微光 | `#392B52` | `#8F72B8` |
| `.warmSand` | 暖沙晨光 | 柔和低饱和的温润大地色 | `#6F6151` | `#C8B7A2` |

> 完整 12 项色彩 Token 与玻璃层透明度规范见 [设计规范与色彩 Token 文档](docs/design-tokens.md)。

---

## 安装方式

### 1. Xcode（Swift Package Manager）
1. 在 Xcode 菜单选择 **File → Add Package Dependencies…**
2. 输入仓库地址：
   ```text
   https://github.com/sweetloser/SoulCanvasTheme.git
   ```
3. Dependency Rule 选择 **Up to Next Major Version**（从 `1.0.0` 起）。
4. 主 App Target 勾选 `SoulCanvasTheme`；若项目包含 Widget Extension，为 Extension Target 仅勾选 `SoulCanvasSwiftUI`。

### 2. `Package.swift`

```swift
dependencies: [
    .package(url: "https://github.com/sweetloser/SoulCanvasTheme.git", from: "1.0.0")
],
targets: [
    .target(
        name: "MyApp",
        dependencies: [
            .product(name: "SoulCanvasTheme", package: "SoulCanvasTheme")
        ]
    )
]
```

### 3. XcodeGen（`project.yml`）

```yaml
packages:
  SoulCanvasTheme:
    url: https://github.com/sweetloser/SoulCanvasTheme.git
    from: 1.0.0

targets:
  MyApp:
    dependencies:
      - package: SoulCanvasTheme
        product: SoulCanvasTheme

  MyWidgetExtension:
    dependencies:
      - package: SoulCanvasTheme
        product: SoulCanvasSwiftUI
```

---

## 快速上手

### UIKit 最小示例（含动态换肤）

```swift
import SoulCanvasTheme
import UIKit

final class DemoViewController: UIViewController {
    private let backgroundView = AmbientCanvasView(palette: .oliveMoss)
    private let card = FrostedGlassView(palette: .oliveMoss, cornerRadius: 24)
    private let ctaButton = WhiteCTAButton(title: "开始体验")

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        backgroundView.frame = view.bounds
        backgroundView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(backgroundView)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(themeDidChange),
            name: .soulCanvasThemeDidChange,
            object: nil
        )
    }

    @objc
    private func themeDidChange() {
        let palette = SoulCanvasPalette(spec: SoulCanvasThemeManager.shared.currentTheme)
        backgroundView.applyPalette(palette, animated: true)
        card.applyPalette(palette)
    }
}
```

### SwiftUI / WidgetKit 最小示例

```swift
import SoulCanvasSwiftUI
import SwiftUI

struct FocusCardView: View {
    let preset: SoulCanvasPreset = .lavenderDusk

    var body: some View {
        ZStack {
            SoulCanvasAmbientBackground(preset: preset)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 8) {
                Text("此刻很轻松")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(preset.spec.swiftUIPositiveAccent)
                Text("把重要的小事温柔交给它")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)
            }
            .padding(20)
            .soulCanvasGlass(preset: preset)
            .padding(22)
        }
    }
}
```

---

## 详细文档导航

- [设计规范与色彩 Token（Design Tokens）](docs/design-tokens.md)：三套内置主题完整 Hex / Alpha 表、语义辅助色与磨砂层级规范
- [UIKit 组件与动态换肤指南](docs/uikit-guide.md)：所有 UIKit 视图组件 API、布局约定、入场动效与无刷新换肤最佳实践
- [SwiftUI 与 WidgetKit 接入指南](docs/swiftui-and-widgetkit.md)：SwiftUI 修饰符、iOS 16/17 小组件背景适配、App Group 跨进程同步主题
- [自定义主题与多 App 扩展指南](docs/custom-themes.md)：编写自定义 `SoulCanvasThemeSpec`、对比度自查清单与对接宿主 App 偏好系统
- [版本变更记录（CHANGELOG）](CHANGELOG.md)

---

## 本地开发与运行测试

SDK 依赖 UIKit / SwiftUI，请在 macOS 上通过 `xcodebuild` 指定 iOS 模拟器运行完整单元测试：

```bash
xcodebuild test \
  -scheme SoulCanvasTheme-Package \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

---

## License

基于 [MIT License](LICENSE) 开源发布。
