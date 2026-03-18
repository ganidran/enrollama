import SwiftUI
import AppKit

/// TextField that enforces left-aligned text on macOS (SwiftUI's TextField often renders right-aligned in Forms).
struct LeftAlignedTextField: NSViewRepresentable {
    let placeholder: String
    @Binding var text: String

    init(_ placeholder: String, text: Binding<String>) {
        self.placeholder = placeholder
        self._text = text
    }

    func makeNSView(context: Context) -> NSTextField {
        let textField = NSTextField()
        textField.placeholderString = placeholder
        textField.stringValue = text
        textField.alignment = .left
        textField.isBordered = true
        textField.bezelStyle = .roundedBezel
        textField.backgroundColor = .enrolLlamaTint
        textField.drawsBackground = true
        textField.delegate = context.coordinator
        return textField
    }

    func updateNSView(_ nsView: NSTextField, context: Context) {
        nsView.placeholderString = placeholder
        if nsView.stringValue != text {
            nsView.stringValue = text
        }
        nsView.alignment = .left
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, NSTextFieldDelegate {
        var parent: LeftAlignedTextField

        init(_ parent: LeftAlignedTextField) {
            self.parent = parent
        }

        func controlTextDidChange(_ notification: Notification) {
            guard let textField = notification.object as? NSTextField else { return }
            parent.text = textField.stringValue
        }
    }
}

// MARK: - Number Field

/// Left-aligned TextField for integer values.
struct LeftAlignedNumberField: NSViewRepresentable {
    let placeholder: String
    @Binding var value: Int

    init(_ placeholder: String, value: Binding<Int>) {
        self.placeholder = placeholder
        self._value = value
    }

    func makeNSView(context: Context) -> NSTextField {
        let textField = NSTextField()
        textField.placeholderString = placeholder
        textField.stringValue = "\(value)"
        textField.alignment = .left
        textField.isBordered = true
        textField.bezelStyle = .roundedBezel
        textField.backgroundColor = .enrolLlamaTint
        textField.drawsBackground = true
        textField.delegate = context.coordinator
        return textField
    }

    func updateNSView(_ nsView: NSTextField, context: Context) {
        nsView.placeholderString = placeholder
        let stringValue = "\(value)"
        if nsView.stringValue != stringValue {
            nsView.stringValue = stringValue
        }
        nsView.alignment = .left
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, NSTextFieldDelegate {
        var parent: LeftAlignedNumberField

        init(_ parent: LeftAlignedNumberField) {
            self.parent = parent
        }

        func controlTextDidChange(_ notification: Notification) {
            guard let textField = notification.object as? NSTextField else { return }
            parent.value = Int(textField.stringValue) ?? 0
        }
    }
}
