import SwiftUI
import AppKit

/// Grabs the NSWindow from the SwiftUI view hierarchy and passes it to FilePanelHelper
/// so that NSOpenPanel/NSSavePanel can use beginSheetModal.
struct WindowGrabber: NSViewRepresentable {

    func makeNSView(context: Context) -> some NSView {
        WindowCaptureView()
    }

    func updateNSView(_ nsView: NSViewType, context: Context) {}
}

/// Invisible view that captures its window and stores it in FilePanelHelper.
private final class WindowCaptureView: NSView {
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let capturedWindow = window {
            FilePanelHelper.hostWindow = capturedWindow
        }
    }
}
