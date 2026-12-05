# Changelog

本项目遵循 [Semantic Versioning](https://semver.org/) 语义化版本规范。

## [1.0.0] - 2026-12-06

### Added
- **SoulCanvasCore**：
  - `SoulCanvasColorToken`：跨平台 24 位 RGB + Alpha 颜色 Token（`Codable`, `Equatable`, `Hashable`, `Sendable`）。
  - `SoulCanvasThemeSpec`：完整主题规范模型，支持内置预设与自定义扩展。
  - `SoulCanvasPreset`：三套内置氛围主题（`oliveMoss` 橄榄苔藓、`lavenderDusk` 薰衣草暮色、`warmSand` 暖沙晨光）。
  - `SoulCanvasThemeManager`：内置持久化（`UserDefaults`）与 `.soulCanvasThemeDidChange` 广播能力。
- **SoulCanvasUIKit**：
  - `SoulCanvasPalette` 及其 `UIColor(hex:alpha:)` 扩展。
  - `AmbientCanvasView`：三层径向光斑漂浮背景，支持 `applyPalette(_:animated:)` 实时平滑切换。
  - `FrostedGlassView`、`UserProfilePillView`、`GlassCircleButton`、`GlassPillSegmentControl`、`WhiteCircleActionButton`、`WhiteCTAButton`、`SoulCanvasThemePickerView`。
  - `SoulCanvasMotion`：错峰弹性入场动画与大标题排版辅助方法。
- **SoulCanvasSwiftUI**：
  - `SoulCanvasAmbientBackground`：SwiftUI 与 WidgetKit 通用渐变与径向微光背景。
  - `SoulCanvasGlassModifier` 与 `.soulCanvasGlass(...)` 视图修饰符。
- **SoulCanvasTheme**：一站式伞形模块与 5 项核心单元测试（零警告通过）。
- 完整文档体系（设计规范、UIKit 指南、SwiftUI / WidgetKit 指南、自定义主题扩展指南）。
