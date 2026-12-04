import Foundation

/// The palette commands that open System Settings panes. Lives in KatibCore so
/// the ranking tests can reach the real list.
public enum SettingsPaneCommands {
    /// One palette command per System Settings pane Katib depends on.
    /// Every link goes through `SettingsPane` (verified on macOS 27).
    public static func systemSettingsCommands() -> [KatibCommand] {
        [
            KatibCommand(
                id: "katib.settings.privacySecurity",
                title: "Open Privacy & Security Settings",
                subtitle: "Every app permission: accessibility, input monitoring, microphone, screen recording",
                keywords: ["privacy", "security", "privacy & security", "permissions", "tcc", "filevault"],
                symbol: "lock.shield",
                section: .settings
            ) { SettingsPane.privacySecurity.open() },

            KatibCommand(
                id: "katib.permission.accessibility",
                title: "Open Accessibility Settings",
                subtitle: "Required for paste + global hotkeys. macOS 27 calls it Device Control and Data Access",
                keywords: ["access", "accessibility", "ax", "permission", "paste", "hotkey", "tcc", "privacy"],
                symbol: "hand.raised",
                section: .settings
            ) { SettingsPane.accessibility.open() },

            KatibCommand(
                id: "katib.permission.microphone",
                title: "Open Microphone Settings",
                subtitle: "Required for dictation audio",
                keywords: ["mic", "microphone", "audio", "permission"],
                symbol: "mic",
                section: .settings
            ) { SettingsPane.microphone.open() },

            KatibCommand(
                id: "katib.permission.speech",
                title: "Open Speech Recognition Settings",
                subtitle: "Required to turn audio into text",
                keywords: ["speech", "recognition", "dictation", "transcribe", "permission"],
                symbol: "waveform",
                section: .settings
            ) { SettingsPane.speechRecognition.open() },

            KatibCommand(
                id: "katib.permission.screen",
                title: "Open Screen Recording Settings",
                subtitle: "Required for ⇧⌘3 / ⇧⌘4 screenshots",
                keywords: ["screen", "screenshot", "recording", "capture", "permission"],
                symbol: "rectangle.dashed",
                section: .settings
            ) { SettingsPane.screenRecording.open() },

            KatibCommand(
                id: "katib.permission.inputMonitoring",
                title: "Open Input Monitoring Settings",
                subtitle: "Snippet expansion and drag-to-snap watch keys and the mouse",
                keywords: ["input", "monitoring", "keyboard", "listen", "permission", "tcc", "privacy"],
                symbol: "keyboard",
                section: .settings
            ) { SettingsPane.inputMonitoring.open() },

            KatibCommand(
                id: "katib.settings.siri",
                title: "Open Siri & Apple Intelligence Settings",
                subtitle: "AI polish needs Apple Intelligence on",
                keywords: ["siri", "apple intelligence", "ai", "polish", "foundation models"],
                symbol: "sparkles",
                section: .settings
            ) { SettingsPane.siri.open() },

            KatibCommand(
                id: "katib.settings.keyboard",
                title: "Open Keyboard Settings",
                subtitle: "System dictation key and shortcuts (free ⌘Space for the palette)",
                keywords: ["keyboard", "dictation", "shortcut", "spotlight", "fn", "globe"],
                symbol: "keyboard.badge.ellipsis",
                section: .settings
            ) { SettingsPane.keyboard.open() },

            KatibCommand(
                id: "katib.settings.loginItems",
                title: "Open Login Items Settings",
                subtitle: "Start Katib at login",
                keywords: ["login", "startup", "launch", "boot"],
                symbol: "power",
                section: .settings
            ) { SettingsPane.loginItems.open() },

            KatibCommand(
                id: "katib.settings.notifications",
                title: "Open Notifications Settings",
                keywords: ["notifications", "alerts", "banner"],
                symbol: "bell",
                section: .settings
            ) { SettingsPane.notifications.open() },

            KatibCommand(
                id: "katib.settings.displays",
                title: "Open Displays Settings",
                subtitle: "Resolution, arrangement, brightness, night shift",
                keywords: ["display", "displays", "monitor", "monitors", "resolution", "brightness", "night shift", "screen", "arrangement"],
                symbol: "display",
                section: .settings
            ) { SettingsPane.displays.open() },

            KatibCommand(
                id: "katib.settings.wifi",
                title: "Open Wi-Fi Settings",
                subtitle: "Networks and joining",
                keywords: ["wifi", "wi-fi", "wireless", "network", "networks", "internet"],
                symbol: "wifi",
                section: .settings
            ) { SettingsPane.wifi.open() },

            KatibCommand(
                id: "katib.settings.bluetooth",
                title: "Open Bluetooth Settings",
                subtitle: "Paired devices and connections",
                keywords: ["bluetooth", "pair", "pairing", "devices", "headphones", "airpods"],
                symbol: "wave.3.right",
                section: .settings
            ) { SettingsPane.bluetooth.open() },

            KatibCommand(
                id: "katib.settings.sound",
                title: "Open Sound Settings",
                subtitle: "Output and input devices, volume",
                keywords: ["sound", "audio", "volume", "output", "input", "speaker", "speakers"],
                symbol: "speaker.wave.2",
                section: .settings
            ) { SettingsPane.sound.open() }
        ]
    }
}
