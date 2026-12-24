import CoreGraphics
import Foundation

enum Settings {
    static let withDisplayKey = "withExternalDisplay"
    static let withoutDisplayKey = "withoutExternalDisplay"
    static let fitWindowsKey = "fitWindows"
    static let withDisplayDefault = MenuBarMode.always
    static let withoutDisplayDefault = MenuBarMode.inFullScreenOnly

    static func mode(externalDisplay: Bool, in defaults: UserDefaults = .standard) -> MenuBarMode {
        let key = externalDisplay ? withDisplayKey : withoutDisplayKey
        return (defaults.object(forKey: key) as? Int).flatMap(MenuBarMode.init)
            ?? (externalDisplay ? withDisplayDefault : withoutDisplayDefault)
    }

    /// Applies the mode chosen for the displays connected right now.
    @MainActor
    static func applyCurrentMode() {
        var ids = [CGDirectDisplayID](repeating: 0, count: 32)
        var count: UInt32 = 0
        guard CGGetOnlineDisplayList(32, &ids, &count) == .success else { return }
        // Displays that are connected but turned off don't count. A mirrored one isn't "active", but is in use.
        let inUse = ids.prefix(Int(count)).filter { CGDisplayIsActive($0) != 0 || CGDisplayIsInMirrorSet($0) != 0 }
        // Nothing is in use while the Mac sleeps: keep the last mode.
        guard !inUse.isEmpty else { return }
        let areas = WindowFitter.areas()
        if mode(externalDisplay: inUse.contains { CGDisplayIsBuiltin($0) == 0 }).apply() {
            WindowFitter.refit(from: areas)
        }
    }
}
