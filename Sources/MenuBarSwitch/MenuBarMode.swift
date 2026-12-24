import Foundation

/// The options of System Settings > Menu Bar > "Automatically hide and show the menu bar".
/// Raw values are the ones macOS stores in `AutoHideMenuBarOption`.
enum MenuBarMode: Int, CaseIterable {
    case always, onDesktopOnly, inFullScreenOnly, never

    var title: String {
        switch self {
        case .always: "Always"
        case .onDesktopOnly: "On Desktop Only"
        case .inFullScreenOnly: "In Full Screen Only"
        case .never: "Never"
        }
    }

    var hidesOnDesktop: Bool { self == .always || self == .onDesktopOnly }
    var hidesInFullScreen: Bool { self == .always || self == .inFullScreenOnly }

    /// Writes the same preferences and posts the same notifications as System Settings.
    /// Returns false if this mode was already set.
    func apply() -> Bool {
        let global = kCFPreferencesAnyApplication
        let controlCenter = "com.apple.controlcenter" as CFString
        let changed = [
            Self.write(hidesOnDesktop as CFBoolean, "_HIHideMenuBar", global),
            Self.write(!hidesInFullScreen as CFBoolean, "AppleMenuBarVisibleInFullscreen", global),
            Self.write(rawValue as CFNumber, "AutoHideMenuBarOption", controlCenter),
        ]
        guard changed.contains(true) else { return false }
        for name in ["AppleInterfaceMenuBarHidingChangedNotification",
                     "AppleInterfaceFullScreenMenuBarVisibilityChangedNotification"] {
            DistributedNotificationCenter.default().postNotificationName(
                .init(name), object: nil, userInfo: nil, deliverImmediately: true)
        }
        return true
    }

    private static func write(_ value: CFPropertyList, _ key: String, _ domain: CFString) -> Bool {
        let user = kCFPreferencesCurrentUser, host = kCFPreferencesAnyHost
        CFPreferencesSynchronize(domain, user, host)
        let current = CFPreferencesCopyValue(key as CFString, domain, user, host) as? NSNumber
        guard current != value as? NSNumber else { return false }
        CFPreferencesSetValue(key as CFString, value, domain, user, host)
        return CFPreferencesSynchronize(domain, user, host)
    }
}
