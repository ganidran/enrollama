import SwiftUI

/// Shared coordinator for menu and keyboard actions. Set when the main view appears.
/// Used by AppDelegate to trigger Open, Save, Export, Create New.
@MainActor
final class AppCoordinator {
    static var shared: AppCoordinator?

    weak var appState: AppState?
    weak var scriptConfig: ScriptConfiguration?

    init(appState: AppState, scriptConfig: ScriptConfiguration) {
        self.appState = appState
        self.scriptConfig = scriptConfig
    }

    // MARK: - Create New

    func createNew() {
        guard let appState, let scriptConfig else { return }
        appState.isLoading = true
        scriptConfig.applyPlaceholders()
        appState.isLoading = false
        appState.isDirty = false
        appState.showMainWindow = true
    }

    // MARK: - Open

    func open() {
        guard let appState else { return }
        if appState.showMainWindow && appState.isDirty {
            appState.showOpenConfirmation = true
        } else {
            openFilePanel()
        }
    }

    func openFilePanel() {
        guard let appState, let scriptConfig else { return }
        FilePanelHelper.openFile { selectedUrl in
            DispatchQueue.main.async {
                guard let selectedUrl else { return }
                appState.isLoading = true
                appState.loadError = nil
                defer { appState.isLoading = false }
                do {
                    try scriptConfig.loadFrom(url: selectedUrl)
                    appState.showMainWindow = true
                    appState.isDirty = false
                } catch {
                    appState.loadError = error.localizedDescription
                }
            }
        }
    }

    // MARK: - Save

    func save() {
        guard let appState, let scriptConfig else { return }
        FilePanelHelper.saveConfig { selectedUrl in
            DispatchQueue.main.async {
                guard let selectedUrl else { return }
                do {
                    let encoder = JSONEncoder()
                    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
                    let encodedData = try encoder.encode(scriptConfig.exportToFileFormat())
                    try encodedData.write(to: selectedUrl)
                    appState.isDirty = false
                } catch {
                    appState.loadError = error.localizedDescription
                }
            }
        }
    }

    // MARK: - Export Script

    func exportScript() {
        guard let appState, let scriptConfig else { return }
        FilePanelHelper.saveScript { selectedUrl in
            DispatchQueue.main.async {
                guard let selectedUrl else { return }
                do {
                    let generatedScript = ScriptGenerator(config: scriptConfig).generate()
                    try generatedScript.write(to: selectedUrl, atomically: true, encoding: .utf8)
                } catch {
                    appState.loadError = error.localizedDescription
                }
            }
        }
    }

    // MARK: - Load Script (direct URL)

    func loadScript(from url: URL) {
        guard let appState, let scriptConfig else { return }
        appState.isLoading = true
        appState.loadError = nil
        defer { appState.isLoading = false }
        do {
            try scriptConfig.loadFrom(url: url)
            appState.showMainWindow = true
            appState.isDirty = false
        } catch {
            appState.loadError = error.localizedDescription
        }
    }
}
