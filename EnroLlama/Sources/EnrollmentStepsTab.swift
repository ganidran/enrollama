import SwiftUI

/// Tab 5: Enrollment Steps — configures Step 1 (email), Step 2 (Chrome), Step 3 (Jamf policies), Step 4 (restart).
struct EnrollmentStepsTab: View {
    @EnvironmentObject var config: ScriptConfiguration

    var body: some View {
        Form {
            Section {
                Text("The four enrollment steps. Each step corresponds to one item in the main dialog's progress list.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Step 1 — Email Dialog") {
                LeftAlignedTextField("Title", text: $config.step1Title)
                TextEditor(text: $config.step1Message)
                    .frame(minHeight: 60)
                    .scrollContentBackground(.hidden)
                    .background(Color.enrolLlamaTint)
                LeftAlignedTextField("Button text", text: $config.step1Button1Text)
                HStack {
                    Text("Size")
                    LeftAlignedNumberField("Width", value: $config.step1Width)
                    LeftAlignedNumberField("Height", value: $config.step1Height)
                }
                LeftAlignedTextField("Icon path", text: $config.step1Icon)
                LeftAlignedTextField("Text field label", text: $config.step1TextFieldLabel)
                LeftAlignedTextField("Email regex", text: $config.step1EmailRegex)
                LeftAlignedTextField("Regex error message", text: $config.step1RegexError)
            }

            Section("Step 2 — Initial Install") {
                LeftAlignedTextField("Echo message", text: $config.step2EchoMessage)
                Stepper("Sleep: \(config.step2Sleep) sec", value: $config.step2Sleep, in: 0...600)
                LeftAlignedTextField("Chrome install Jamf event", text: $config.step2ChromeJamfEvent)
            }

            Section("Step 3 — Jamf Policies") {
                ForEach(Array(config.step3JamfEvents.enumerated()), id: \.offset) { index, _ in
                    HStack {
                        LeftAlignedTextField("Jamf event", text: Binding(
                            get: { config.step3JamfEvents.indices.contains(index) ? config.step3JamfEvents[index] : "" },
                            set: { newValue in
                                if config.step3JamfEvents.indices.contains(index) {
                                    config.step3JamfEvents[index] = newValue
                                }
                            }
                        ))
                        if config.step3JamfEvents.count > 1 {
                            Button(role: .destructive) {
                                config.step3JamfEvents.remove(at: index)
                            } label: {
                                Image(systemName: "minus.circle")
                            }
                        }
                    }
                }
                Button {
                    config.step3JamfEvents.append("")
                } label: {
                    Label("Add Policy", systemImage: "plus.circle")
                }
            }

            Section("Step 4 — Restart Dialog") {
                LeftAlignedTextField("Title", text: $config.step4Title)
                TextEditor(text: $config.step4Message)
                    .frame(minHeight: 60)
                    .scrollContentBackground(.hidden)
                    .background(Color.enrolLlamaTint)
                LeftAlignedTextField("Button 1 (Restart)", text: $config.step4Button1Text)
                LeftAlignedTextField("Button 2 (Onboarding)", text: $config.step4Button2Text)
                Stepper("Timer: \(config.step4Timer) sec", value: $config.step4Timer, in: 1...300)
                HStack {
                    Text("Size")
                    LeftAlignedNumberField("Width", value: $config.step4Width)
                    LeftAlignedNumberField("Height", value: $config.step4Height)
                }
                LeftAlignedTextField("Icon path", text: $config.step4Icon)
            }

            Section("Restart Countdown Dialog") {
                Stepper("Timer: \(config.step4RestartDialogTimer) sec", value: $config.step4RestartDialogTimer, in: 1...120)
                HStack {
                    Text("Size")
                    LeftAlignedNumberField("Width", value: $config.step4RestartDialogWidth)
                    LeftAlignedNumberField("Height", value: $config.step4RestartDialogHeight)
                }
                LeftAlignedTextField("Message", text: $config.step4RestartDialogMessage)
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Enrollment Steps")
    }
}
