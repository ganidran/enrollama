import SwiftUI

/// Tab 2: Variables — configures dialog path, command file, icon, title, message.
struct VariablesTab: View {
    @EnvironmentObject var config: ScriptConfiguration

    var body: some View {
        Form {
            Section {
                Text("Paths and text for the main dialog. Use $userFirst in message for the user's first name.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Paths") {
                LeftAlignedTextField("Dialog binary path", text: $config.dialogPath)
                LeftAlignedTextField("Dialog command file", text: $config.dialogCommandFile)
                LeftAlignedTextField("Dialog icon path", text: $config.dialogIcon)
            }

            Section("Main Dialog Text") {
                LeftAlignedTextField("Dialog title", text: $config.dialogInitialTitle)
                TextEditor(text: $config.dialogMessage)
                    .frame(minHeight: 100)
                    .font(.body.monospaced())
                    .scrollContentBackground(.hidden)
                    .background(Color.enrolLlamaTint)
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Variables")
    }
}
