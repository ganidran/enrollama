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
--Initial macOS setup complete.--
"

###########################
##### SET VARIABLES ######
###########################

# Grab logged-in user
currentUser=$(stat -f "%Su" /dev/console)

# Get the full name
userFull=$(dscl . -read /Users/"$currentUser" RealName | tr -d '\n' | sed 's/RealName: //')
# Get the first name
userFirst=$(echo "$userFull" | cut -d " " -f 1)
echo "
--Grabbing first name of logged in user: '$userFirst'--
"

# Dialog variables
dialog="/usr/local/bin/dialog"
dialogCommandFile="/var/tmp/dialog.log"
dialogIcon="/usr/local/jamf/vanta-service-icon.png"
dialogInitialTitle="Vanta Computer Setup"
dialogMessage="Hi $userFirst! \n\nYour Vanta computer is downloading necessary policies and will restart once it's complete. \n\n**Please** plug in the charger to avoid the computer from shutting down.\n\nㅤ"

###########################
##### SYSTEM CHECKS #######
###########################

# Check if the dialog exists
if [ -e "$dialog" ]
then
    echo "
    --swiftDialog exists. Re-installing...--
    "
    jamf policy -event install-swiftdialog
else
    echo "
    --swiftDialog does not exist. Installing...--
    "
    jamf policy -event install-swiftdialog
fi

# Lag time for system to run
sleep 3

###########################
###### DIALOG STEPS #######
###########################

# Steps for the dialog
dialogSteps=(
    "\"Registering Computer\""
    "\"Installing Apps\""
    "\"Vanta-fying Your Mac\""
    "\"Finishing Up\""
)
dialogStepLength="${#dialogSteps[@]}"
dialogStep=0

# Command to configure the dialog
dialogCmd=(
    "--blurscreen"
    "--quitkey v"
    "--height 475"
    "--button1text \"Installing...\""
    "--button1disabled"
    "--title \"$dialogInitialTitle\""
    "--message \"$dialogMessage\""
    "--messagefont size=20"
    "--icon \"$dialogIcon\""
    "${dialogSteps[@]/#/--listitem }"
)

###########################
###### SETUP SCRIPT #######
###########################

# Function to update the dialog progress
dialogUpdate() {
    echo "$1" >> "$dialogCommandFile"
}

# Function to close the dialog at the end
dialogFinalise() {
    dialogUpdate "progresstext: Setup Complete"
    sleep 1
    dialogUpdate "quit:"
    sleep 1
    echo "
    ----FIN----
    "
    exit 0
}

# Remove any old dialog command file
rm -f "$dialogCommandFile"

# Start the dialog with the steps configured
eval "$dialog" "${dialogCmd[*]}" & sleep 1

# Set up steps
for (( i=0; i<dialogStepLength; i++ )); do
    dialogUpdate "listitem: index: $i, status: pending"
done

###########################
## DO ENROLLMENT THINGS ###
###########################

echo "
----START----
"
############
#  Step 1  #
############
dialogUpdate "listitem: index: $((dialogStep)), status: wait"
    # Window prompting for email
    emailDialogResults=$("${dialog}" \
    --title "Vanta Email Needed" \
    --message "To register this computer, please enter your Vanta email address.\n\n New hires can find their email address in the welcome email from the People team." \
    --button1text "OK" \
    --ontop \
    --width 600 --height 300 \
    --moveable \
    --messagefont size=16 \
    --messageposition center \
    --icon /usr/local/jamf/vanta-icon.png \
    --textfield "Vanta Email",required,regex="^[a-zA-Z0-9._%+-]+@vanta\.com$",regexerror="Improper email format. New hires can find their email address in the welcome email from the People team." \
    --textfieldlivevalidation)
    emailAddress=$(echo "$emailDialogResults" | awk -F' : ' '{print $2}')
    echo "
    --User Vanta email entered--"
    echo "$emailAddress"
    sleep 0.5
dialogUpdate "listitem: index: $((dialogStep++)), status: success"

############
#  Step 2  #
############
dialogUpdate "listitem: index: $((dialogStep)), status: wait"
    # Lag time
    echo "
    --Finishing initial installions--
    "
    sleep 120

    # Install Chrome
    if [ -e /Applications/Google\ Chrome.app ]; then
        echo "
        --Google Chrome exists--
        "
    else
        echo "
        --Google Chrome does not exist. Installing...--
        "
        jamf policy -event install_google_chrome
    fi
    sleep 0.5
dialogUpdate "listitem: index: $((dialogStep++)), status: success"

############
#  Step 3  #
############
dialogUpdate "listitem: index: $((dialogStep)), status: wait"
    # Set Desktop
    jamf policy -event set-desktop
    sleep 0.5
    echo "--Desktop set--
    "

    # Set Default Apps
    jamf policy -event set-apps
    sleep 0.5
    echo "
    --Default apps set--
    "

    # Set Dock
    jamf policy -event set-dock
    sleep 0.5
    echo "
    --Dock set--
    "

    # Set User Icon
    jamf policy -event set-user-icon
    sleep 0.5
    echo "
    --User icon set--
    "
dialogUpdate "listitem: index: $((dialogStep++)), status: success"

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
    $"$dialog" \
    --width 600 --height 300 \
    --button1text "Restart" \
    --button2text "Onboarding" \
    --title "Setup Complete" \
    --timer 120 \
    --message "Almost there $userFirst! Your computer has finished its setup and requires a restart. \n\nPlease restart your computer unless you're onboarding with IT." \
    --icon /usr/local/jamf/vanta-service-icon.png
    dialogResults=$?

        # User input
        if [ "$dialogResults" == "0" ]; then
            echo "
            --User chose to Restart. Restarting...--
            "
            shutdown -r +1 &
            $"$dialog" \
            --width 400 --height 150 \
            --hideicon \
            --alignment center \
            --title "Restarting" \
            --timer 60 \
            --message "Your computer will restart in:" \ &
        elif [ "$dialogResults" == "4" ]; then
            echo "
            --Timer finished without user input. Restarting...--
                "
            shutdown -r +1 &
            $"$dialog" \
            --width 400 --height 150 \
            --hideicon \
            --alignment center \
            --title "Restarting" \
            --timer 60 \
            --message "Your computer will restart in:" \ &
        else
            echo "
            --Restart aborted. User chose 'Onboarding'--
            "
            exit 0
        fi
dialogUpdate "listitem: index: $((dialogStep++)), status: success"

###########################
########## DONE ###########
###########################

sleep 1
dialogFinalise