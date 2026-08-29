# Troubleshooting

## The NVMe does not boot

- Confirm that the image is for Orange Pi 6 Plus, not another board.
- Confirm it was written to the whole drive or installed by the bootable-USB process.
- Reseat the NVMe and verify the selected M.2 slot and boot firmware procedure in the official manual.
- Test with the recommended power supply before testing through a power bank.

## The screen powers on but shows no image

- Replace charge-only USB-C cables with a full-featured, video-capable cable.
- Confirm that the selected display and board ports support the same video mode.
- Test the screen and cable with another known-compatible source.

## The hotspot cannot start

```bash
nmcli device status
iw dev
systemctl status hostapd --no-pager
systemctl status dnsmasq --no-pager
```

Confirm that the selected adapter supports access-point mode, the configured interface exists, and another hotspot profile is not already using it.

## A client connects but the library does not load

```bash
ip -br address
ss -tulpn
getent hosts box.lan
curl -I http://127.0.0.1
```

Try `http://10.10.10.10`. Check IIAB/Kiwix service status and confirm firewall rules permit local clients.

## Local AI is unavailable

```bash
systemctl status ollama --no-pager
curl -fsS http://127.0.0.1:11434/api/tags
ollama list
```

Model startup and response speed depend on model size, memory, thermal conditions and software acceleration. A brief initial delay is normal; avoid claiming guaranteed performance from a single demonstration.

## Temperature and stability

Warm surfaces alone do not establish overheating or throttling. For reproducible testing, record ambient conditions, workload, duration, reported temperatures, clock behaviour and fan response using tools available for the installed image. Retain ventilation around the exposed cooler.
