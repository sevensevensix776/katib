# Katib

<img src="assets/katib-owl-256.png" width="128" alt="Katib owl scribe" align="right">

**كاتب — "The Scribe"**

A macOS menu-bar app for the small things you reach for all day. One app, one permission set, everything on your Mac.

## What it does

| | How you use it | What happens |
|---|---|---|
| **Dictation** | Hold **Right Option**, speak, release | Your words paste where the cursor is. Recognition runs on your Mac, and a corrections dictionary fixes names and terms. |
| **Command palette** | **⌘Space** (or **⇧⌘K**) | One fuzzy search across Katib actions, apps, System Settings and files, plus any sources you add as [plugins](#plugins). |
| **Clipboard history** | **⇧⌃⌘V** | Search everything you copied, or paste with **⌘1–⌘9**. Off by default: turn it on in Settings. |
| **Screenshots** | **⇧⌘3** to clipboard, **⇧⌘4** to annotate | Arrows, text, blur and redact, then **⌘⏎** copies. Each one also saves to `~/Desktop/Katib Screenshots`. |
| **Window snapping** | Set your keys in Settings → Shortcuts, or drag to an edge | Halves, center, maximize and restore. Works with Chrome, Electron apps and iTerm2. |
| **Voice commands** | Say the phrase instead of dictating | _"split left"_, _"maximize"_, _"capture screen"_, _"paste last"_. Also in Shortcuts and Siri. |

Audio, transcripts, clipboard contents and screenshots stay on your Mac. Katib sends nothing anywhere unless a build turns on crash reporting (see [Privacy](#privacy)).

> [!IMPORTANT]
> **Before you install**
> - **macOS 26 (Tahoe) or later, Apple Silicon only.** Katib uses Apple's on-device speech APIs, which older Macs do not have.
> - **Katib takes over shortcuts:** **⇧⌘3** and **⇧⌘4** become Katib screenshots, and **⌘Space** opens Katib's palette when Spotlight's shortcut is off. You can change all of them in Settings → Shortcuts.
> - **Clipboard history is off** until you turn it on.
> - **A plugin is code that runs on your Mac.** Install only plugins you trust.

Built by 776. MIT licensed.

## Requirements

- **macOS 26 (Tahoe) or later** and an **Apple Silicon** Mac.
- Permissions, asked for on first launch: **Microphone**, **Speech Recognition**, **Accessibility**, **Screen Recording** (for screenshots).

## Install

Download the latest `Katib-<version>.dmg` from [Releases](https://github.com/sevensevensix776/katib/releases), open it, drag Katib to Applications and open it. A welcome window walks you through the permissions and a test dictation. Then look for **ك** in the menu bar.

Or [build it yourself](#build-from-source).

**Upgrading:** quit Katib from the menu bar first, then replace the app. Replacing a running copy can break paste until you grant Accessibility again.

## Shortcuts

| Action | Shortcut |
|---|---|
| Command palette | **⌘Space**, or **⇧⌘K** if Spotlight owns ⌘Space |
| Dictate | Hold **Right Option**, speak, release |
| Paste the last dictation again | Double-tap **Right Option** |
| Cancel a dictation | **Esc** while holding the key |
| Clipboard picker | **⇧⌃⌘V**, then search, or **⌘1–⌘9** |
| Screenshot to clipboard | **⇧⌘3** |
| Screenshot and annotate | **⇧⌘4** |
| Window snap | Set in Settings → Shortcuts |

**Annotation editor:** **⌘⏎** copies and closes, **⌘S** saves, **⌘Z** undoes, **Delete** removes the selected mark, **⌘=** / **⌘-** / **⌘0** zoom. Screenshots also save to `~/Desktop/Katib Screenshots` (Settings → Screenshot).

**Voice commands:** say the phrase instead of dictating: _"split left"_, _"maximize"_, _"new paragraph"_, _"paste last"_, _"cancel"_, _"open settings"_, _"capture screen"_.

Katib refuses to paste into password fields, and when the frontmost app changed between the start and the end of a dictation. The dictation is then kept in the menu bar popover so you can paste it again.

## What ⌘Space searches

| Source | What is matched | Opens |
|---|---|---|
| Commands | Katib's actions (dictation, clipboard, screenshot, window snaps…), fuzzy and ranked by use | Runs the action |
| Settings | System Settings panes: the ones Katib needs (Accessibility, Microphone, Speech, Screen Recording…) and common ones (Displays, Wi-Fi, Bluetooth, Sound). Type `displays`, `wifi`, `bluetooth` or `sound` and that pane ranks first. | That pane |
| Apps | App names in `/Applications`, `/System/Applications`, `~/Applications` and user-facing CoreServices apps | The app |
| Plugins | Whatever each search plugin returns, under the plugin's own header | The hit's URL |
| Files | File and folder **names** under your home folder (Spotlight), top 10 by recent change | The default app |

## Dictation

- **On-device recognition** with Apple's SpeechAnalyzer. Up to 100 names and terms from your dictionaries are passed to the recognizer before each recording, so it hears them better.
- **Corrections**, in layers (each wins over the one before): built-in defaults, [plugin dictionaries](#plugins), learned terms, then your own corrections (menu bar → Edit corrections…).
- **AI polish** (off by default): a pass through Apple's on-device Foundation Models removes fillers and restarts. Guards reject any pass that rewrites your meaning. Costs about 2 seconds.
- **Code mode**: in editors and terminals, "my app dash api" becomes `my-app-api`. The app list is in Settings → Advanced.

## Plugins

A plugin adds to Katib without a rebuild. It is a folder with a `plugin.json`, in one of two places (the second wins when both hold the same `id`):

1. `Katib.app/Contents/Resources/Plugins/` (bundled by an [edition](#editions))
2. `~/Library/Application Support/Katib/Plugins/` (your own; Settings → General → Plugins → Open Plugins Folder)

A plugin can do either or both:

```json
{
  "id": "notes",
  "name": "Notes",
  "search": {
    "command": ["bin/search"],
    "minQueryLength": 3,
    "timeout": 6,
    "limit": 6,
    "symbol": "books.vertical",
    "color": "purple"
  },
  "dictionary": {
    "file": "dictionary.json",
    "syncURL": "https://example.com/notes-dictionary.json"
  }
}
```

**Search.** Katib runs `command` (no shell; a relative path is inside the plugin folder) with the query as the last argument, and reads JSON from stdout:

```json
{"items": [{"id": "a1", "title": "Weekly notes", "subtitle": "notes/weekly.md:12", "url": "https://…", "snippet": "the [matched] words"}]}
```

Only `title` is required. `url` is opened on Return (web URL, file URL or absolute path). `[brackets]` in `snippet` show in bold. Katib runs the command as you, with your access to files and the network, so treat a plugin like any program you install. A non-zero exit or a timeout shows as a short note in the plugin's header; a missing executable shows nothing. `id`: lowercase letters, digits and `-`.

**Dictionary.** `file` has the same shape as your corrections file:

```json
{"dictionary": {"zephyr": "Zephyr"}, "phonetic": {"zeff year": "Zephyr"}, "replacements": {}}
```

With `syncURL`, Katib re-fetches it every 6 hours (Settings → Sync plugin dictionaries) and keeps the copy in `~/Library/Application Support/Katib/PluginCache/<id>/`. A plugin can guard its own entries with a `dictionary-tests.json`; run them with `KATIB_TEST_PLUGINS=<Plugins folder> swift test --filter testPluginDictionaryTests`.

Plugins load at launch and each time the palette opens; Settings → Reload picks up a changed dictionary.

## Privacy

- Everything runs on your Mac: speech recognition, AI polish, clipboard history, screenshots.
- Katib keeps transcripts in memory for the popover's recent list and writes only the app name, word count and duration of each dictation to `~/Library/Application Support/VoiceTools/history.jsonl`. Settings → Advanced → Debug can log transcripts to `~/Library/Logs/Katib/katib.log` for troubleshooting; it is off by default.
- Clipboard history is off by default.
- **Crash reporting** is off in a source build. An edition can turn on Sentry by naming a DSN; then crash events carry no transcript text (long messages are redacted and dictation breadcrumbs dropped).
- The update check reads `latest.json` from this repository every 6 hours (Settings → General to turn off).

## Build from source

```bash
./build-app.sh                  # Katib.app, signed with the team's Developer ID (stops if the cert is missing)
./build-app.sh --launch         # build, then quit and relaunch Katib from ./Katib.app (waits for an open dictation)
./build-app.sh --install        # build, copy to /Applications/Katib.app, quit Katib wherever it runs, launch the installed copy, print PASS/FAIL
./build-app.sh --release        # Developer ID, notarized, stapled DMG
swift test                      # unit tests
swiftlint                       # brew install swiftlint
./scripts/install-hooks.sh      # pre-commit hook: tests + lint
```

macOS keys Accessibility, Microphone and Screen Recording grants on the app's signature, so a rebuild keeps them only when it is signed with the same Developer ID. The script therefore refuses to build ad-hoc: with no matching certificate it stops and says how to install one. Use your own team with `KATIB_TEAM_ID=<team>` (or `SIGN_ID="Developer ID Application: …"`). `KATIB_ALLOW_ADHOC=1` allows a throwaway ad-hoc build; every grant is lost on each rebuild. After signing, the script checks that the designated requirement names the bundle id and the team, and runs `codesign --verify --deep --strict`.

`--install` is the one way both Macs run Katib: from `/Applications/Katib.app`, never from inside the repo (on the laptop `~/code` is a symlink, so the repo copy has two paths). It waits for an open dictation, quits any running Katib, swaps the new copy in by rename, launches it, and polls `~/Library/Logs/Katib/katib.log` for `bootstrap done` for 15 s (PASS, or FAIL with the last 10 log lines). Launch at login is `SMAppService.mainApp`; Katib re-registers it on start when it runs from `/Applications`, so the login item follows the install.

`--release` needs a Developer ID Application certificate and notarization credentials:

```bash
export NOTARY_KEY_FILE=~/.config/katib/AuthKey_XXXXXXXXXX.p8
export NOTARY_KEY_ID=XXXXXXXXXX
export NOTARY_ISSUER=<issuer-uuid>
```

**Self-tests without keystrokes:**

```bash
open Katib.app --args -paletteQuery "text"   # opens ⌘Space with a query typed in
open Katib.app --args -showPopover YES       # opens the menu bar popover
KATIB_OWL_PREVIEW=/tmp swift test --filter OwlSpriteTests   # renders the owl's frames
```

**The owl.** The dictation window's pixel owl lives in `Sources/KatibDictation/Views/OwlSprite.swift` as text grids, one character per pixel. NES rules: 24x24, two palettes of 3 colours, held frames, no easing.

### Editions

An edition is Katib plus one team's extras, kept in a private folder and added at build time:

```
edition/
  edition.json        {"sentryDSN": "https://…", "updateManifestURL": "https://…/latest.json"}
  Plugins/            plugins bundled into the app (a team dictionary, a search source)
```

```bash
./build-app.sh --release --edition=/path/to/edition
```

The keys go into `Info.plist` (`KatibSentryDSN`, `KatibUpdateManifestURL`) and the plugins into `Contents/Resources/Plugins`. Executables in bundled plugins are signed with the app.

## Modules

Feature libraries depend only on `KatibCore`; the executable wires them together.

| Module | What it owns |
|---|---|
| **KatibCore** | Settings, logging, update check, plugin registry, command registry, fuzzy match and frecency, `HotkeyTapRouter` (the one shared `CGEventTap` behind every global shortcut) |
| **KatibDictation** | Hotkey, `StreamingTranscriber`, paste with the secure-field guard, AI polish, `TextCorrectionEngine` and plugin dictionaries, voice commands, the dictation window and owl |
| **KatibClipboard** | Clipboard history and its picker |
| **KatibScreenshot** | Capture (ScreenCaptureKit), area select, the annotation editor and exporter |
| **KatibWindow** | Window snap actions (Accessibility API), shortcut bindings, drag-to-snap |
| **KatibLauncher** | App index, Spotlight file search, plugin search |
| **KatibSnippets** | Text expander (built, hidden from the UI) |
| **Katib** | App delegate, menu bar, settings, command palette, App Intents, Sentry wiring |

All global shortcuts ride one `CGEventTap`: one permission, one recovery path, and it can override Apple-reserved combos like ⇧⌘3.

## Troubleshooting

- **A shortcut does nothing, or a snap does not move the window**: Accessibility is missing. System Settings → Privacy & Security → Accessibility (macOS 27: Device Control and Data Access) → turn Katib off and on again.
- **"Didn't catch that"**: the mic may be muted or the wrong input selected, or the key was released too fast.
- **Garbled dictations**: quit and reopen Katib; SpeechAnalyzer sometimes gets stuck until a restart.
- **Half-screen snaps stop short of the bottom**: macOS 27 can keep reserving Dock space while the Dock hides. Katib restarts the Dock once when it sees this; by hand: `killall Dock`.
- **iTerm2 does not resize on snap**: `defaults write com.googlecode.iterm2 DisableWindowSizeSnap -integer 1`, then restart iTerm2.
- **A plugin's header shows an orange note**: its command failed or took longer than its `timeout`. The log says which: `PluginSearch[<id>]`.
- Logs: `~/Library/Logs/Katib/katib.log`.

## Contributing

Issues and pull requests are welcome. Run `./scripts/install-hooks.sh` once so each commit runs the tests and SwiftLint. Keep tests few and sharp: one per real failure.

## License

[MIT](LICENSE)
