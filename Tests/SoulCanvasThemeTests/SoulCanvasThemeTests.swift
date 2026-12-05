import SoulCanvasCore
import SoulCanvasSwiftUI
import SoulCanvasUIKit
import SwiftUI
import UIKit
import XCTest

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

    func testBuiltInPresetsHaveCompleteSpecs() {
        XCTAssertEqual(SoulCanvasPreset.allCases.count, 3)
        for preset in SoulCanvasPreset.allCases {
            XCTAssertEqual(preset.spec.id, preset.rawValue)
            XCTAssertFalse(preset.displayTitle.isEmpty)
            XCTAssertEqual(preset.spec.blobColors.count, 3)
        }
    }

    @MainActor
    func testThemeManagerPersistsBuiltInAndCustomThemes() {
        let suiteName = "com.soulcanvas.theme.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let manager = SoulCanvasThemeManager(userDefaults: defaults)
        XCTAssertEqual(manager.currentTheme, .oliveMoss)

        manager.select(preset: .lavenderDusk)
        XCTAssertEqual(manager.currentTheme, .lavenderDusk)

        let reloaded = SoulCanvasThemeManager(userDefaults: defaults)
        XCTAssertEqual(reloaded.currentTheme, .lavenderDusk)

        let ocean = SoulCanvasThemeSpec(
            id: "oceanMist",
            displayTitle: "海雾微蓝",
            baseColor: .init(hex: 0x1E3A4C),
            deepColor: .init(hex: 0x132633),
            overlayColor: .init(hex: 0x2B4D63, alpha: 0.4),
            glassTintColor: .init(hex: 0xFFFFFF, alpha: 0.16),
            blobColors: [
                .init(hex: 0x5B92AD, alpha: 0.6),
                .init(hex: 0xA8CCD9, alpha: 0.4),
                .init(hex: 0x132633, alpha: 0.75)
            ],
            swatchColor: .init(hex: 0x5B92AD)
        )
        manager.select(theme: ocean)
        XCTAssertEqual(manager.currentTheme, ocean)
        XCTAssertEqual(SoulCanvasPalette(spec: ocean), .custom(ocean))
    }

    @MainActor
    func testUIKitComponentsApplyDynamicPalette() {
        let ambient = AmbientCanvasView(palette: .oliveMoss)
        ambient.applyPalette(.warmSand, animated: false)
        XCTAssertEqual(ambient.backgroundColor, SoulCanvasPalette.warmSand.baseColor)

        let glass = FrostedGlassView(palette: .oliveMoss)
        glass.applyPalette(.lavenderDusk)

        var selectedID: String?
        let picker = SoulCanvasThemePickerView(
            selectedThemeID: SoulCanvasPreset.oliveMoss.rawValue,
            palette: .oliveMoss,
            onSelect: { selectedID = $0.id }
        )
        picker.updateSelection(themeID: SoulCanvasPreset.warmSand.rawValue, palette: .warmSand)
        XCTAssertNil(selectedID)
    }

    @MainActor
    func testSwiftUIBackgroundInitializesFromPreset() {
        let view = SoulCanvasAmbientBackground(preset: .lavenderDusk)
        XCTAssertEqual(view.spec, .lavenderDusk)
    }
}
