# Install CyberTeK software

## Assumptions

- Orange Pi 6 Plus is booting a Debian/Ubuntu-family desktop image from NVMe.
- The current account has `sudo` access.
- Internet access is temporarily available for package and content downloads.
- This repository is present on the deck.

## Install the interface

From the repository root:

```bash
./install.sh
```

The installer copies project-managed files into the current user's home directory and installs a desktop launcher. It does not automatically run third-party network installers.

Launch from the application menu or run:

```bash
~/cyberdeck-toolbox/cyber-frame.sh
```

## Optional components

Field diagnostic and recovery packages:

```bash
~/install-field-it-tools.sh
```

Local AI (Ollama and Aider):

```bash
~/local-ai-agent/install-local-ai.sh
```

Touch keyboard:

```bash
~/install-touch-keyboard.sh
```

These scripts install software from external repositories. Read them first, verify the upstream addresses and only proceed on a trusted network.

## Uninstall project-managed files

The installer lists each destination before copying. To remove only this repository's installed interface, delete:

- `~/cyberdeck-toolbox`
- `~/local-ai-agent`
- the copied top-level CyberTeK shell scripts
- `~/.local/share/applications/cyber-frame.desktop`

This does not remove IIAB, Ollama, downloaded models, content packs or packages installed through the optional scripts.
