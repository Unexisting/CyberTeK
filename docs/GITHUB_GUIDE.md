# Publishing this repository on GitHub

## Before publishing

1. Replace the placeholder screen link in `hardware/BILL_OF_MATERIALS.md` if an exact stable listing is available.
2. Confirm that the copyright name in `LICENSE` is the preferred public attribution.
3. Confirm that no passwords, Wi-Fi profiles, logs, downloaded models, ZIM archives or dissertation evidence photographs are present.
4. Run `./scripts/validate-release.sh`.

## Create the repository

Create an empty public GitHub repository named `CyberTeK`. Do not ask GitHub to add a README or licence because both are included here. From this directory:

```bash
git init
git add .
git commit -m "Initial CyberTeK release"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/CyberTeK.git
git push -u origin main
```

Replace `YOUR-USERNAME` with the account or organisation name. Never place a personal access token in a command, source file or screenshot.

Suggested description: `Modular Orange Pi cyberdeck with local AI and a self-hosted offline learning hotspot`

Suggested topics: `cyberdeck`, `orange-pi`, `offline-first`, `internet-in-a-box`, `kiwix`, `local-ai`, `3d-printing`, `open-source`

## Make a release archive

```bash
./scripts/create-github-artifact.sh
```

Upload the resulting archive from `artifacts/` to a GitHub Release. The repository remains the authoritative source.
