import SwiftUI

/// Tab 3: System Checks — configures jamf install event and sleep duration.
struct SystemChecksTab: View {
    @EnvironmentObject var config: ScriptConfiguration

    var body: some View {
        Form {
            Section {
                Text("Ensures swiftDialog is installed via Jamf, then waits before continuing.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Jamf Policy") {
                LeftAlignedTextField("Install event name", text: $config.jamfInstallEvent)
            }

            Section("Timing") {
                Stepper("Sleep after install: \(config.systemCheckSleep) sec", value: $config.systemCheckSleep, in: 1...60)
            }
        }
        .formStyle(.grouped)
        .navigationTitle("System Checks")
    }
}
