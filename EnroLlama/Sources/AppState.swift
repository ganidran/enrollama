import SwiftUI

/// App-level UI state used by menu commands and coordinators.
/// ObservableObject ensures commands can reliably trigger SwiftUI updates.
@MainActor
final class AppState: ObservableObject {
    /// Show main editor (true) or launch screen (false).
    @Published var showMainWindow = false

    /// User has unsaved changes.
    @Published var isDirty = false

    /// Loading a file in progress (e.g. parsing).
    @Published var isLoading = false

    /// Show "discard unsaved changes?" confirmation when opening another file.
    @Published var showOpenConfirmation = false

    /// Error message when load fails.
    @Published var loadError: String?
}
