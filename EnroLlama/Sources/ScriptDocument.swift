import SwiftUI
import UniformTypeIdentifiers

/// File document for exporting bash scripts (.sh).
struct ScriptDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.shellScript, .plainText] }

    var script: String

    init(script: String) {
        self.script = script
    }

    init(configuration: ReadConfiguration) throws {
        guard let fileData = configuration.file.regularFileContents,
              let scriptString = String(data: fileData, encoding: .utf8) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        script = scriptString
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let scriptData = script.data(using: .utf8)!
        return FileWrapper(regularFileWithContents: scriptData)
    }
}
