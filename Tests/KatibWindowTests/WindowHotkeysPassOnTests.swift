import Carbon.HIToolbox
import XCTest
@testable import KatibWindow

/// 2.4.0 ate ⌘Space: WindowHotkeys answered "handled" for hotkeys that belong to the command palette.
@MainActor
final class WindowHotkeysPassOnTests: XCTestCase {
    func testAnotherManagersHotkeyReachesItsOwnHandler() throws {
        var heard = 0
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        var other: EventHandlerRef?
        try withUnsafeMutablePointer(to: &heard) { count in
            // The palette's handler is installed first, so Carbon asks WindowHotkeys before it.
            XCTAssertEqual(InstallEventHandler(GetApplicationEventTarget(), { _, _, data in
                data!.assumingMemoryBound(to: Int.self).pointee += 1
                return noErr
            }, 1, &spec, count, &other), noErr)
            _ = WindowHotkeys.shared

            var event: EventRef?
            XCTAssertEqual(CreateEvent(nil, OSType(kEventClassKeyboard), UInt32(kEventHotKeyPressed), 0, 0, &event), noErr)
            var id = EventHotKeyID(signature: 0x4b544350, id: 1) // "KTCP", the command palette
            SetEventParameter(try XCTUnwrap(event), OSType(kEventParamDirectObject), OSType(typeEventHotKeyID),
                              MemoryLayout<EventHotKeyID>.size, &id)
            SendEventToEventTarget(event, GetApplicationEventTarget())
            RemoveEventHandler(other)
        }
        XCTAssertEqual(heard, 1)
    }
}
