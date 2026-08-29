# Install the operating system on NVMe

CyberTeK was tested with the official Orange Pi Linux image and an M.2 2280 NVMe drive. Use the [Orange Pi 6 Plus product/download page](https://www.orangepi.org/html/hardWare/computerAndMicrocontrollers/details/Orange-Pi-6-Plus.html) and the [official Linux manual](https://orangepi.net/wp-content/uploads/2026/01/OrangePi_6_Plus_Cix_Linux-System_User-Manual_v0.7.pdf). Image names and download locations change, so follow the current manufacturer documentation for the exact board revision.

Back up the target drive first. Both methods below erase or replace its existing data.

## Method A — write the image directly to the NVMe

This was one of the tested project methods and does not require booting an installer from USB.

1. Download the official image and its checksum, when supplied.
2. Connect the NVMe to another computer through a suitable enclosure or adapter.
3. Use a disk-image writer such as balenaEtcher, GNOME Disks or another trusted tool to **write/restore the image to the entire NVMe device**.
4. Verify the written image if the tool provides that option, then safely eject the drive.
5. Install the NVMe in the Orange Pi's M.2 Key-M slot and secure it correctly.
6. Connect display, keyboard and the manufacturer's recommended power supply, then start the board.
7. Complete first-boot setup. The system image may resize its filesystem or perform initial configuration automatically.

Writing an `.img`/`.img.xz` image is different from dragging that file into a normal folder on a formatted drive.

## Method B — bootable USB installation

This was also tested for the project.

1. Use a trusted image-writing tool to create the bootable USB device from the official Orange Pi image or installer.
2. Install the blank/target NVMe in the Orange Pi.
3. Boot from the USB device using the boot procedure documented for the current board firmware.
4. Select the NVMe as the destination and complete the installation or system-copy process.
5. Shut down, remove the USB device and boot from NVMe.

The exact boot-device selection sequence varies with firmware and image release; use the manufacturer's current manual rather than assuming a generic PC key combination.

## First-boot checks

```bash
findmnt /
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
uname -a
df -h /
```

Confirm that the root filesystem is on the intended NVMe, the expected capacity is available and the network adapter is recognised before installing the remaining software.
