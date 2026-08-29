# CyberTeK

CyberTeK is an open-source, modular cyberdeck built around the Orange Pi 6 Plus. It combines a removable 7-inch touchscreen, NVMe storage, local AI and field-support utilities with a self-hosted offline learning library that nearby phones, tablets and laptops can access over Wi-Fi.

The deck can broadcast its own local network without an upstream Internet connection. Connected users open a browser to access locally stored resources such as Wikipedia, reference material, university content and offline maps. The content, applications, enclosure and retention method can all be changed or extended.

> Project status: working prototype and reproducible research artefact. Review the limitations and security notes before deployment.

## What is included

- `hardware/CyberTeK-enclosure.3mf` — printable enclosure with slicer metadata
- `hardware/BILL_OF_MATERIALS.md` — parts, compatibility notes and purchase guidance
- `cyberdeck-toolbox/` — Cyber Frame graphical and terminal interfaces
- `local-ai-agent/` — optional Ollama-based local AI launcher
- `download-offline-internet.sh` — curated Kiwix/ZIM content downloader
- `install-offline-maps.sh` — IIAB offline-map configuration helper
- `install-field-it-tools.sh` — optional diagnostic and recovery toolkit
- `install.sh` — installs the project files into the current user's home directory
- `docs/` — build, operating, security and troubleshooting guides

## Start here

1. Read the [bill of materials](hardware/BILL_OF_MATERIALS.md).
2. Print the [enclosure](hardware/README.md).
3. Follow the [NVMe and OS guide](docs/NVME_OS_INSTALL.md).
4. Install CyberTeK with the [software guide](docs/INSTALL.md).
5. Add and configure the [offline library](docs/OFFLINE_INTERNET.md).
6. Before allowing public access, apply the [security checklist](SECURITY.md).

## Quick software installation

Clone or download this repository on the Orange Pi, then run:

```bash
cd CyberTeK
./install.sh
```

Launch **Cyber Frame** from the desktop application menu, or run:

```bash
~/cyberdeck-toolbox/cyber-frame.sh
```

Installation of IIAB, large content packs, local AI models and optional field tools is deliberately separate because these operations download third-party software and can consume substantial storage.

## Architecture

```text
phones / tablets / laptops
             |
       Wi-Fi access point
             |
   Orange Pi 6 Plus + NVMe
      |        |        |
     IIAB   Cyber Frame  Ollama
      |
 Kiwix ZIMs / maps / local material
```

The hotspot is a local network, not an Internet connection. Material must be downloaded while the deck has upstream connectivity and is then served locally after disconnection.

## Modular hardware

The screen is an external USB-C display rather than a permanently integrated panel. A single video-capable USB-C cable carries its display connection and, where supported by the display, power. The prototype uses a removable sponge pad to provide gentle retention pressure. This is only one option: builders may substitute a printed clip, removable strap or another non-damaging method. The screen channel and board compartment are separated by a printed wall.

## Responsible use

The diagnostic tools are intended for systems you own or are explicitly authorised to test. Do not scan, access, recover data from or modify third-party systems without permission. Medical and educational archives are reference material and are not a substitute for professional advice.

## Contributing and licence

Changes, new modules, enclosure improvements and documentation corrections are welcome; see [CONTRIBUTING.md](CONTRIBUTING.md). Original project material is released under the [MIT License](LICENSE). Third-party projects and downloaded content retain their own licences and terms.

## Acknowledgements

CyberTeK integrates and links to independent open-source projects, including Internet-in-a-Box, Kiwix and Ollama. Their inclusion does not imply endorsement, and their respective licences continue to apply.
