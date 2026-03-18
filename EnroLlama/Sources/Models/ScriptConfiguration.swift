import Foundation

/// Central model holding all configuration for script generation.
/// Mirrors the structure of betaEnrollama.sh.
@MainActor
final class ScriptConfiguration: ObservableObject {

    // MARK: - Setup Check

    @Published var setupCompleteMessage = "--Initial macOS setup complete.--"

    // MARK: - Variables

    @Published var dialogPath = "/usr/local/bin/dialog"
    @Published var dialogCommandFile = "/var/tmp/dialog.log"
    @Published var dialogIcon = "/usr/local/jamf/vanta-service-icon.png"
    @Published var dialogInitialTitle = "Vanta Computer Setup"
    @Published var dialogMessage = "Hi $userFirst! \\n\\nYour Vanta computer is downloading necessary policies and will restart once it's complete. \\n\\n**Please** plug in the charger to avoid the computer from shutting down.\\n\\nㅤ"

    // MARK: - System Checks

    @Published var jamfInstallEvent = "install-swiftdialog"
    @Published var systemCheckSleep = 3

    // MARK: - Main Dialog

    @Published var dialogSteps: [String] = [
        "Registering Computer",
        "Installing Apps",
        "Vanta-fying Your Mac",
        "Finishing Up"
    ]
    @Published var mainDialogBlurScreen = true
    @Published var mainDialogQuitKey = "v"
    @Published var mainDialogHeight = 475
    @Published var mainDialogButton1Text = "Installing..."
    @Published var mainDialogButton1Disabled = true
    @Published var mainDialogMessageFont = "size=20"

    // MARK: - Script Helpers (dialogFinalise)

    @Published var finalProgressText = "Setup Complete"
    @Published var finalEchoMessage = "----FIN----"

    // MARK: - Step 1: Email Dialog

    @Published var step1Title = "Vanta Email Needed"
    @Published var step1Message = "To register this computer, please enter your Vanta email address.\\n\\n New hires can find their email address in the welcome email from the People team."
    @Published var step1Button1Text = "OK"
    @Published var step1Width = 600
    @Published var step1Height = 300
    @Published var step1Icon = "/usr/local/jamf/vanta-icon.png"
    @Published var step1TextFieldLabel = "Vanta Email"
    @Published var step1EmailRegex = "^[a-zA-Z0-9._%+-]+@vanta\\.com$"
    @Published var step1RegexError = "Improper email format. New hires can find their email address in the welcome email from the People team."

    // MARK: - Step 2

    @Published var step2EchoMessage = "--Finishing initial installions--"
    @Published var step2Sleep = 120
    @Published var step2ChromeJamfEvent = "install_google_chrome"

    // MARK: - Step 3: Jamf Policies

    @Published var step3JamfEvents: [String] = ["set-desktop", "set-apps", "set-dock", "set-user-icon"]

    // MARK: - Step 4: Restart Dialog

    @Published var step4Width = 600
    @Published var step4Height = 300
    @Published var step4Button1Text = "Restart"
    @Published var step4Button2Text = "Onboarding"
    @Published var step4Title = "Setup Complete"
    @Published var step4Timer = 120
    @Published var step4Message = "Almost there $userFirst! Your computer has finished its setup and requires a restart. \\n\\nPlease restart your computer unless you're onboarding with IT."
    @Published var step4Icon = "/usr/local/jamf/vanta-service-icon.png"
    @Published var step4RestartDialogWidth = 400
    @Published var step4RestartDialogHeight = 150
    @Published var step4RestartDialogTimer = 60
    @Published var step4RestartDialogMessage = "Your computer will restart in:"

    // MARK: - Placeholders

