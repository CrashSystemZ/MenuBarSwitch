import AppKit
import ApplicationServices

/// macOS leaves windows it did not tile itself where they are when the menu bar hides or shows,
/// so a maximized window can keep an empty strip above it. This moves the top edge of such windows to the new limit.
@MainActor
enum WindowFitter {
    struct Area {
        let screen: CGRect
        /// Bottom of the menu bar, or the top of the screen when it's hidden.
        let top: CGFloat
    }

    /// Screen areas in Accessibility coordinates: the origin is the top left corner of the main screen.
    /// The menu bar is looked up among the on-screen windows, as `NSScreen.visibleFrame`
    /// stays stale in a background app after the menu bar comes back.
    static func areas() -> [CGDirectDisplayID: Area] {
        let windows = CGWindowListCopyWindowInfo(.optionOnScreenOnly, kCGNullWindowID) as? [[CFString: Any]] ?? []
        let menuBars = windows.filter { $0[kCGWindowLayer] as? Int == Int(CGWindowLevelForKey(.mainMenuWindow)) }
            .compactMap { ($0[kCGWindowBounds] as? NSDictionary).flatMap { CGRect(dictionaryRepresentation: $0) } }
        return NSScreen.screens.reduce(into: [:]) { result, screen in
            guard let id = screen.deviceDescription[.init("NSScreenNumber")] as? CGDirectDisplayID else { return }
            let frame = CGDisplayBounds(id)
            let menuBar = menuBars.first { $0.origin == frame.origin && $0.width == frame.width }
            // The strip beside the notch stays reserved even when the menu bar is hidden.
            result[id] = Area(screen: frame, top: menuBar?.maxY ?? frame.minY + screen.safeAreaInsets.top)
        }
    }

    /// The new frame of a window whose top edge touched the old limit, or nil if it didn't.
    nonisolated static func fit(_ window: CGRect, in screen: CGRect, from oldTop: CGFloat, to newTop: CGFloat) -> CGRect? {
        guard oldTop != newTop, abs(window.minY - oldTop) <= 1,
              screen.minX <= window.midX, window.midX < screen.maxX else { return nil }
        return CGRect(x: window.minX, y: newTop, width: window.width, height: window.maxY - newTop)
    }

    /// Two passes: macOS can still be putting windows back after a display was connected.
    static func refit(from old: [CGDirectDisplayID: Area]) {
        guard UserDefaults.standard.bool(forKey: Settings.fitWindowsKey), AXIsProcessTrusted() else { return }
        for delay in [1.0, 3.0] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { fitWindows(from: old) }
        }
    }

    // shortcut: Accessibility lists only the windows of the current Spaces, others keep the strip.
    private static func fitWindows(from old: [CGDirectDisplayID: Area]) {
        let changes = areas().compactMap { id, area in old[id].map { (area.screen, $0.top - $0.screen.minY + area.screen.minY, area.top) } }
        for app in NSWorkspace.shared.runningApplications where app.activationPolicy == .regular {
            let element = AXUIElementCreateApplication(app.processIdentifier)
            AXUIElementSetMessagingTimeout(element, 0.5)
            for window in value(of: element, kAXWindowsAttribute) as? [AXUIElement] ?? [] {
                guard value(of: window, "AXFullScreen") as? Bool != true, let frame = frame(of: window) else { continue }
                for (screen, oldTop, newTop) in changes {
                    guard var new = fit(frame, in: screen, from: oldTop, to: newTop) else { continue }
                    if let position = AXValueCreate(.cgPoint, &new.origin), let size = AXValueCreate(.cgSize, &new.size) {
                        AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, position)
                        AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, size)
                    }
                    break
                }
            }
        }
    }

    private static func value(of element: AXUIElement, _ attribute: String) -> CFTypeRef? {
        var value: CFTypeRef?
        AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
        return value
    }

    private static func frame(of window: AXUIElement) -> CGRect? {
        guard let position = value(of: window, kAXPositionAttribute), CFGetTypeID(position) == AXValueGetTypeID(),
              let size = value(of: window, kAXSizeAttribute), CFGetTypeID(size) == AXValueGetTypeID() else { return nil }
        var frame = CGRect.zero
        guard AXValueGetValue(position as! AXValue, .cgPoint, &frame.origin),
              AXValueGetValue(size as! AXValue, .cgSize, &frame.size) else { return nil }
        return frame
    }
}
