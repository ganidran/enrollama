import AppKit
import UniformTypeIdentifiers

/// Uses native NSOpenPanel/NSSavePanel for reliable file picking on macOS.
/// Uses beginSheetModal when a window is available; falls back to runModal otherwise.
enum FilePanelHelper {

    /// Window to attach sheets to. Set by WindowGrabber when the main view appears.
    static weak var hostWindow: NSWindow?

    /// Best available window for attaching panels (host, key, or first visible).
    private static var targetWindow: NSWindow? {
        hostWindow ?? NSApp.keyWindow ?? NSApp.windows.first { $0.isVisible }
    }

    // MARK: - Open File

    static func openFile(completion: @escaping (URL?) -> Void) {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [
            UTType(filenameExtension: "sh") ?? .plainText,
            UTType(filenameExtension: "enrolllama") ?? .json,
            .json,
            .plainText
        ]
        panel.allowsOtherFileTypes = true

        if let window = targetWindow {
            panel.beginSheetModal(for: window) { response in
                if response == .OK, let selectedUrl = panel.url {
                    _ = selectedUrl.startAccessingSecurityScopedResource()
                    completion(selectedUrl)
                } else {
                    completion(nil)
                }
            }
        } else {
            let response = panel.runModal()
            if response == .OK, let selectedUrl = panel.url {
                _ = selectedUrl.startAccessingSecurityScopedResource()
                completion(selectedUrl)
            } else {
                completion(nil)
            }
        }
    }

    // MARK: - Save Config

    static func saveConfig(completion: @escaping (URL?) -> Void) {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "enrolllama") ?? .json]
        panel.nameFieldStringValue = "EnroLlama-Config.enrolllama"

        if let window = targetWindow {
            panel.beginSheetModal(for: window) { response in
                completion(response == .OK ? panel.url : nil)
            }
        } else {
            let response = panel.runModal()
            completion(response == .OK ? panel.url : nil)
        }
    }

    // MARK: - Save Script

    static func saveScript(completion: @escaping (URL?) -> Void) {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "sh") ?? .plainText]
        panel.nameFieldStringValue = "betaEnrollama.sh"

        if let window = targetWindow {
            panel.beginSheetModal(for: window) { response in
                completion(response == .OK ? panel.url : nil)
            }
        } else {
            let response = panel.runModal()
            completion(response == .OK ? panel.url : nil)
        }
    }
}
