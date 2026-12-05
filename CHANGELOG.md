# Changelog

本项目遵循 [Semantic Versioning](https://semver.org/) 语义化版本规范。

## [1.1.0] - 2026-12-06

### Added（面向协议 Token 架构升级，100% 向后兼容 1.0.0）
- **SoulCanvasCore**：
  - 抽象 `SoulCanvasSurfaceTokens`（背景/光斑/玻璃表面必要 Token 协议）与 `SoulCanvasSemanticTokens`（文本/边框/语义状态 Token 协议，内置协议默认实现）。
  - 新增核心协议 `SoulCanvasThemeProtocol`（`SoulCanvasPreset` 与 `SoulCanvasThemeSpec` 均直接遵循）。
  - 新增 `SoulCanvasThemeStorage`（默认实现 `UserDefaultsThemeStorage`）与 `SoulCanvasThemeProviding` 协议，解耦主题持久化与提供者逻辑。
  - 新增 `primaryText`、`secondaryText`、`mutedText`、`glassBorder` 语义 Token。
- **SoulCanvasUIKit**：
  - 新增 `SoulCanvasThemeable` 协议（`applyTheme(_:animated:)`），`AmbientCanvasView`、`FrostedGlassView`、`UserProfilePillView`、`GlassCircleButton`、`GlassPillSegmentControl`、`SoulCanvasThemePickerView` 统一遵循并支持直接以 `any SoulCanvasThemeProtocol` 初始化。
  - 新增 `SoulCanvasThemeProtocol` 的 `ui*` 颜色便捷扩展。
- **SoulCanvasSwiftUI**：
  - 新增 `EnvironmentValues.soulCanvasTheme` 与 `.soulCanvasTheme(_:)` 视图修饰符。
  - `SoulCanvasAmbientBackground`、`.soulCanvasGlass(theme:)` 与全部 `swiftUI*` 颜色扩展直接面向 `SoulCanvasThemeProtocol`。

## [1.0.0] - 2026-12-06

### Added
- 初始版本发布：内置三套氛围预设（`oliveMoss` / `lavenderDusk` / `warmSand`）、UIKit 磨砂玻璃组件库、SwiftUI / WidgetKit 渐变修饰符与基础单元测试。
