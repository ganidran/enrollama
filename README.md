<p align="center">
  <img src="EnroLlama/Sources/Assets/Logo.png" alt="EnroLlama logo" width="200"/>
</p>

<div align="center">

# EnroLlama (beta)

</div>

**GitHub:** [github.com/ganidran/enrollama](https://github.com/ganidran/enrollama)

- **`EnroLlama/`** — macOS app (Swift) to build `betaEnrollama.sh` enrollment scripts. See [EnroLlama/README.md](EnroLlama/README.md).
- **`swiftDialog-main/`** — swiftDialog reference (upstream-style copy).
- **`betaEnrollama.sh`** — generated-style enrollment shell script.

---

## Clone & build EnroLlama

```bash
cd EnroLlama
./build.sh
open EnroLlama.app
```

Or open `EnroLlama/Package.swift` in Xcode.

---

## How to use the app (EnroLlama)

EnroLlama is a visual editor for building swiftDialog-based enrollment scripts (e.g. for Vanta/Jamf). You configure options in tabs, save your work as a project file, and export a single `.sh` script to run during device enrollment.

### Getting started

1. **Build and open the app** (see above), or use a packaged copy (e.g. `EnroLlama-v1.0.0.zip` from `EnroLlama/package.sh`).
2. **Start from scratch or from existing files:**
   - **New flow:** Use **Open** and open an existing `betaEnrollama.sh` (or similar) to load its settings into the app, then tweak and re-export. Or start with a blank config and fill in the tabs (see below).
   - **Saved project:** Use **Open** and choose a `.enrolllama` file to continue editing.

### Main workflow

| Action | What it does |
|--------|----------------|
| **Open** (⌘O) | Load a `.sh` script or a `.enrolllama` project file. Loading `.sh` parses it and fills the tabs so you can edit and re-export. |
| **Save** (⌘S) | Save the current configuration as a `.enrolllama` file (JSON). Use this to keep your work and come back later. |
| **Export** (⌘⇧E) | Generate the final `betaEnrollama.sh` (or whatever path you choose). This is the script you deploy (e.g. in Jamf) for enrollment. |

You can **Save** often and **Export** when you’re ready to test or deploy the script.

### Tabs overview

The app has five tabs. Fill these in to match your environment (paths, Jamf policy events, messages, etc.).

| Tab | What to set |
|-----|-------------|
| **Setup Check** | Message and behavior for “wait for Setup Assistant to finish.” The generated script will loop until the setup assistant is done, then continue. |
| **Variables** | Paths and copy: path to `dialog`, command file, icon path, initial dialog title, and the main “Installing…” message (supports `$userFirst` and simple markdown). |
| **System Checks** | e.g. Jamf policy event to install/update swiftDialog, and a short sleep so the system is ready before showing dialogs. |
| **Main Dialog** | The full-screen “Installing…” dialog: step labels (e.g. “Registering Computer”, “Installing Apps”), blur screen, quit key, size, button text, and message font. These steps are shown as a list while the script runs. |
| **Enrollment Steps** | The actual flow: (1) Email prompt (title, message, validation regex, icon), (2) initial install sleep and Jamf event (e.g. Chrome), (3) list of Jamf policy events (desktop, apps, dock, user icon, etc.), (4) final “Setup complete” dialog (Restart / Onboarding buttons, timer) and restart countdown. |

Tip: If you already have a working `betaEnrollama.sh`, **Open** it in the app, adjust the tabs to match your branding and policies, then **Export** to a new script path.

### Saving and exporting

- **Save** writes a `.enrolllama` file. It stores all tab values so you can reopen and edit later without touching the shell script.
- **Export** writes the bash script. Pick a destination (e.g. `betaEnrollama.sh` in the repo). The generated script is self-contained and can be run by Jamf or manually (with appropriate permissions and prereqs like swiftDialog and Jamf).

### Using the generated script

1. **Prereqs:** swiftDialog installed (e.g. via Jamf), Jamf (or your MDM) with the policy events you referenced in the app (e.g. `install-swiftdialog`, `install_google_chrome`, `set-desktop`).
2. **Deploy:** Upload or copy the exported `.sh` to the machine (or run from a policy). Run it as root (or with sufficient privileges to run `dialog`, `jamf`, and your policies).
3. **Flow:** The script waits for Setup Assistant to complete, grabs the current user’s name, shows the main “Installing…” dialog, prompts for email (with validation), runs the install sleep and Jamf events, then shows the “Setup complete / Restart” dialog and schedules a restart if the user clicks Restart or the timer expires.

If something doesn’t match your environment (e.g. different domain for email regex, or different Jamf events), change it in the right tab in EnroLlama and **Export** again.
