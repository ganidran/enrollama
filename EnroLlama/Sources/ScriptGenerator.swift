import Foundation

/// Generates betaEnrollama.sh from ScriptConfiguration.
/// Preserves structure, spacing, and comments of the original script.
@MainActor
struct ScriptGenerator {
    let config: ScriptConfiguration

    /// Build full script string.
    func generate() -> String {
        var output = ""

        output += shebangAndSetupCheck()
        output += variables()
        output += systemChecks()
        output += dialogSteps()
        output += setupScript()
        output += enrollmentSteps()
        output += done()

        return output
    }

    // MARK: - Shebang and Setup Check

    private func shebangAndSetupCheck() -> String {
        """
        #!/bin/bash

        ###########################
        ####### SETUP CHECK #######
        ###########################

        # Run script after macOS setup assistant
        while pgrep -x "Setup Assistant" > /dev/null
        do
            sleep 3
        done
        echo "
        \(config.setupCompleteMessage)
        "

        """
    }

    // MARK: - Variables

    private func variables() -> String {
        """

        ###########################
        ##### SET VARIABLES ######
        ###########################

        # Grab logged-in user
        currentUser=$(stat -f "%Su" /dev/console)

        # Get the full name
        userFull=$(dscl . -read /Users/"$currentUser" RealName | tr -d '\\n' | sed 's/RealName: //')
        # Get the first name
        userFirst=$(echo "$userFull" | cut -d " " -f 1)
        echo "
        --Grabbing first name of logged in user: '$userFirst'--
        "

        # Dialog variables
        dialog="\(config.dialogPath)"
        dialogCommandFile="\(config.dialogCommandFile)"
        dialogIcon="\(config.dialogIcon)"
        dialogInitialTitle="\(config.dialogInitialTitle)"
        dialogMessage="\(config.dialogMessage)"

        """
    }

    // MARK: - System Checks

    private func systemChecks() -> String {
        """

        ###########################
        ##### SYSTEM CHECKS #######
        ###########################

        # Check if the dialog exists
        if [ -e "$dialog" ]
        then
            echo "
            --swiftDialog exists. Re-installing...--
            "
            jamf policy -event \(config.jamfInstallEvent)
        else
            echo "
            --swiftDialog does not exist. Installing...--
            "
            jamf policy -event \(config.jamfInstallEvent)
        fi

        # Lag time for system to run
        sleep \(config.systemCheckSleep)

        """
    }

    // MARK: - Dialog Steps

    private func dialogSteps() -> String {
        let stepsFormatted = config.dialogSteps
            .map { "\"\($0)\"" }
            .joined(separator: "\n    ")

        var dialogCmdParts: [String] = []
        if config.mainDialogBlurScreen { dialogCmdParts.append("    \"--blurscreen\"") }
        dialogCmdParts.append("    \"--quitkey \(config.mainDialogQuitKey)\"")
        dialogCmdParts.append("    \"--height \(config.mainDialogHeight)\"")
        dialogCmdParts.append("    \"--button1text \\\"\(config.mainDialogButton1Text)\\\"\"")
        if config.mainDialogButton1Disabled { dialogCmdParts.append("    \"--button1disabled\"") }
        dialogCmdParts.append("    \"--title \\\"$dialogInitialTitle\\\"\"")
        dialogCmdParts.append("    \"--message \\\"$dialogMessage\\\"\"")
        dialogCmdParts.append("    \"--messagefont \(config.mainDialogMessageFont)\"")
        dialogCmdParts.append("    \"--icon \\\"$dialogIcon\\\"\"")
        dialogCmdParts.append("    \"\\${dialogSteps[@]/#/--listitem }\"")

        return """

        ###########################
        ###### DIALOG STEPS #######
        ###########################

        # Steps for the dialog
        dialogSteps=(
            \(stepsFormatted)
        )
        dialogStepLength="\\${#dialogSteps[@]}"
        dialogStep=0

        # Command to configure the dialog
        dialogCmd=(
        \(dialogCmdParts.joined(separator: "\n"))
        )

        """
    }

    // MARK: - Setup Script (dialogUpdate, dialogFinalise)

    private func setupScript() -> String {
        """

        ###########################
        ###### SETUP SCRIPT #######
        ###########################

        # Function to update the dialog progress
        dialogUpdate() {
            echo "$1" >> "$dialogCommandFile"
        }

        # Function to close the dialog at the end
        dialogFinalise() {
            dialogUpdate "progresstext: \(config.finalProgressText)"
            sleep 1
            dialogUpdate "quit:"
            sleep 1
            echo "
            \(config.finalEchoMessage)
            "
            exit 0
        }

        # Remove any old dialog command file
        rm -f "$dialogCommandFile"

        # Start the dialog with the steps configured
        eval "$dialog" "\\${dialogCmd[*]}" & sleep 1

        # Set up steps
        for (( i=0; i<dialogStepLength; i++ )); do
            dialogUpdate "listitem: index: $i, status: pending"
        done

        """
    }

    // MARK: - Enrollment Steps (1–4)

