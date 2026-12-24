import Foundation
import Testing
@testable import MenuBarSwitch

@Test func modesMatchSystemSettings() {
    #expect(MenuBarMode.allCases.map(\.rawValue) == [0, 1, 2, 3])
    #expect(MenuBarMode.allCases.map(\.hidesOnDesktop) == [true, true, false, false])
    #expect(MenuBarMode.allCases.map(\.hidesInFullScreen) == [true, false, true, false])
}

@Test func storedModeWinsOverDefault() throws {
    let suite = "MenuBarSwitchTests"
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    #expect(Settings.mode(externalDisplay: true, in: defaults) == .always)
    #expect(Settings.mode(externalDisplay: false, in: defaults) == .inFullScreenOnly)

    defaults.set(MenuBarMode.never.rawValue, forKey: Settings.withDisplayKey)
    defaults.set(99, forKey: Settings.withoutDisplayKey)
    #expect(Settings.mode(externalDisplay: true, in: defaults) == .never)
    #expect(Settings.mode(externalDisplay: false, in: defaults) == .inFullScreenOnly)
}
