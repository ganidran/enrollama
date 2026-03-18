import SwiftUI

/// Tab 1: Setup Check — configures Setup Assistant wait and completion message.
struct SetupCheckTab: View {
    @EnvironmentObject var config: ScriptConfiguration

    var body: some View {
        Form {
            Section {
                Text("Waits for macOS Setup Assistant to finish, then echoes a completion message.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Setup Complete Message") {
                LeftAlignedTextField("Echo message when setup assistant completes", text: $config.setupCompleteMessage)
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Setup Check")
    }
}
