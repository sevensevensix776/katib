import XCTest
@testable import KatibCore

/// The new System Settings palette commands must rank first for their own
/// query, ahead of the other settings panes and of unrelated commands that
/// share a word (a file or note named "displays" must not win).
@MainActor
final class SettingsPaneCommandsTests: XCTestCase {

    override func setUp() async throws {
        for id in CommandRegistry.shared.commands.map(\.id) {
            CommandRegistry.shared.unregister(id: id)
        }
        FrecencyStore.shared.clear()
        CommandRegistry.shared.register(SettingsPaneCommands.systemSettingsCommands())
        // Competitors that share the query words, shaped like the file and
        // note hits that outranked the missing pane in Asif's screenshot.
        CommandRegistry.shared.register([
            KatibCommand(id: "test.file.displays", title: "MTMathListDisplay.swift", subtitle: "Files", keywords: ["file"], section: .file) {},
            KatibCommand(id: "test.note.displays", title: "LCD satellite displays", subtitle: "Bifrost note", keywords: ["note"], section: .general) {}
        ])
    }

    func testFirstResultIsTheMatchingPane() {
        let cases: [(query: String, expectedID: String)] = [
            ("displays", "katib.settings.displays"),
            ("display", "katib.settings.displays"),
            ("wifi", "katib.settings.wifi"),
            ("bluetooth", "katib.settings.bluetooth"),
            ("sound", "katib.settings.sound")
        ]
        for c in cases {
            let first = CommandRegistry.shared.search(c.query).first?.id
            XCTAssertEqual(first, c.expectedID, "query '\(c.query)' should rank \(c.expectedID) first")
        }
    }

    func testNewPaneURLsAreTheSystemSettingsExtensions() {
        XCTAssertEqual(SettingsPane.displays.url.absoluteString, "x-apple.systempreferences:com.apple.Displays-Settings.extension")
        XCTAssertEqual(SettingsPane.wifi.url.absoluteString, "x-apple.systempreferences:com.apple.wifi-settings-extension")
        XCTAssertEqual(SettingsPane.bluetooth.url.absoluteString, "x-apple.systempreferences:com.apple.BluetoothSettings")
        XCTAssertEqual(SettingsPane.sound.url.absoluteString, "x-apple.systempreferences:com.apple.Sound-Settings.extension")
    }
}
