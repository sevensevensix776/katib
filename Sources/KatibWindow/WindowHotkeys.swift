import Foundation
import AppKit
import Carbon.HIToolbox
import KatibCore

/// Registers a Carbon hotkey for every bound `WindowAction` and dispatches
/// presses to `WindowManager`. Bindings come from `AppSettings`; changing a
/// binding re-registers just that row.
///
/// The backup for `FnHotkeyTap`, which owns the same bindings. When macOS turns on secure input it hides key presses
/// from every event tap, but still delivers registered hotkeys. The login screen can leave that on after an unlock
/// (2026-12-22: every resize shortcut was dead). While the tap works it consumes the key, so this never doubles it.
@MainActor
public final class WindowHotkeys {
    public static let shared = WindowHotkeys()

    private var registrations: [WindowAction: [EventHotKeyRef]] = [:]
    private var eventHandler: EventHandlerRef?
    private let signature: OSType = 0x4b545750 // "KTWP"
    private var nextID: UInt32 = 1000
    private var lastFired: (action: WindowAction, at: TimeInterval)?
    private var idToAction: [UInt32: WindowAction] = [:]

    private init() {
        installHandler()
    }

    /// Install the OS-level dispatch handler once. Per-action registrations
    /// happen via `bind(...)`.
    private func installHandler() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                 eventKind: UInt32(kEventHotKeyPressed))
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, event, userData in
                guard let event, let userData else { return OSStatus(eventNotHandledErr) }
                let me = Unmanaged<WindowHotkeys>.fromOpaque(userData).takeUnretainedValue()
                var hotKeyID = EventHotKeyID()
                guard GetEventParameter(
                    event,
                    OSType(kEventParamDirectObject),
                    OSType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hotKeyID
                ) == noErr else { return OSStatus(eventNotHandledErr) }

                // Other Katib Carbon managers' handlers also receive this
                // event; filter by our signature so we only fire on our
                // own registrations. "Not handled" passes it on: noErr here ate ⌘Space in 2.4.0.
                guard hotKeyID.signature == me.signature else { return OSStatus(eventNotHandledErr) }
                guard let action = me.idToAction[hotKeyID.id] else {
                    Logger.shared.log("WindowHotkeys: fired for unknown id=\(hotKeyID.id)")
                    return noErr
                }
                // Both registrations can answer one press; two moves would send a window two displays over.
                let now = ProcessInfo.processInfo.systemUptime
                guard me.lastFired?.action != action || now - (me.lastFired?.at ?? 0) > 0.05 else { return noErr }
                me.lastFired = (action, now)
                Logger.shared.log("WindowHotkeys: fired for \(action.rawValue)")
                Task { @MainActor in
                    WindowManager.shared.perform(action)
                }
                return noErr
            },
            1,
            &spec,
            Unmanaged.passUnretained(self).toOpaque(),
            &eventHandler
        )
        if status != noErr {
            Logger.shared.log("WindowHotkeys: event handler install failed (\(status))")
        }
    }

    /// Register a single hotkey for the given action. Pass `keyCode == 0` to
    /// unregister.
    public func bind(_ action: WindowAction, keyCode: UInt32, modifiers: UInt32) {
        unbind(action)
        guard keyCode > 0 else { return }

        // macOS sets the fn bit on Home, End and Page keys (fn+arrow on a laptop), and a registration without
        // that bit never fires for them. Register both ways.
        let plain = modifiers & ~FnHotkeyTap.fnFlag
        for variant in [plain, plain | UInt32(kEventKeyModifierFnMask)] {
            let id = nextID
            nextID += 1
            var ref: EventHotKeyRef?
            let status = RegisterEventHotKey(
                keyCode, variant, EventHotKeyID(signature: signature, id: id), GetApplicationEventTarget(), 0, &ref
            )
            guard status == noErr, let ref else {
                Logger.shared.log("WindowHotkeys: register failed for \(action.rawValue) keyCode=\(keyCode) mods=\(variant) (err \(status))")
                continue
            }
            registrations[action, default: []].append(ref)
            idToAction[id] = action
        }
        Logger.shared.log("WindowHotkeys: bound \(action.rawValue) keyCode=\(keyCode) mods=\(modifiers)")
    }

    public func unbind(_ action: WindowAction) {
        if let refs = registrations.removeValue(forKey: action) {
            refs.forEach { UnregisterEventHotKey($0) }
            idToAction = idToAction.filter { _, value in value != action }
        }
    }

    public func unbindAll() {
        for action in registrations.keys {
            unbind(action)
        }
    }

    public var boundActions: Set<WindowAction> {
        Set(registrations.keys)
    }
}
