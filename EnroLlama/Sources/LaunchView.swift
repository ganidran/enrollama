import SwiftUI

/// Launch screen: logo, Create New or Open File.
struct LaunchView: View {
    @ObservedObject var config: ScriptConfiguration
    @Binding var showMainWindow: Bool
    @State private var loadError: String?

    var body: some View {
        ZStack {
            // Gradient fills entire window and scales with resize
            LinearGradient(
                colors: [Color.enrolLlamaLight, Color.enrolLlamaMid],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()

            // Content centered on top
            VStack(spacing: 24) {
                logoImage
                    .frame(height: 100)
                    .padding(.top, 28)

                Text("EnroLlama")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(Color.enrolLlamaLaunchTitle)

                Text("Build betaEnrollama.sh scripts with swiftDialog")
                    .font(.subheadline)
                    .foregroundStyle(Color.enrolLlamaLaunchSubtitle)

                VStack(spacing: 16) {
                    Button {
                        config.applyPlaceholders()
                        showMainWindow = true
                    } label: {
                        Label("Create New", systemImage: "doc.badge.plus")
                            .frame(width: 220)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(Color.enrolLlamaPurple)

                    Button {
                        openFile()
                    } label: {
                        Label("Open File", systemImage: "folder")
                            .frame(width: 220)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .tint(Color.enrolLlamaPurple)
                }
                .padding(.top, 12)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .alert("Load Error", isPresented: Binding(
            get: { loadError != nil },
            set: { if !$0 { loadError = nil } }
        )) {
            Button("OK", role: .cancel) { loadError = nil }
        } message: {
            Text(loadError ?? "")
        }
    }

    /// Logo image from app bundle (same as ContentView header).
    private var logoImage: some View {
        Group {
            if let img = NSImage(named: "Logo") ?? loadBundledImage("Logo") {
                Image(nsImage: img)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else {
                Image(systemName: "doc.badge.gearshape")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .foregroundStyle(Color.enrolLlamaLaunchSubtitle)
            }
        }
    }

    private func loadBundledImage(_ name: String) -> NSImage? {
        guard let url = Bundle.module.url(forResource: name, withExtension: "png"),
              let image = NSImage(contentsOf: url) else { return nil }
        return image
    }

    /// Present native open panel and load selected file.
    private func openFile() {
        FilePanelHelper.openFile { selectedUrl in
            DispatchQueue.main.async {
                guard let selectedUrl else { return }
                do {
                    try config.loadFrom(url: selectedUrl)
                    showMainWindow = true
                } catch {
                    loadError = error.localizedDescription
                }
            }
        }
    }
}
