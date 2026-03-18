import SwiftUI

/// Root view: shows either launch screen or main editor based on appState.showMainWindow.
struct RootView: View {
    @ObservedObject var appState: AppState
    @ObservedObject var scriptConfig: ScriptConfiguration

    var body: some View {
        Group {
            if appState.showMainWindow {
                // Main editor with config and state
                ContentView()
                    .environmentObject(scriptConfig)
                    .environmentObject(appState)
                    .frame(minWidth: 800, minHeight: 600)
                    .onReceive(scriptConfig.objectWillChange) {
                        if !appState.isLoading { appState.isDirty = true }
                    }
            } else {
                // Launch screen: Create New or Open File
                LaunchView(config: scriptConfig, showMainWindow: Binding(
                    get: { appState.showMainWindow },
                    set: { appState.showMainWindow = $0 }
                ))
                .frame(minWidth: 420, maxWidth: .infinity, minHeight: 460, maxHeight: .infinity)
            }
        }
        // Capture window for file panels
        .background(WindowGrabber())
    }
}
