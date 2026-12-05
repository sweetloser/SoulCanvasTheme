import Foundation

/// Platform-agnostic RGBA color token represented by 24-bit RGB hex and alpha.
public struct SoulCanvasColorToken: Codable, Equatable, Hashable, Sendable {
    public let hex: UInt32
    public let alpha: Double

    public init(hex: UInt32, alpha: Double = 1.0) {
        self.hex = hex & 0xFFFFFF
        self.alpha = min(1.0, max(0.0, alpha))
    }

    public var red: Double { Double((hex >> 16) & 0xFF) / 255.0 }
    public var green: Double { Double((hex >> 8) & 0xFF) / 255.0 }
    public var blue: Double { Double(hex & 0xFF) / 255.0 }

    public func withAlpha(_ newAlpha: Double) -> SoulCanvasColorToken {
        SoulCanvasColorToken(hex: hex, alpha: newAlpha)
    }
}

/// Complete specification of a Soul Canvas ambient glass theme.
/// Host apps can use built-in presets or construct custom themes with this struct.
public struct SoulCanvasThemeSpec: Codable, Equatable, Hashable, Identifiable, Sendable {
    public let id: String
    public let displayTitle: String
    public let subtitle: String

    public let baseColor: SoulCanvasColorToken
    public let deepColor: SoulCanvasColorToken
    public let overlayColor: SoulCanvasColorToken
    public let glassTintColor: SoulCanvasColorToken
    public let blobColors: [SoulCanvasColorToken]
    public let swatchColor: SoulCanvasColorToken

    public let positiveAccent: SoulCanvasColorToken
    public let destructiveAccent: SoulCanvasColorToken
    public let controlTint: SoulCanvasColorToken
    public let darkInk: SoulCanvasColorToken

    public init(
        id: String,
        displayTitle: String,
        subtitle: String = "",
        baseColor: SoulCanvasColorToken,
        deepColor: SoulCanvasColorToken,
        overlayColor: SoulCanvasColorToken,
        glassTintColor: SoulCanvasColorToken,
        blobColors: [SoulCanvasColorToken],
        swatchColor: SoulCanvasColorToken,
        positiveAccent: SoulCanvasColorToken = Self.defaultPositiveAccent,
        destructiveAccent: SoulCanvasColorToken = Self.defaultDestructiveAccent,
        controlTint: SoulCanvasColorToken = Self.defaultControlTint,
        darkInk: SoulCanvasColorToken = Self.defaultDarkInk
    ) {
        self.id = id
        self.displayTitle = displayTitle
        self.subtitle = subtitle
        self.baseColor = baseColor
        self.deepColor = deepColor
        self.overlayColor = overlayColor
        self.glassTintColor = glassTintColor
        self.blobColors = blobColors
        self.swatchColor = swatchColor
        self.positiveAccent = positiveAccent
        self.destructiveAccent = destructiveAccent
        self.controlTint = controlTint
        self.darkInk = darkInk
    }

    public static let defaultPositiveAccent = SoulCanvasColorToken(hex: 0xCBD89E)
    public static let defaultDestructiveAccent = SoulCanvasColorToken(hex: 0xF5B5B6)
    public static let defaultControlTint = SoulCanvasColorToken(hex: 0xC5B9AA)
    public static let defaultDarkInk = SoulCanvasColorToken(hex: 0x262626)

    public static let oliveMoss = SoulCanvasThemeSpec(
        id: SoulCanvasPreset.oliveMoss.rawValue,
        displayTitle: "橄榄苔藓",
        subtitle: "松柏与晨雾的静谧绿意",
        baseColor: SoulCanvasColorToken(hex: 0x3A4524),
        deepColor: SoulCanvasColorToken(hex: 0x263117),
        overlayColor: SoulCanvasColorToken(hex: 0x4C5930, alpha: 0.42),
        glassTintColor: SoulCanvasColorToken(hex: 0xFFFFFF, alpha: 0.18),
        blobColors: [
            SoulCanvasColorToken(hex: 0x8BA259, alpha: 0.65),
            SoulCanvasColorToken(hex: 0xC9D89C, alpha: 0.42),
            SoulCanvasColorToken(hex: 0x263117, alpha: 0.75)
        ],
        swatchColor: SoulCanvasColorToken(hex: 0x8BA259)
    )