    /// Fills config with placeholder text for a new file.
    func applyPlaceholders() {
        setupCompleteMessage = "[Echo message when Setup Assistant completes, e.g. --Initial macOS setup complete.--]"
        dialogPath = "[Path to dialog binary, e.g. /usr/local/bin/dialog]"
        dialogCommandFile = "[Path for dialog command log, e.g. /var/tmp/dialog.log]"
        dialogIcon = "[Path to main dialog icon image, e.g. /usr/local/jamf/vanta-service-icon.png]"
        dialogInitialTitle = "[Main dialog window title]"
        dialogMessage = "[Main dialog message. Use $userFirst for the user's first name. Use \\n for line breaks.]"
        jamfInstallEvent = "[Jamf policy event name for installing swiftDialog, e.g. install-swiftdialog]"
        systemCheckSleep = 3
        dialogSteps = [
            "[Step 1 label, e.g. Registering Computer]",
            "[Step 2 label, e.g. Installing Apps]",
            "[Step 3 label, e.g. Vanta-fying Your Mac]",
            "[Step 4 label, e.g. Finishing Up]"
        ]
        mainDialogBlurScreen = true
        mainDialogQuitKey = "v"
        mainDialogHeight = 475
        mainDialogButton1Text = "[Button text, e.g. Installing...]"
        mainDialogButton1Disabled = true
        mainDialogMessageFont = "size=20"
        finalProgressText = "[Final progress text, e.g. Setup Complete]"
        finalEchoMessage = "[Final echo, e.g. ----FIN----]"
        step1Title = "[Email dialog title, e.g. Vanta Email Needed]"
        step1Message = "[Email dialog message. Use \\n for line breaks.]"
        step1Button1Text = "[Button text, e.g. OK]"
        step1Width = 600
        step1Height = 300
        step1Icon = "[Path to email dialog icon]"
        step1TextFieldLabel = "[Text field label, e.g. Vanta Email]"
        step1EmailRegex = "[Regex for email validation, e.g. ^[a-zA-Z0-9._%+-]+@vanta\\.com$]"
        step1RegexError = "[Error message shown when regex fails]"
        step2EchoMessage = "[Echo during initial install, e.g. --Finishing initial installations--]"
        step2Sleep = 120
        step2ChromeJamfEvent = "[Jamf event for Chrome install, e.g. install_google_chrome]"
        step3JamfEvents = [
            "[Jamf event 1, e.g. set-desktop]",
            "[Jamf event 2, e.g. set-apps]",
            "[Jamf event 3, e.g. set-dock]",
            "[Jamf event 4, e.g. set-user-icon]"
        ]
        step4Width = 600
        step4Height = 300
        step4Button1Text = "[Restart button text, e.g. Restart]"
        step4Button2Text = "[Skip button text, e.g. Onboarding]"
        step4Title = "[Restart dialog title, e.g. Setup Complete]"
        step4Timer = 120
        step4Message = "[Restart dialog message. Use $userFirst for name. Use \\n for line breaks.]"
        step4Icon = "[Path to restart dialog icon]"
        step4RestartDialogWidth = 400
        step4RestartDialogHeight = 150
        step4RestartDialogTimer = 60
        step4RestartDialogMessage = "[Countdown message, e.g. Your computer will restart in:]"
    }

    // MARK: - Save/Load

    func exportToFileFormat() -> ConfigFileFormat {
        ConfigFileFormat(
            setupCompleteMessage: setupCompleteMessage,
            dialogPath: dialogPath,
            dialogCommandFile: dialogCommandFile,
            dialogIcon: dialogIcon,
            dialogInitialTitle: dialogInitialTitle,
            dialogMessage: dialogMessage,
            jamfInstallEvent: jamfInstallEvent,
            systemCheckSleep: systemCheckSleep,
            dialogSteps: dialogSteps,
            mainDialogBlurScreen: mainDialogBlurScreen,
            mainDialogQuitKey: mainDialogQuitKey,
            mainDialogHeight: mainDialogHeight,
            mainDialogButton1Text: mainDialogButton1Text,
            mainDialogButton1Disabled: mainDialogButton1Disabled,
            mainDialogMessageFont: mainDialogMessageFont,
            finalProgressText: finalProgressText,
            finalEchoMessage: finalEchoMessage,
            step1Title: step1Title,
            step1Message: step1Message,
            step1Button1Text: step1Button1Text,
            step1Width: step1Width,
            step1Height: step1Height,
            step1Icon: step1Icon,
            step1TextFieldLabel: step1TextFieldLabel,
            step1EmailRegex: step1EmailRegex,
            step1RegexError: step1RegexError,
            step2EchoMessage: step2EchoMessage,
            step2Sleep: step2Sleep,
            step2ChromeJamfEvent: step2ChromeJamfEvent,
            step3JamfEvents: step3JamfEvents,
            step4Width: step4Width,
            step4Height: step4Height,
            step4Button1Text: step4Button1Text,
            step4Button2Text: step4Button2Text,
            step4Title: step4Title,
            step4Timer: step4Timer,
            step4Message: step4Message,
            step4Icon: step4Icon,
            step4RestartDialogWidth: step4RestartDialogWidth,
            step4RestartDialogHeight: step4RestartDialogHeight,
            step4RestartDialogTimer: step4RestartDialogTimer,
            step4RestartDialogMessage: step4RestartDialogMessage
        )
    }

