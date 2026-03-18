import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// File document for EnroLlama project files (.enrolllama).
struct ConfigFileDocument: FileDocument {
    static var readableContentTypes: [UTType] {
        [UTType(filenameExtension: "enrolllama") ?? .json, .json]
    }

    var config: ConfigFileFormat

    init(config: ConfigFileFormat) {
        self.config = config
    }

    init(configuration: ReadConfiguration) throws {
        guard let fileData = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let decoder = JSONDecoder()
        config = try decoder.decode(ConfigFileFormat.self, from: fileData)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let encodedData = try encoder.encode(config)
        return FileWrapper(regularFileWithContents: encodedData)
    }
}
