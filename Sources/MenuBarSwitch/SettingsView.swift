import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @AppStorage(Settings.withDisplayKey) private var withDisplay = Settings.withDisplayDefault
    @AppStorage(Settings.withoutDisplayKey) private var withoutDisplay = Settings.withoutDisplayDefault
    @AppStorage(Settings.fitWindowsKey) private var fitWindows = false
    @State private var trusted = AXIsProcessTrusted()
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?

    var body: some View {
        VStack(spacing: 20) {
            Text("Automatically hide and show the menu bar.")
                .foregroundStyle(.secondary)
            Form {
                modePicker("With an external display:", $withDisplay)
                modePicker("Without one:", $withoutDisplay)
                Toggle("Resize windows to fit", isOn: $fitWindows)
                Toggle("Launch at login", isOn: Binding(get: { launchAtLogin }, set: setLaunchAtLogin))
            }
            if fitWindows && !trusted {
                Text("To resize windows, allow MenuBarSwitch in System Settings > Privacy & Security > Accessibility.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let loginError {
                Text(loginError)
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button("Quit") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
        .padding(24)
        .frame(width: 400)
        .onChange(of: withDisplay) { Settings.applyCurrentMode() }
        .onChange(of: withoutDisplay) { Settings.applyCurrentMode() }
        .onChange(of: fitWindows) {
            guard fitWindows else { return }
            // Same as kAXTrustedCheckOptionPrompt, which Swift 6 rejects as a mutable global.
            trusted = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        }
        // Login items and Accessibility can also be changed in System Settings.
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            launchAtLogin = SMAppService.mainApp.status == .enabled
            trusted = AXIsProcessTrusted()
        }
    }

    private func modePicker(_ title: String, _ selection: Binding<MenuBarMode>) -> some View {
        Picker(title, selection: selection) {
            ForEach(MenuBarMode.allCases, id: \.self) { Text($0.title) }
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        let service = SMAppService.mainApp
        loginError = nil
        do {
            if enabled { try service.register() } else { try service.unregister() }
        } catch {
            loginError = error.localizedDescription
        }
        if service.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
        launchAtLogin = service.status == .enabled
    }
}
