import Foundation

/// Parses betaEnrollama.sh and extracts configuration using regex patterns.
struct ScriptParser {
    let script: String

    /// Parse script and return ConfigFileFormat, or nil if not a valid script.
    func parse() -> ConfigFileFormat? {
        let normalizedScript = script
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        guard normalizedScript.contains("#!/bin/bash") || normalizedScript.contains("dialog=") else { return nil }

        var config = defaultConfig()

        // Extract dialog variable assignments: var="value"
        for line in normalizedScript.components(separatedBy: .newlines) {
            let trimmedLine = line.trimmingCharacters(in: .whitespaces)
            if let (key, value) = parseAssignment(trimmedLine) {
                switch key {
                case "dialog": config.dialogPath = value
                case "dialogCommandFile": config.dialogCommandFile = value
                case "dialogIcon": config.dialogIcon = value
                case "dialogInitialTitle": config.dialogInitialTitle = value
                case "dialogMessage": config.dialogMessage = value.replacingOccurrences(of: "\n", with: "\\n")
                default: break
                }
            }
        }

        // Setup message: --...setup complete...--
        if let matchedText = firstMatch(#"--([^-]*[Ss]etup [Cc]omplete[^-]*)--"#, in: normalizedScript) {
            config.setupCompleteMessage = "--\(matchedText)--"
        }

        // Jamf policy events
        if let matchedValue = firstMatch(#"jamf policy -event (install[-_]?swiftdialog)"#, in: normalizedScript) {
            config.jamfInstallEvent = matchedValue
        }
        if let matchedValue = firstMatch(#"jamf policy -event (install_google_chrome)"#, in: normalizedScript) {
            config.step2ChromeJamfEvent = matchedValue
        }

        // Sleep values
        if let matchedValue = firstMatch(#"sleep (\d+)"#, in: normalizedScript), let parsedInt = Int(matchedValue), parsedInt <= 60 {
            config.systemCheckSleep = parsedInt
        }
        if normalizedScript.contains("sleep 120") { config.step2Sleep = 120 }

        // Dialog steps array
        if let parsedSteps = parseDialogSteps(normalizedScript) { config.dialogSteps = parsedSteps }

        // Main dialog options (dialogCmd)
        if let matchedValue = firstMatch(#"--quitkey ([a-zA-Z0-9]+)"#, in: normalizedScript) { config.mainDialogQuitKey = matchedValue }
        if let matchedValue = firstMatch(#"\"--height (\d+)\""#, in: normalizedScript), let height = Int(matchedValue) { config.mainDialogHeight = height }
        else if let matchedValue = firstMatch(#"--height (\d+)"#, in: normalizedScript), let height = Int(matchedValue) { config.mainDialogHeight = height }
        if let matchedValue = firstMatch(#"--button1text \\\"([^\"]+)\\\""#, in: normalizedScript) { config.mainDialogButton1Text = matchedValue }
        if config.mainDialogButton1Text.isEmpty, let matchedValue = firstMatch(#"--button1text \"([^\"]+)\""#, in: normalizedScript) { config.mainDialogButton1Text = matchedValue }
        if let matchedValue = firstMatch(#"--messagefont (size=\d+)"#, in: normalizedScript) { config.mainDialogMessageFont = matchedValue }
        if normalizedScript.contains("--blurscreen") { config.mainDialogBlurScreen = true }
        if normalizedScript.contains("--button1disabled") { config.mainDialogButton1Disabled = true }

        if let matchedValue = firstMatch(#"progresstext: ([^\s]+)"#, in: normalizedScript) { config.finalProgressText = matchedValue }
        if normalizedScript.contains("----FIN----") { config.finalEchoMessage = "----FIN----" }

        // Step 2 echo
        if let matchedValue = firstMatch(#"--Finishing ([^-]+)--"#, in: normalizedScript) {
            config.step2EchoMessage = "--\(matchedValue)--"
        }

        // Step 3 jamf events (filter known ones)
        let step3Events = allMatches(#"jamf policy -event ([a-zA-Z0-9_-]+)"#, in: normalizedScript)
            .filter { ["set-desktop", "set-apps", "set-dock", "set-user-icon"].contains($0) }
        if !step3Events.isEmpty { config.step3JamfEvents = step3Events }

        // Step 1: email dialog
        if let matchedValue = firstMatch(#"--title \"([^\"]+)\"[\s\S]*?--textfield \"Vanta Email\""#, in: normalizedScript, dotAll: true) { config.step1Title = matchedValue }
        if let matchedValue = firstMatch(#"--message \"([^\"]+)\"[\s\S]*?--textfield \"Vanta Email\""#, in: normalizedScript, dotAll: true) {
            config.step1Message = matchedValue.replacingOccurrences(of: "\n", with: "\\n")
        }
        if let matchedValue = firstMatch(#"--button1text \"([^\"]+)\"[\s\S]*?--textfield \"Vanta Email\""#, in: normalizedScript, dotAll: true) { config.step1Button1Text = matchedValue }
        if normalizedScript.contains("--textfield \"Vanta Email\"") { config.step1TextFieldLabel = "Vanta Email" }
        if let matchedValue = firstMatch(#"regex=\"([^\"]+)\""#, in: normalizedScript) { config.step1EmailRegex = matchedValue }
        if let matchedValue = firstMatch(#"regexerror=\"([^\"]+)\""#, in: normalizedScript) { config.step1RegexError = matchedValue }
        if let matchedValue = firstMatch(#"--width (\d+) --height (\d+)"#, in: normalizedScript) {
            let parts = matchedValue.split(separator: " ")
            if parts.count >= 2, let width = Int(parts[0]), let height = Int(parts[1]), width == 600 {
                config.step1Width = width
                config.step1Height = height
            }
        }
        for iconPath in allMatches(#"--icon ([^\s\\]+)"#, in: normalizedScript) {
            if iconPath.contains("vanta") && iconPath.contains("icon") && !iconPath.contains("service") {
                config.step1Icon = iconPath
                break
            }
        }

        // Step 4: restart dialog
        if let matchedValue = firstMatch(#"--title \"Setup Complete\"[\s\S]*?--message \"([^\"]+)\""#, in: normalizedScript, dotAll: true) {
            config.step4Message = matchedValue.replacingOccurrences(of: "\n", with: "\\n")
        }
        if let matchedValue = firstMatch(#"--title \"Setup Complete\"[\s\S]*?--button1text \"([^\"]+)\""#, in: normalizedScript, dotAll: true) { config.step4Button1Text = matchedValue }
        if let matchedValue = firstMatch(#"--title \"Setup Complete\"[\s\S]*?--button2text \"([^\"]+)\""#, in: normalizedScript, dotAll: true) { config.step4Button2Text = matchedValue }
        if let matchedValue = firstMatch(#"--title \"Setup Complete\"[\s\S]*?--timer (\d+)"#, in: normalizedScript, dotAll: true), let timerValue = Int(matchedValue) { config.step4Timer = timerValue }
        if let matchedValue = firstMatch(#"--width (\d+)[\s\S]*?--title \"Setup Complete\""#, in: normalizedScript, dotAll: true), let width = Int(matchedValue) { config.step4Width = width }
        if let matchedValue = firstMatch(#"--height (\d+)[\s\S]*?--title \"Setup Complete\""#, in: normalizedScript, dotAll: true), let height = Int(matchedValue) { config.step4Height = height }
        for iconPath in allMatches(#"--icon ([^\s\\]+)"#, in: normalizedScript) {
            if iconPath.contains("vanta") && iconPath.contains("service") { config.step4Icon = iconPath; break }
        }

        // Step 4 restart countdown dialog
        if let matchedValue = firstMatch(#"--title \"Restarting\"[\s\S]*?--message \"([^\"]+)\""#, in: normalizedScript, dotAll: true) { config.step4RestartDialogMessage = matchedValue }
        if let matchedValue = firstMatch(#"--title \"Restarting\"[\s\S]*?--width (\d+)"#, in: normalizedScript, dotAll: true), let width = Int(matchedValue) { config.step4RestartDialogWidth = width }
        if let matchedValue = firstMatch(#"--title \"Restarting\"[\s\S]*?--height (\d+)"#, in: normalizedScript, dotAll: true), let height = Int(matchedValue) { config.step4RestartDialogHeight = height }
        if let matchedValue = firstMatch(#"--title \"Restarting\"[\s\S]*?--timer (\d+)"#, in: normalizedScript, dotAll: true), let timerValue = Int(matchedValue) { config.step4RestartDialogTimer = timerValue }

        return config
    }

    /// Parse "key=value" assignment (for dialog vars).
    private func parseAssignment(_ line: String) -> (String, String)? {
        guard let equalsIndex = line.firstIndex(of: "="),
              line.hasPrefix("dialog") || line.hasPrefix("dialogCommandFile") || line.hasPrefix("dialogIcon") || line.hasPrefix("dialogInitialTitle") || line.hasPrefix("dialogMessage") else { return nil }
        let key = String(line[..<equalsIndex].trimmingCharacters(in: .whitespaces))
        var value = String(line[line.index(after: equalsIndex)...])
        value = value.trimmingCharacters(in: .whitespaces)
        if value.hasPrefix("\"") && value.hasSuffix("\"") { value = String(value.dropFirst().dropLast()) }
        return (key, value)
    }

    /// Extract dialogSteps array from script.
    private func parseDialogSteps(_ scriptText: String) -> [String]? {
        guard let startRange = scriptText.range(of: "dialogSteps=(") else { return nil }
        let afterStart = scriptText[startRange.upperBound...]
        guard let endRange = afterStart.range(of: ")") else { return nil }
        let blockContent = String(afterStart[..<endRange.lowerBound])
        var steps: [String] = []
        for line in blockContent.components(separatedBy: .newlines) {
            var trimmedStep = line.trimmingCharacters(in: .whitespaces)
            if trimmedStep.hasPrefix("\"") && trimmedStep.hasSuffix("\"") { trimmedStep = String(trimmedStep.dropFirst().dropLast()) }
            if trimmedStep.hasPrefix("\\\"") && trimmedStep.hasSuffix("\\\"") { trimmedStep = String(trimmedStep.dropFirst(2).dropLast(2)) }
            trimmedStep = trimmedStep.trimmingCharacters(in: .whitespaces)
            if !trimmedStep.isEmpty && !trimmedStep.contains("${") { steps.append(trimmedStep) }
        }
        return steps.isEmpty ? nil : steps
    }

    /// First capture group from regex, or nil.
    private func firstMatch(_ pattern: String, in sourceString: String, dotAll: Bool = false) -> String? {
        let regexPattern = dotAll ? "(?s)" + pattern : pattern
        guard let regex = try? NSRegularExpression(pattern: regexPattern),
              let match = regex.firstMatch(in: sourceString, range: NSRange(sourceString.startIndex..., in: sourceString)),
              match.numberOfRanges > 1,
              let range = Range(match.range(at: 1), in: sourceString) else { return nil }
        return String(sourceString[range])
    }

    /// All capture groups from regex.
    private func allMatches(_ pattern: String, in sourceString: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        return regex.matches(in: sourceString, range: NSRange(sourceString.startIndex..., in: sourceString)).compactMap { match -> String? in
            guard match.numberOfRanges > 1, let range = Range(match.range(at: 1), in: sourceString) else { return nil }
            return String(sourceString[range])
        }
    }

    /// Default config values.
    private func defaultConfig() -> ConfigFileFormat {
        ConfigFileFormat(
            setupCompleteMessage: "--Initial macOS setup complete.--",
            dialogPath: "/usr/local/bin/dialog",
            dialogCommandFile: "/var/tmp/dialog.log",
            dialogIcon: "/usr/local/jamf/vanta-service-icon.png",
            dialogInitialTitle: "Vanta Computer Setup",
            dialogMessage: "Hi $userFirst! \\n\\nYour Vanta computer is downloading necessary policies and will restart once it's complete. \\n\\n**Please** plug in the charger to avoid the computer from shutting down.\\n\\nㅤ",
            jamfInstallEvent: "install-swiftdialog",
            systemCheckSleep: 3,
            dialogSteps: ["Registering Computer", "Installing Apps", "Vanta-fying Your Mac", "Finishing Up"],
            mainDialogBlurScreen: true,
            mainDialogQuitKey: "v",
            mainDialogHeight: 475,
            mainDialogButton1Text: "Installing...",
            mainDialogButton1Disabled: true,
            mainDialogMessageFont: "size=20",
            finalProgressText: "Setup Complete",
            finalEchoMessage: "----FIN----",
            step1Title: "Vanta Email Needed",
            step1Message: "To register this computer, please enter your Vanta email address.\\n\\n New hires can find their email address in the welcome email from the People team.",
            step1Button1Text: "OK",
            step1Width: 600,
            step1Height: 300,
            step1Icon: "/usr/local/jamf/vanta-icon.png",
            step1TextFieldLabel: "Vanta Email",
            step1EmailRegex: "^[a-zA-Z0-9._%+-]+@vanta\\.com$",
            step1RegexError: "Improper email format. New hires can find their email address in the welcome email from the People team.",
            step2EchoMessage: "--Finishing initial installions--",
            step2Sleep: 120,
            step2ChromeJamfEvent: "install_google_chrome",
            step3JamfEvents: ["set-desktop", "set-apps", "set-dock", "set-user-icon"],
            step4Width: 600,
            step4Height: 300,
            step4Button1Text: "Restart",
            step4Button2Text: "Onboarding",
            step4Title: "Setup Complete",
            step4Timer: 120,
            step4Message: "Almost there $userFirst! Your computer has finished its setup and requires a restart. \\n\\nPlease restart your computer unless you're onboarding with IT.",
            step4Icon: "/usr/local/jamf/vanta-service-icon.png",
            step4RestartDialogWidth: 400,
            step4RestartDialogHeight: 150,
            step4RestartDialogTimer: 60,
            step4RestartDialogMessage: "Your computer will restart in:"
        )
    }
}
