import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private lazy var window: NSWindow = {
        let window = NSWindow(contentViewController: NSHostingController(rootView: SettingsView()))
        window.title = "MenuBarSwitch"
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.center()
        return window
    }()

    func applicationDidFinishLaunching(_ notification: Notification) {
        let event = NSAppleEventManager.shared().currentAppleEvent
        let launchedAtLogin = event?.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue == keyAELaunchedAsLogInItem
        Settings.applyCurrentMode()
        if !launchedAtLogin { showWindow() }
    }

    // A new display gets its menu bar and windows a moment after this call.
    func applicationDidChangeScreenParameters(_ notification: Notification) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { Settings.applyCurrentMode() }
    }

    // There is no Dock or menu bar icon: opening the app again brings the window back.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showWindow()
        return false
    }

    private func showWindow() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }
}

let delegate = AppDelegate()
NSApplication.shared.delegate = delegate
NSApplication.shared.run()
