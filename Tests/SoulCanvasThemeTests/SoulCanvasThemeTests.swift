import SoulCanvasCore
import SoulCanvasSwiftUI
import SoulCanvasUIKit
import SwiftUI
import UIKit
import XCTest

/// Example host-app custom theme conforming directly to `SoulCanvasThemeProtocol`
/// while relying on default semantic tokens from protocol extension.
private struct OceanMistTheme: SoulCanvasThemeProtocol {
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
}

@MainActor
private final class InMemoryThemeStorage: SoulCanvasThemeStorage {
    var savedThemeID: String?

    func loadSelectedThemeID() -> String? {
        savedThemeID
    }

    func saveSelectedThemeID(_ themeID: String) {
        savedThemeID = themeID
    }
}

final class SoulCanvasThemeTests: XCTestCase {
    func testColorTokenRGBComponentsAndAlphaClamping() {
        let token = SoulCanvasColorToken(hex: 0x3A4524, alpha: 1.5)
        XCTAssertEqual(token.red, 0x3A / 255.0, accuracy: 0.0001)
        XCTAssertEqual(token.green, 0x45 / 255.0, accuracy: 0.0001)
        XCTAssertEqual(token.blue, 0x24 / 255.0, accuracy: 0.0001)
        XCTAssertEqual(token.alpha, 1.0, accuracy: 0.0001)

        let faded = token.withAlpha(-0.2)
        XCTAssertEqual(faded.alpha, 0.0, accuracy: 0.0001)
    }

    func testBuiltInPresetsConformDirectlyToThemeProtocol() {
        XCTAssertEqual(SoulCanvasPreset.allCases.count, 3)
        for preset in SoulCanvasPreset.allCases {
            let asProtocol: any SoulCanvasThemeProtocol = preset
            XCTAssertEqual(asProtocol.id, preset.rawValue)
            XCTAssertFalse(asProtocol.displayTitle.isEmpty)
            XCTAssertEqual(asProtocol.blobColors.count, 3)
            XCTAssertEqual(asProtocol.primaryText, SoulCanvasThemeSpec.defaultPrimaryText)
            XCTAssertEqual(asProtocol.themeSpec, preset.spec)
        }
    }

    func testCustomProtocolConformerUsesDefaultSemanticTokens() {
        let ocean = OceanMistTheme()
        XCTAssertEqual(ocean.subtitle, "")
        XCTAssertEqual(ocean.primaryText, SoulCanvasThemeSpec.defaultPrimaryText)
        XCTAssertEqual(ocean.secondaryText, SoulCanvasThemeSpec.defaultSecondaryText)
        XCTAssertEqual(ocean.positiveAccent, SoulCanvasThemeSpec.defaultPositiveAccent)
        XCTAssertEqual(ocean.destructiveAccent, SoulCanvasThemeSpec.defaultDestructiveAccent)
        XCTAssertEqual(ocean.themeSpec.id, "oceanMist")
        XCTAssertEqual(SoulCanvasPalette(theme: ocean), .custom(ocean.themeSpec))
    }

    @MainActor
    func testThemeManagerSupportsInjectableProtocolStorage() {
        let storage = InMemoryThemeStorage()
        let ocean = OceanMistTheme()

        let manager = SoulCanvasThemeManager(
            themes: [SoulCanvasPreset.oliveMoss, SoulCanvasPreset.lavenderDusk, ocean],
            defaultTheme: SoulCanvasPreset.oliveMoss,
            storage: storage
        )
        XCTAssertEqual(manager.currentTheme, .oliveMoss)

        manager.select(theme: ocean)
        XCTAssertEqual(manager.currentTheme.id, "oceanMist")
        XCTAssertEqual(storage.savedThemeID, "oceanMist")

        let restored = SoulCanvasThemeManager(
            themes: [SoulCanvasPreset.oliveMoss, ocean],
            defaultTheme: SoulCanvasPreset.oliveMoss,
            storage: storage
        )
        XCTAssertEqual(restored.currentTheme.id, "oceanMist")
    }

    @MainActor
    func testThemeManagerPersistsWithUserDefaultsStorage() {
        let suiteName = "com.soulcanvas.theme.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let manager = SoulCanvasThemeManager(userDefaults: defaults)
        manager.select(preset: .lavenderDusk)

        let reloaded = SoulCanvasThemeManager(userDefaults: defaults)
        XCTAssertEqual(reloaded.currentTheme, .lavenderDusk)
    }

    @MainActor
    func testUIKitThemeableBatchUpdatesAcrossProtocolConformers() {
        let ocean = OceanMistTheme()
        let ambient = AmbientCanvasView(theme: SoulCanvasPreset.oliveMoss)
        let glass = FrostedGlassView(theme: SoulCanvasPreset.oliveMoss)
        let button = GlassCircleButton(systemName: "gearshape", theme: SoulCanvasPreset.oliveMoss)
        let segment = GlassPillSegmentControl(titles: ["A", "B"], theme: SoulCanvasPreset.oliveMoss)
        let picker = SoulCanvasThemePickerView(
            themes: [SoulCanvasPreset.oliveMoss, ocean],
            selectedThemeID: SoulCanvasPreset.oliveMoss.id,
            theme: SoulCanvasPreset.oliveMoss,
            onSelect: { _ in }
        )

        let themeables: [any SoulCanvasThemeable] = [ambient, glass, button, segment, picker]
        for component in themeables {
            component.applyTheme(ocean, animated: false)
        }

        XCTAssertEqual(ambient.backgroundColor, ocean.uiBaseColor)
    }

    @MainActor
    func testSwiftUIThemeProtocolAndEnvironmentIntegration() {
        let ocean = OceanMistTheme()
        let view = SoulCanvasAmbientBackground(theme: ocean)
        XCTAssertEqual(view.spec.id, "oceanMist")
        XCTAssertEqual(view.spec.baseColor, ocean.baseColor)

        var env = EnvironmentValues()
        XCTAssertEqual(env.soulCanvasTheme, .oliveMoss)
        env.soulCanvasTheme = ocean.themeSpec
        XCTAssertEqual(env.soulCanvasTheme.id, "oceanMist")
    }
}
