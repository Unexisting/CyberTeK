# Self-hosted offline Internet

CyberTeK uses Internet-in-a-Box (IIAB) and Kiwix-compatible ZIM archives to serve a local learning library. Content is downloaded while upstream Internet is available and later served from the NVMe without cloud access. Client devices only need Wi-Fi and a web browser.

## 1. Install IIAB

IIAB's supported platforms change. Check the current [official installation guide](https://github.com/iiab/iiab/wiki/IIAB-Installation) first. Orange Pi images are not necessarily an officially supported IIAB platform, so this integration should be treated as a tested prototype configuration rather than a universal guarantee.

The upstream one-line installer is:

```bash
curl iiab.io/install.txt | bash
```

For a more reviewable workflow, download and inspect it before execution:

```bash
curl -fsSLo /tmp/iiab-install.txt https://iiab.io/install.txt
less /tmp/iiab-install.txt
bash /tmp/iiab-install.txt
```

Complete the guided selection, reboot when instructed, and check `http://box.lan/admin`. Change the default administrator password immediately.

## 2. Add learning content

The recommended method is IIAB Admin Console → **Install Content**, which exposes current catalog entries and their storage requirements. Kiwix publishes updated archive filenames over time; this is safer than depending permanently on dated URLs.

The repository helper provides reproducible curated sets:

```bash
sudo ~/download-offline-internet.sh starter
sudo ~/download-offline-internet.sh reference
sudo ~/download-offline-internet.sh tech
```

Review available options first:

```bash
~/download-offline-internet.sh --help
```

Some sets are extremely large. Check free storage with `df -h /library` and validate the URLs before a long download.

Offline maps:

```bash
sudo ~/install-offline-maps.sh
```

## 3. Start the local Wi-Fi broadcast

Cyber Frame exposes a one-click launcher. The underlying helper can also be run directly:

```bash
sudo ~/cyberdeck-toolbox/standalone-offline-hotspot.sh
```

By default it broadcasts `Internet in a Box`, asks which Wi-Fi interface to use if one cannot be detected, and requires a WPA2 passphrase. Advanced users can pre-set non-secret configuration:

```bash
sudo env CYBERTEK_SSID='Community Library' \
  CYBERTEK_WIFI_IF='wlan0' \
  ~/cyberdeck-toolbox/standalone-offline-hotspot.sh
```

Do not store a real passphrase in Git. An intentionally open demonstration network can be enabled with `CYBERTEK_OPEN_AP=1`, but connected users must then be treated as untrusted.

## 4. Connect a client

1. Disconnect the deck from its upstream household Wi-Fi if using the same radio.
2. Connect a phone, tablet or laptop to the CyberTeK SSID.
3. Open `http://box`, `http://box.lan` or `http://10.10.10.10`.
4. Search or browse a resource while the deck has no upstream connection.

The presence of the SSID does not prove Internet access; it proves availability of the deck's local services.

## 5. Restore ordinary Wi-Fi

Run the restore helper and select a saved connection:

```bash
sudo ~/cyberdeck-toolbox/restore-normal-wifi.sh
```

## Maintenance

- Update the OS, IIAB and catalog only on a trusted network.
- Back up locally created content and configuration.
- Re-test DNS, search, several client types and offline operation after changes.
- Review [SECURITY.md](../SECURITY.md) before public use.