    public static let lavenderDusk = SoulCanvasThemeSpec(
        id: SoulCanvasPreset.lavenderDusk.rawValue,
        displayTitle: "薰衣草暮色",
        subtitle: "日落后温柔沉静的微光",
        baseColor: SoulCanvasColorToken(hex: 0x392B52),
        deepColor: SoulCanvasColorToken(hex: 0x291D3D),
        overlayColor: SoulCanvasColorToken(hex: 0x4A3968, alpha: 0.42),
        glassTintColor: SoulCanvasColorToken(hex: 0x4A3968, alpha: 0.28),
        blobColors: [
            SoulCanvasColorToken(hex: 0x8F72B8, alpha: 0.60),
            SoulCanvasColorToken(hex: 0xD2A6C7, alpha: 0.40),
            SoulCanvasColorToken(hex: 0x291D3D, alpha: 0.75)
        ],
        swatchColor: SoulCanvasColorToken(hex: 0x8F72B8)
    )

    public static let warmSand = SoulCanvasThemeSpec(
        id: SoulCanvasPreset.warmSand.rawValue,
        displayTitle: "暖沙晨光",
        subtitle: "柔和低饱和的温润大地色",
        baseColor: SoulCanvasColorToken(hex: 0x6F6151),
        deepColor: SoulCanvasColorToken(hex: 0x5A4C3E),
        overlayColor: SoulCanvasColorToken(hex: 0x7F7160, alpha: 0.40),
        glassTintColor: SoulCanvasColorToken(hex: 0x7F7160, alpha: 0.24),
        blobColors: [
            SoulCanvasColorToken(hex: 0xC8B7A2, alpha: 0.62),
            SoulCanvasColorToken(hex: 0xE2D3BE, alpha: 0.42),
            SoulCanvasColorToken(hex: 0x5A4C3E, alpha: 0.75)
        ],
        swatchColor: SoulCanvasColorToken(hex: 0xC8B7A2)
    )

    public static let builtInPresets: [SoulCanvasThemeSpec] = [
        .oliveMoss,
        .lavenderDusk,
        .warmSand
    ]
}

/// Built-in preset identifiers suitable for Codable persistence across host apps and extensions.
public enum SoulCanvasPreset: String, Codable, CaseIterable, Sendable {
    case oliveMoss
    case lavenderDusk
    case warmSand

    public var spec: SoulCanvasThemeSpec {
        switch self {
        case .oliveMoss:
            return .oliveMoss
        case .lavenderDusk:
            return .lavenderDusk
        case .warmSand:
            return .warmSand
        }
    }

    public var displayTitle: String { spec.displayTitle }
    public var subtitle: String { spec.subtitle }
}

public extension Notification.Name {
    static let soulCanvasThemeDidChange = Notification.Name("SoulCanvasTheme.themeDidChange")
}

/// Optional drop-in theme manager for apps that want turnkey theme registration, persistence, and broadcasting.
@MainActor
public final class SoulCanvasThemeManager {
    public static let shared = SoulCanvasThemeManager()

    private let userDefaults: UserDefaults
    private let storageKey: String

    public private(set) var availableThemes: [SoulCanvasThemeSpec]
    public private(set) var currentTheme: SoulCanvasThemeSpec

    public init(
        themes: [SoulCanvasThemeSpec] = SoulCanvasThemeSpec.builtInPresets,
        defaultTheme: SoulCanvasThemeSpec = .oliveMoss,
        userDefaults: UserDefaults = .standard,
        storageKey: String = "com.soulcanvas.theme.selectedThemeID"
    ) {
        self.availableThemes = themes.isEmpty ? [defaultTheme] : themes
        self.userDefaults = userDefaults
        self.storageKey = storageKey

        if let savedID = userDefaults.string(forKey: storageKey),
           let matched = self.availableThemes.first(where: { $0.id == savedID }) {
            self.currentTheme = matched
        } else {
            self.currentTheme = defaultTheme
        }
    }

    public func registerTheme(_ theme: SoulCanvasThemeSpec) {
        if let index = availableThemes.firstIndex(where: { $0.id == theme.id }) {
            availableThemes[index] = theme
        } else {
            availableThemes.append(theme)
        }
    }

    public func select(preset: SoulCanvasPreset) {
        select(themeID: preset.rawValue)
    }

    public func select(themeID: String) {
        guard let matched = availableThemes.first(where: { $0.id == themeID }),
              matched != currentTheme else {
            return
        }
        currentTheme = matched
        userDefaults.set(matched.id, forKey: storageKey)
        NotificationCenter.default.post(name: .soulCanvasThemeDidChange, object: matched)
    }

    public func select(theme: SoulCanvasThemeSpec) {
        registerTheme(theme)
        select(themeID: theme.id)
    }
}
