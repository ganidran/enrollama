import SwiftUI

/// Tab 4: Main Dialog — configures steps list, dialog options, helper text.
struct MainDialogTab: View {
    @EnvironmentObject var config: ScriptConfiguration

    var body: some View {
        Form {
            Section {
                Text("The main fullscreen dialog with a step list. These steps appear as list items and update as enrollment progresses.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Dialog Steps") {
                ForEach(Array(config.dialogSteps.enumerated()), id: \.offset) { index, _ in
                    HStack {
                        LeftAlignedTextField("Step \(index + 1)", text: Binding(
                            get: { config.dialogSteps.indices.contains(index) ? config.dialogSteps[index] : "" },
                            set: { newValue in
                                if config.dialogSteps.indices.contains(index) {
                                    config.dialogSteps[index] = newValue
                                }
                            }
                        ))
                        if config.dialogSteps.count > 1 {
                            Button(role: .destructive) {
                                config.dialogSteps.remove(at: index)
                            } label: {
                                Image(systemName: "minus.circle")
                            }
                        }
                    }
                }
                Button {
                    config.dialogSteps.append("")
                } label: {
                    Label("Add Step", systemImage: "plus.circle")
                }
            }

            Section("Dialog Options") {
                Toggle("Blur screen", isOn: $config.mainDialogBlurScreen)
                LeftAlignedTextField("Quit key", text: $config.mainDialogQuitKey)
                Stepper("Height: \(config.mainDialogHeight)", value: $config.mainDialogHeight, in: 200...800)
                LeftAlignedTextField("Button 1 text", text: $config.mainDialogButton1Text)
                Toggle("Button 1 disabled", isOn: $config.mainDialogButton1Disabled)
                LeftAlignedTextField("Message font (e.g. size=20)", text: $config.mainDialogMessageFont)
            }

            Section("Script Helpers") {
                LeftAlignedTextField("Final progress text", text: $config.finalProgressText)
                LeftAlignedTextField("Final echo message", text: $config.finalEchoMessage)
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Main Dialog")
    }
}
