# EnroLlama

A macOS app for building `betaEnrollama.sh` scripts—swiftDialog-based enrollment flows for Vanta.

**Version:** 1.0.0  
**Platform:** macOS 13.0+  
**Use case:** Local/internal deployment

---

## Quick Start

### Run the app (development)

```bash
cd EnroLlama
./build.sh
open EnroLlama.app
```

### Package for distribution (v1.0)

```bash
cd EnroLlama
./package.sh
```

This creates `EnroLlama-v1.0.0.zip`. Copy the `EnroLlama.app` inside to any Mac and run it.

---

## Requirements

- **macOS:** 13.0 or later
- **Xcode:** Command Line Tools or Xcode (for building)
- **Swift:** 5.7+

---

## Build Commands

| Command | Description |
|--------|-------------|
| `./build.sh` | Debug build, update app bundle |
| `./build.sh release` | Release build (optimized), update app bundle |
| `./package.sh` | Release build + create `EnroLlama-v1.0.0.zip` |

---

## Installation (for end users)

1. Unzip `EnroLlama-v1.0.0.zip`
2. Move `EnroLlama.app` to Applications (or any folder)
3. Double-click to open

**If macOS blocks the app** (unidentified developer):

- Right-click → **Open** → click **Open** in the dialog  
- Or: System Settings → Privacy & Security → allow EnroLlama

---

## What the app does

- **Create New** — start a new configuration with placeholders
- **Open** — load `.sh` or `.enrolllama` files
- **Save** — save configuration as `.enrolllama` (JSON)
- **Export** — generate `betaEnrollama.sh` script

---

## Project structure

```
EnroLlama/
├── Package.swift
├── build.sh
├── package.sh
├── EnroLlama.app/          # App bundle (built by build.sh / package.sh)
├── Sources/
│   ├── EnroLlamaApp.swift
│   ├── Assets/
│   │   └── Logo.png
│   └── ...
└── README.md
```

---

## Publishing to GitHub

1. Create a new repo at [github.com/new](https://github.com/new) (name: `EnroLlama`, public, no README).
2. Edit `publish-to-github.sh` and set `GITHUB_USERNAME` to your GitHub username.
3. Run: `./publish-to-github.sh`
4. Enter your GitHub credentials when prompted (or use SSH if configured).

## Version history

See [CHANGELOG.md](CHANGELOG.md).

## Licensing

For local/internal use. See copyright in the app's About info.