    /// Load configuration from a file URL (.sh or .enrolllama/.json).
    func loadFrom(url: URL) throws {
        let didStartAccess = url.startAccessingSecurityScopedResource()
        defer { if didStartAccess { url.stopAccessingSecurityScopedResource() } }

        let fileData: Data
        do {
            fileData = try Data(contentsOf: url)
        } catch {
            throw NSError(domain: "EnrolLlama", code: -1, userInfo: [NSLocalizedDescriptionKey: "Could not read file: \(error.localizedDescription)"])
        }

        let fileExtension = url.pathExtension.lowercased()
        if fileExtension == "enrolllama" || fileExtension == "json" {
            let decoder = JSONDecoder()
            let fileConfig = try decoder.decode(ConfigFileFormat.self, from: fileData)
            applyFromFileFormat(fileConfig)
        } else {
            guard let scriptContent = String(data: fileData, encoding: .utf8) else {
                throw NSError(domain: "EnrolLlama", code: -1, userInfo: [NSLocalizedDescriptionKey: "Could not decode file as UTF-8"])
            }
            guard let parsedConfig = ScriptParser(script: scriptContent).parse() else {
                throw NSError(domain: "EnrolLlama", code: -1, userInfo: [NSLocalizedDescriptionKey: "Could not parse script format"])
            }
            applyFromFileFormat(parsedConfig)
        }
    }

    /// Apply values from a ConfigFileFormat (from JSON or parsed script).
    func applyFromFileFormat(_ fileConfig: ConfigFileFormat) {
        setupCompleteMessage = fileConfig.setupCompleteMessage
        dialogPath = fileConfig.dialogPath
        dialogCommandFile = fileConfig.dialogCommandFile
        dialogIcon = fileConfig.dialogIcon
        dialogInitialTitle = fileConfig.dialogInitialTitle
        dialogMessage = fileConfig.dialogMessage
        jamfInstallEvent = fileConfig.jamfInstallEvent
        systemCheckSleep = fileConfig.systemCheckSleep
        dialogSteps = fileConfig.dialogSteps
        mainDialogBlurScreen = fileConfig.mainDialogBlurScreen
        mainDialogQuitKey = fileConfig.mainDialogQuitKey
        mainDialogHeight = fileConfig.mainDialogHeight
        mainDialogButton1Text = fileConfig.mainDialogButton1Text
        mainDialogButton1Disabled = fileConfig.mainDialogButton1Disabled
        mainDialogMessageFont = fileConfig.mainDialogMessageFont
        finalProgressText = fileConfig.finalProgressText
        finalEchoMessage = fileConfig.finalEchoMessage
        step1Title = fileConfig.step1Title
        step1Message = fileConfig.step1Message
        step1Button1Text = fileConfig.step1Button1Text
        step1Width = fileConfig.step1Width
        step1Height = fileConfig.step1Height
        step1Icon = fileConfig.step1Icon
        step1TextFieldLabel = fileConfig.step1TextFieldLabel
        step1EmailRegex = fileConfig.step1EmailRegex
        step1RegexError = fileConfig.step1RegexError
        step2EchoMessage = fileConfig.step2EchoMessage
        step2Sleep = fileConfig.step2Sleep
        step2ChromeJamfEvent = fileConfig.step2ChromeJamfEvent
        step3JamfEvents = fileConfig.step3JamfEvents
        step4Width = fileConfig.step4Width
        step4Height = fileConfig.step4Height
        step4Button1Text = fileConfig.step4Button1Text
        step4Button2Text = fileConfig.step4Button2Text
        step4Title = fileConfig.step4Title
        step4Timer = fileConfig.step4Timer
        step4Message = fileConfig.step4Message
        step4Icon = fileConfig.step4Icon
        step4RestartDialogWidth = fileConfig.step4RestartDialogWidth
        step4RestartDialogHeight = fileConfig.step4RestartDialogHeight
        step4RestartDialogTimer = fileConfig.step4RestartDialogTimer
        step4RestartDialogMessage = fileConfig.step4RestartDialogMessage
    }
}
