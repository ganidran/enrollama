import SwiftUI

/// Main editor view: header with logo/file buttons, plus tabbed content.
struct ContentView: View {
    @EnvironmentObject var config: ScriptConfiguration
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            // Header: logo, app name, file action buttons
            HStack(spacing: 14) {
                Group {
                    if let logoImage = NSImage(named: "Logo") ?? loadBundledImage("Logo") {
                        Image(nsImage: logoImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } else {
                        Image(systemName: "doc.badge.gearshape")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(height: 72)

                Text("EnroLlama")
                    .font(.system(size: 28, weight: .semibold))

                Spacer(minLength: 0)

                // File action buttons (Open, Save, Export)
                HStack(spacing: 6) {
                    Button("Open") { AppCoordinator.shared?.open() }
                        .keyboardShortcut("o", modifiers: .command)
                    Button("Save") { AppCoordinator.shared?.save() }
                        .keyboardShortcut("s", modifiers: .command)
                    Button("Export") { AppCoordinator.shared?.exportScript() }
                        .keyboardShortcut("e", modifiers: [.command, .shift])
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)
            }
            .frame(height: 120)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
            .background(Color.enrolLlamaTintHeader)

            Divider()

            // Tabbed content: Setup Check, Variables, System Checks, Main Dialog, Enrollment Steps
            TabView {
                SetupCheckTab()
                    .tabItem { Label("Setup Check", systemImage: "checkmark.circle") }

                VariablesTab()
                    .tabItem { Label("Variables", systemImage: "list.bullet") }

                SystemChecksTab()
                    .tabItem { Label("System Checks", systemImage: "gearshape.2") }

                MainDialogTab()
                    .tabItem { Label("Main Dialog", systemImage: "rectangle.stack") }

                EnrollmentStepsTab()
                    .tabItem { Label("Enrollment Steps", systemImage: "list.number") }
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.enrolLlamaTint)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.enrolLlamaTint)
    }

    /// Load image from the app's resource bundle.
    private func loadBundledImage(_ name: String) -> NSImage? {
        let resourceUrl = Bundle.module.url(forResource: name, withExtension: "png")
        guard let resourceUrl = resourceUrl, let image = NSImage(contentsOf: resourceUrl) else { return nil }
        return image
    }
}
