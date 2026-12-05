# UIKit 组件与 `SoulCanvasThemeable` 指南

导入 `SoulCanvasUIKit`（或一站式 `SoulCanvasTheme`）后，所有支持换肤的组件均遵循 `SoulCanvasThemeable` 协议，并支持直接传入任意 `any SoulCanvasThemeProtocol` 初始化。

---

## 1. 核心协议：`SoulCanvasThemeable`

```swift
@MainActor
public protocol SoulCanvasThemeable: AnyObject {
    func applyTheme(_ theme: any SoulCanvasThemeProtocol, animated: Bool)
}
```

### 面向协议的批量换肤模式
在任意 `UIViewController` 中集中声明 `themeableViews`，主题切换时一行代码完成全页无刷新平滑过渡：

```swift
final class SettingsViewController: UIViewController {
    private let backgroundView = AmbientCanvasView(theme: SoulCanvasThemeManager.shared.currentTheme)
    private let backButton = GlassCircleButton(systemName: "chevron.left", theme: SoulCanvasThemeManager.shared.currentTheme)
    private let card = FrostedGlassView(theme: SoulCanvasThemeManager.shared.currentTheme)

    private var themeableViews: [any SoulCanvasThemeable] {
        [backgroundView, backButton, card]
    }

    @objc
    private func themeDidChange() {
        let theme = SoulCanvasThemeManager.shared.currentTheme
        themeableViews.forEach { $0.applyTheme(theme, animated: true) }
    }
}
```

---

## 2. 内置 UIKit 组件一览

| 组件 | 遵循 `SoulCanvasThemeable` | 核心用途与初始化 |
| :--- | :---: | :--- |
| `AmbientCanvasView` | ✅ | 动态漂浮三光斑背景：`AmbientCanvasView(theme:)` |
| `FrostedGlassView` | ✅ | 磨砂玻璃卡片容器（子视图加到 `.contentView`）：`FrostedGlassView(theme:cornerRadius:borderAlpha:)` |
| `SoulCanvasThemePickerView` | ✅ | 设置页即插即用主题圆点选择卡片：`SoulCanvasThemePickerView(themes:selectedThemeID:theme:onSelect:)` |
| `GlassCircleButton` | ✅ | 40×40 圆形磨砂图标按钮：`GlassCircleButton(systemName:theme:)` |
| `GlassPillSegmentControl` | ✅ | 磨砂胶囊分段器：`GlassPillSegmentControl(titles:theme:)` |
| `UserProfilePillView` | ✅ | 顶部头像首字母 + 名称磨砂胶囊：`UserProfilePillView(theme:avatarOnTrailing:)` |
| `WhiteCTAButton` | — | 56pt 全宽纯白主动作按钮（高对比深墨字）：`WhiteCTAButton(title:systemIconName:)` |
| `WhiteCircleActionButton` | — | 纯白悬浮圆形动作按钮：`WhiteCircleActionButton(systemName:diameter:)` |
| `SoulCanvasMotion` | — | `prepareStaggered` / `revealStaggered` 错峰入场与 `heroAttributedText` 大标题排版 |

> **向后兼容**：v1.0.0 的 `SoulCanvasPalette` 枚举初始化器（如 `init(palette: .oliveMoss)`）与 `applyPalette(_:)` 方法均完整保留。
