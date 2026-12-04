import SwiftUI
import AppKit

/// Katib's accent colours. They read the 776 palette (Theme776.swift), so
/// the hex values live in one file. Purple is the one accent; selection is a
/// soft purple wash, never a recoloured background.
public enum AppColors {
    /// Primary accent: toggles, progress, the icon of the selected row.
    /// Purple on paper, lavender on ink; follows the appearance of its view.
    public static let accent = Color(nsColor: Palette776.dynamicNSColor(\.accentIcon))

    /// AppKit mirror of `accent` for drawing inside NSView subclasses.
    public static let accentNSColor = Palette776.dynamicNSColor(\.accentIcon)

    /// Soft purple behind the selected row or the active chip.
    public static let selectionFill = Color(nsColor: Palette776.dynamicNSColor(\.selectionFill))

    /// Keyboard-focus outline.
    public static let focusRing = Color(nsColor: Palette776.dynamicNSColor(\.focusRing))

    /// Live-recording red, matches macOS's own screen-recording indicator.
    public static let recording = Color.red

    /// Muted text color that adapts to light/dark mode — prefer over .secondary
    /// for accent copy that should fade but not disappear.
    public static let mutedAccent = Color.primary.opacity(0.55)
}
