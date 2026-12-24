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

@Test func onlyWindowsTouchingTheMenuBarAreFitted() {
    let screen = CGRect(x: -1080, y: -389, width: 1080, height: 1920)
    let maximized = CGRect(x: -1080, y: -359, width: 1080, height: 1890)
    let stretched = CGRect(x: -1080, y: -389, width: 1080, height: 1920)
    #expect(WindowFitter.fit(maximized, in: screen, from: -359, to: -389) == stretched)
    #expect(WindowFitter.fit(stretched, in: screen, from: -389, to: -359) == maximized)

    let lower = maximized.offsetBy(dx: 0, dy: 40)
    let otherScreen = maximized.offsetBy(dx: 1080, dy: 0)
    #expect(WindowFitter.fit(lower, in: screen, from: -359, to: -389) == nil)
    #expect(WindowFitter.fit(otherScreen, in: screen, from: -359, to: -389) == nil)
}
