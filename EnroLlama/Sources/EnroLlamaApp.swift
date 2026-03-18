import SwiftUI
import AppKit

/// Main app entry point. Coordinates app state, script config, and app delegate.
@main
struct EnroLlamaApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var appState = AppState()
    @StateObject private var scriptConfig = ScriptConfiguration()

    var body: some Scene {
        WindowGroup {
            RootView(appState: appState, scriptConfig: scriptConfig)
            .tint(Color.enrolLlamaPurple)
            .onAppear {
                // Wire up coordinator and inject dependencies into app delegate
                AppCoordinator.shared = AppCoordinator(appState: appState, scriptConfig: scriptConfig)
                appDelegate.inject(appState: appState, scriptConfig: scriptConfig)
            }
            // Alert: user has unsaved changes but chose Open — confirm before discarding
            .alert("Unsaved Changes", isPresented: Binding(
                get: { appState.showOpenConfirmation },
                set: { appState.showOpenConfirmation = $0 }
            )) {
                Button("Open", role: .none) {
                    appState.showOpenConfirmation = false
                    appState.isDirty = false
                    AppCoordinator.shared?.openFilePanel()
                }
                Button("Cancel", role: .cancel) {
                    appState.showOpenConfirmation = false
                }
            } message: {
                Text("You have unsaved changes. Open another file anyway? Your current changes will be lost.")
            }
            // Alert: show load/parse error when opening a file fails
            .alert("Load Error", isPresented: Binding(
                get: { appState.loadError != nil },
                set: { if !$0 { appState.loadError = nil } }
            )) {
                Button("OK", role: .cancel) { appState.loadError = nil }
            } message: {
                Text(appState.loadError ?? "")
            }
        }
        .defaultSize(width: 900, height: 1140)
    }
}

// MARK: - App Delegate

/// Ensures the app runs as a proper GUI app with menu bar and Dock icon.
/// Provides @objc action methods for NSMenu items and handles keyboard shortcuts.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var keyMonitor: Any?
    weak var injectedAppState: AppState?
    weak var injectedScriptConfig: ScriptConfiguration?

    /// Store references for menu/keyboard handlers
    func inject(appState: AppState, scriptConfig: ScriptConfiguration) {
        injectedAppState = appState
        injectedScriptConfig = scriptConfig
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Ensure regular app with Dock icon
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)

        // Install keyboard shortcut monitor for ⌘O, ⌘S, ⌘⇧E, ⌘N
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard event.modifierFlags.contains(.command) else { return event }
            let commandChar = event.charactersIgnoringModifiers?.lowercased()
            let isShiftHeld = event.modifierFlags.contains(.shift)
            Task { @MainActor in
                if commandChar == "o" { self?.doOpen() }
                else if commandChar == "s" { self?.doSave() }
                else if commandChar == "e" && isShiftHeld { self?.doExport() }
                else if commandChar == "n" { self?.doCreateNew() }
            }
            let didHandle = (commandChar == "o" || commandChar == "s" || (commandChar == "e" && isShiftHeld) || commandChar == "n")
            return didHandle ? nil : event
        }

        // Add our menu items to the File menu
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            MenuBuilder.installMenus(appDelegate: self)
        }
    }

    // MARK: - Keyboard shortcut handlers

    @MainActor private func doOpen() {
        NSApp.activate(ignoringOtherApps: true)
        AppCoordinator.shared?.open()
    }

    @MainActor private func doSave() {
        NSApp.activate(ignoringOtherApps: true)
        AppCoordinator.shared?.save()
    }

    @MainActor private func doExport() {
        NSApp.activate(ignoringOtherApps: true)
        AppCoordinator.shared?.exportScript()
    }

    @MainActor private func doCreateNew() {
        AppCoordinator.shared?.createNew()
    }

    // MARK: - NSMenu action targets

    @objc func createNew(_ sender: Any?) {
        Task { @MainActor in
            AppCoordinator.shared?.createNew()
        }
    }

    @objc func openFile(_ sender: Any?) {
        Task { @MainActor in
            AppCoordinator.shared?.open()
        }
    }

    @objc func save(_ sender: Any?) {
        Task { @MainActor in
            AppCoordinator.shared?.save()
        }
    }

    @objc func exportScript(_ sender: Any?) {
        Task { @MainActor in
            AppCoordinator.shared?.exportScript()
        }
    }
}
