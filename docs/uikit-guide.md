# UIKit 组件与动态换肤指南

导入 `SoulCanvasUIKit`（或一站式导入 `SoulCanvasTheme`）即可获得全部 UIKit 组件与动效能力。

---

## 1. 组件总览

### 1.1 `AmbientCanvasView`（动态氛围背景）
铺满整个 `UIViewController.view` 底层，自动在 `layoutSubviews` 后启动三层径向光斑呼吸漂移动画（`isUserInteractionEnabled = false`）。

```swift
let backgroundView = AmbientCanvasView(palette: .oliveMoss)
backgroundView.translatesAutoresizingMaskIntoConstraints = false
view.addSubview(backgroundView)
// 约束四边贴齐 view.topAnchor / leadingAnchor / trailingAnchor / bottomAnchor

// 实时平滑换肤（默认 0.35s 动画）
backgroundView.applyPalette(.lavenderDusk, animated: true)
```

### 1.2 `FrostedGlassView`（磨砂玻璃容器）
内部包含 `UIVisualEffectView` + `tintOverlay` + `contentView`，所有子视图请添加到 **`card.contentView`** 中。

```swift
let card = FrostedGlassView(
    palette: .oliveMoss,
    cornerRadius: 24,
    borderAlpha: 0.22,
    blurStyle: .systemUltraThinMaterialDark
)
card.contentView.addSubview(myStack)

// 动态换肤
card.applyPalette(.warmSand)
```

### 1.3 `SoulCanvasThemePickerView`（设置页即插即用主题选择器）
封装三色（或自定义多色）预览圆点与选中态高亮边框，直接嵌入设置页即可：

```swift
let picker = SoulCanvasThemePickerView(
    themes: SoulCanvasThemeManager.shared.availableThemes,
    selectedThemeID: SoulCanvasThemeManager.shared.currentTheme.id,
    palette: SoulCanvasPalette(spec: SoulCanvasThemeManager.shared.currentTheme)
) { selectedSpec in
    SoulCanvasThemeManager.shared.select(theme: selectedSpec)
}

// 主题变化后刷新选中框与玻璃底色
picker.updateSelection(themeID: current.id, palette: currentPalette)
```

### 1.4 导航与操作按钮
- **`GlassCircleButton`**：40×40 圆形磨砂图标按钮（支持按压缩放微动效与 `applyPalette(_:)`），适用于顶部返回、设置、删除等按钮。
- **`WhiteCircleActionButton`**：高对比纯白悬浮圆按钮（自带柔和阴影与按压缩放），适用于右下角主新建 `+` 按钮。
- **`WhiteCTAButton`**：56pt 高全宽纯白主动作按钮（左侧标题 + 右侧 SF Symbol 箭头），支持动态修改 `.title` 与 `.isEnabled`。
- **`UserProfilePillView`**：顶部左侧磨砂用户胶囊（头像首字母圆徽 + 名称），支持 `update(displayName:)` 与 `applyPalette(_:)`。

### 1.5 `GlassPillSegmentControl`（磨砂胶囊分段器）
替代系统灰色 `UISegmentedControl`，选中项呈纯白胶囊并带 0.22s 平滑过渡：

```swift
let filter = GlassPillSegmentControl(titles: ["待提醒", "已过期", "已完成"], palette: .oliveMoss)
filter.onSelectionChanged = { index in
    // 切换列表过滤状态
}
// 动态更新文案（如带计数角标）
filter.setTitles(["待提醒", "已过期(2)", "已完成"])
```

### 1.6 `SoulCanvasMotion`（入场动效与标题排版）
- `SoulCanvasMotion.prepareStaggered(_ views:)`：在 `viewDidLoad` 中将入场模块设为透明并轻微下移 `14pt`。
- `SoulCanvasMotion.revealStaggered(_ views:)`：在 `viewDidAppear` 首次展示时按 45ms 错峰弹性浮现。
- `SoulCanvasMotion.heroAttributedText(_ text:fontSize:)`：生成带 `-1.0` 字距微调与 `1.08` 行高的页面大标题。

---

## 2. 推荐的全应用实时换肤模式

为避免切换主题时重建导航栈，推荐遵循以下 3 步模式：

1. **统一提供当前 `SoulCanvasPalette` 读取入口**（可用内置 `SoulCanvasThemeManager.shared`，或桥接你自己的偏好存储）。
2. **页面初始化时使用当前 Palette**，并监听主题变更通知（如 `.soulCanvasThemeDidChange`）。
3. **收到通知时调用常驻组件的 `applyPalette(_:)`**，动态生成的列表卡片在下次刷新列表时自动使用新 Palette：

```swift
@objc
private func handleThemeChange() {
    let palette = SoulCanvasPalette(spec: SoulCanvasThemeManager.shared.currentTheme)
    backgroundView.applyPalette(palette, animated: true)
    backButton.applyPalette(palette)
    segmentControl.applyPalette(palette)
    reloadCards()
}
```

> 建议同时在根控制器（`RootViewController`）中同步更新 `view.backgroundColor = palette.baseColor`，避免页面 push/pop 转场边缘露出黑色底。