    private func enrollmentSteps() -> String {
        var output = """

        ###########################
        ## DO ENROLLMENT THINGS ###
        ###########################

        echo "
        ----START----
        "

        """

        // Step 1: Email dialog
        output += """

        ############
        #  Step 1  #
        ############

        dialogUpdate "listitem: index: $((dialogStep)), status: wait"
            # Window prompting for email
            emailDialogResults=$("${dialog}" \\
            --title "\(config.step1Title)" \\
            --message "\(config.step1Message)" \\
            --button1text "\(config.step1Button1Text)" \\
            --ontop \\
            --width \(config.step1Width) --height \(config.step1Height) \\
            --moveable \\
            --messagefont size=16 \\
            --messageposition center \\
            --icon \(config.step1Icon) \\
            --textfield "\(config.step1TextFieldLabel)",required,regex="\(config.step1EmailRegex)",regexerror="\(config.step1RegexError)" \\
            --textfieldlivevalidation)
            emailAddress=$(echo "$emailDialogResults" | awk -F' : ' '{print $2}')
            echo "
            --User Vanta email entered--"
            echo "$emailAddress"
            sleep 0.5
        dialogUpdate "listitem: index: $((dialogStep++)), status: success"

        """

        // Step 2: Sleep + Chrome install
        output += """

        ############
        #  Step 2  #
        ############

        dialogUpdate "listitem: index: $((dialogStep)), status: wait"
            # Lag time
            echo "
            \(config.step2EchoMessage)
            "
            sleep \(config.step2Sleep)

            # Install Chrome
            if [ -e /Applications/Google\\ Chrome.app ]; then
                echo "
                --Google Chrome exists--
                "
            else
                echo "
                --Google Chrome does not exist. Installing...--
                "
                jamf policy -event \(config.step2ChromeJamfEvent)
            fi
            sleep 0.5
        dialogUpdate "listitem: index: $((dialogStep++)), status: success"

        """

        // Step 3: Jamf policies
        var step3Lines: [String] = []
        for event in config.step3JamfEvents where !event.isEmpty {
            let (comment, echoFormat): (String, String) = {
                switch event {
                case "set-desktop": return ("Set Desktop", "    echo \"--Desktop set--\n    \"")
                case "set-apps": return ("Set Default Apps", """
                    echo "
                    --Default apps set--
                    "
                    """)
                case "set-dock": return ("Set Dock", """
                    echo "
                    --Dock set--
                    "
                    """)
                case "set-user-icon": return ("Set User Icon", """
                    echo "
                    --User icon set--
                    "
                    """)
                default:
                    let label = event.split(separator: "-").map { $0.capitalized }.joined(separator: " ")
                    return (label, """
                    echo "
                    --\(event) complete--
                    "
                    """)
                }
            }()
            step3Lines.append("""
                # \(comment)
                jamf policy -event \(event)
                sleep 0.5
                \(echoFormat)
            """)
        }
        let step3Block = step3Lines.joined(separator: "\n\n    ")

        output += """

        ############
        #  Step 3  #
        ############

        dialogUpdate "listitem: index: $((dialogStep)), status: wait"
            \(step3Block)
        dialogUpdate "listitem: index: $((dialogStep++)), status: success"

        """

        // Step 4: Restart dialog
        output += """

        ############
        #  Step 4  #
        ############

        dialogUpdate "listitem: index: $((dialogStep)), status: wait"
            # Send the email to Jamf's username
            jamf recon -endUsername "$emailAddress"
            echo "
            --Jamf username set--
            "
            # Restart input window
            echo "
            --Prompting user to restart--
            "
            $"$dialog" \\
            --width \(config.step4Width) --height \(config.step4Height) \\
            --button1text "\(config.step4Button1Text)" \\
            --button2text "\(config.step4Button2Text)" \\
            --title "\(config.step4Title)" \\
            --timer \(config.step4Timer) \\
            --message "\(config.step4Message)" \\
            --icon \(config.step4Icon)
            dialogResults=$?

                # User input
                if [ "$dialogResults" == "0" ]; then
                    echo "
                    --User chose to Restart. Restarting...--
                    "
                    shutdown -r +1 &
                    $"$dialog" \\
                    --width \(config.step4RestartDialogWidth) --height \(config.step4RestartDialogHeight) \\
                    --hideicon \\
                    --alignment center \\
                    --title "Restarting" \\
                    --timer \(config.step4RestartDialogTimer) \\
                    --message "\(config.step4RestartDialogMessage)" \\ &
                elif [ "$dialogResults" == "4" ]; then
                    echo "
                    --Timer finished without user input. Restarting...--
                        "
                    shutdown -r +1 &
                    $"$dialog" \\
                    --width \(config.step4RestartDialogWidth) --height \(config.step4RestartDialogHeight) \\
                    --hideicon \\
                    --alignment center \\
                    --title "Restarting" \\
                    --timer \(config.step4RestartDialogTimer) \\
                    --message "\(config.step4RestartDialogMessage)" \\ &
                else
                    echo "
                    --Restart aborted. User chose 'Onboarding'--
                    "
                    exit 0
                fi
        dialogUpdate "listitem: index: $((dialogStep++)), status: success"

        """

        return output
    }

    // MARK: - Done

    private func done() -> String {
        """

        ###########################
        ########## DONE ###########
        ###########################

        sleep 1
        dialogFinalise
        """
    }
}
