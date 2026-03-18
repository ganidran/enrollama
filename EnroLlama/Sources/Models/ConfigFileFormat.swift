import Foundation

/// Codable format for saving/loading EnroLlama project files (.enrolllama).
/// Used by "Save" (config) and "Open" (JSON).
struct ConfigFileFormat: Codable {
    var setupCompleteMessage: String
    var dialogPath: String
    var dialogCommandFile: String
    var dialogIcon: String
    var dialogInitialTitle: String
    var dialogMessage: String
    var jamfInstallEvent: String
    var systemCheckSleep: Int
    var dialogSteps: [String]
    var mainDialogBlurScreen: Bool
    var mainDialogQuitKey: String
    var mainDialogHeight: Int
    var mainDialogButton1Text: String
    var mainDialogButton1Disabled: Bool
    var mainDialogMessageFont: String
    var finalProgressText: String
    var finalEchoMessage: String
    var step1Title: String
    var step1Message: String
    var step1Button1Text: String
    var step1Width: Int
    var step1Height: Int
    var step1Icon: String
    var step1TextFieldLabel: String
    var step1EmailRegex: String
    var step1RegexError: String
    var step2EchoMessage: String
    var step2Sleep: Int
    var step2ChromeJamfEvent: String
    var step3JamfEvents: [String]
    var step4Width: Int
    var step4Height: Int
    var step4Button1Text: String
    var step4Button2Text: String
    var step4Title: String
    var step4Timer: Int
    var step4Message: String
    var step4Icon: String
    var step4RestartDialogWidth: Int
    var step4RestartDialogHeight: Int
    var step4RestartDialogTimer: Int
    var step4RestartDialogMessage: String
}
