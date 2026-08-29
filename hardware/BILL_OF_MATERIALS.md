# Bill of materials

Prices and marketplace listings change. The prototype prices below are approximate and are not endorsements. Check dimensions, connector direction and Linux compatibility before ordering.

| Part | Prototype specification | Purchase guidance |
|---|---|---|
| Main board | Orange Pi 6 Plus | [Official product page](https://www.orangepi.org/html/hardWare/computerAndMicrocontrollers/details/Orange-Pi-6-Plus.html) |
| Storage | 512 GB M.2 2280 NVMe SSD | Available from mainstream electronics suppliers, Amazon or eBay; select NVMe/PCIe, not M.2 SATA |
| Wireless | [AX210NGW M.2 Wi-Fi 6E + Bluetooth 5.3 module](https://amzn.eu/d/023CJn4u), approximately £15 in the prototype | Tri-band 2.4/5/6 GHz, 160 MHz, 802.11ax, WPA3 and MU-MIMO are advertised by the listing. Verify socket key, antenna connections, Linux kernel/firmware support and access-point mode support |
| Display | Wisecoco 7-inch standalone USB-C touchscreen | AliExpress listing used for the prototype: **exact link to be supplied by the project owner** |
| Display cable | Full-featured USB-C video cable, approximately £5 in the prototype | Amazon, eBay or electronics supplier; it must carry video/data and required power—charge-only cables will not work |
| Main power | Power supply suitable for the selected Orange Pi 6 Plus configuration | Follow the board manufacturer's current voltage/current specification |
| Portable power | USB-C PD power bank with sufficient output | Confirm negotiated voltage/current and test under sustained load |
| Optional charging | Solar charging kit compatible with the power bank | Do not connect an unregulated panel directly to the board |
| Cooling | Compatible heatsink/fan assembly | Retain ventilation around the exposed cooler and allow automatic fan control to operate |
| Enclosure | `CyberTeK-enclosure.3mf` | Print locally or use a 3D-printing service |
| Screen retention | Removable sponge/foam pad in the prototype | Builder-selectable; do not obstruct ventilation or place pressure on fragile display areas |

## Compatibility notes

- The Orange Pi page specifies two M.2 Key-M 2280 NVMe interfaces. Confirm the board revision and manual before assembly.
- “M.2” describes a form factor, not guaranteed compatibility. Wi-Fi modules differ by key, chipset, firmware and driver support.
- A USB-C connector does not guarantee video support. Use a cable and display port that support the required video mode.
- A 512 GB drive is the prototype configuration, not a strict limit. Offline collections can exceed hundreds of gigabytes, so plan storage before downloading them.
- Marketplace links can disappear. Prefer a component specification plus a tested model number over relying on one listing.
