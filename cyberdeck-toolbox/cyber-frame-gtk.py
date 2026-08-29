#!/usr/bin/env python3
import os
import shutil
import subprocess
from pathlib import Path

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
from gi.repository import Gdk, GLib, Gtk

HOME = Path.home()
BASE = HOME / "cyberdeck-toolbox"
LOG_DIR = BASE / "logs"
LOG_DIR.mkdir(parents=True, exist_ok=True)


def have(cmd):
    return shutil.which(cmd) is not None


def shquote(value):
    return "'" + str(value).replace("'", "'\"'\"'") + "'"


class CyberFrame(Gtk.Window):
    def __init__(self):
        super().__init__(title="Cyber Frame")
        self.set_default_size(560, 420)
        self.set_size_request(420, 300)
        self.set_position(Gtk.WindowPosition.CENTER)
        self.connect("destroy", Gtk.main_quit)
        self.load_css()

        root = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        root.get_style_context().add_class("root")
        self.add(root)

        header = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        header.set_margin_top(14)
        header.set_margin_start(16)
        header.set_margin_end(16)
        header.set_margin_bottom(10)
        root.pack_start(header, False, False, 0)

        title_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        header.pack_start(title_box, True, True, 0)

        title = Gtk.Label(label="Cyber Frame")
        title.set_xalign(0)
        title.get_style_context().add_class("title")
        title_box.pack_start(title, False, False, 0)

        subtitle = Gtk.Label(label="Offline internet, local AI, field diagnostics, recovery, and authorized audit tools")
        subtitle.set_xalign(0)
        subtitle.set_line_wrap(True)
        subtitle.get_style_context().add_class("subtitle")
        title_box.pack_start(subtitle, False, False, 0)

        self.status = Gtk.Label()
        self.status.set_xalign(0)
        self.status.set_line_wrap(True)
        self.status.get_style_context().add_class("status")
        header.pack_start(self.status, False, False, 0)

        self.stack = Gtk.Stack()
        self.stack.set_transition_type(Gtk.StackTransitionType.CROSSFADE)
        self.stack.set_transition_duration(180)
        root.pack_start(self.stack, True, True, 0)

        self.build_main()
        self.build_submenus()
        self.refresh_status()
        GLib.timeout_add_seconds(5, self.refresh_status)

    def load_css(self):
        css = b"""
        window, .root {
          background: #05070d;
          color: #e8fbff;
          font-family: Ubuntu, Cantarell, Sans;
        }
        .title {
          color: #41e9ff;
          font-size: 30px;
          font-weight: 800;
          text-shadow: 0 0 14px rgba(65,233,255,.65);
        }
        .subtitle {
          color: #93a9b5;
          font-size: 12px;
        }
        .status {
          color: #77ff9e;
          font-size: 11px;
          padding: 7px 9px;
          border: 1px solid rgba(119,255,158,.35);
          border-radius: 8px;
          background: rgba(8,16,28,.82);
        }
        .page {
          padding: 6px 14px 18px 14px;
        }
        .card {
          min-height: 82px;
          padding: 12px;
          border: 1px solid rgba(65,233,255,.34);
          border-radius: 10px;
          background: rgba(12,22,36,.94);
          color: #e8fbff;
          box-shadow: 0 0 22px rgba(65,233,255,.12);
        }
        .card:hover {
          border-color: rgba(65,233,255,.9);
          background: rgba(16,30,50,.98);
          box-shadow: 0 0 30px rgba(65,233,255,.22);
        }
        .card:active {
          background: rgba(29,50,78,.98);
        }
        .card-title {
          font-size: 16px;
          font-weight: 800;
          color: #ffffff;
        }
        .card-desc {
          font-size: 11px;
          color: #9fb3bd;
        }
        .accent-cyan { border-color: rgba(65,233,255,.45); }
        .accent-pink { border-color: rgba(255,79,216,.45); }
        .accent-green { border-color: rgba(119,255,158,.45); }
        .accent-amber { border-color: rgba(255,209,102,.45); }
        .back {
          min-height: 46px;
          border-radius: 8px;
          border: 1px solid rgba(147,169,181,.32);
          background: rgba(8,16,28,.82);
          color: #e8fbff;
        }
        .section-title {
          color: #41e9ff;
          font-size: 20px;
          font-weight: 800;
          margin-bottom: 8px;
        }
        .note {
          color: #93a9b5;
          font-size: 11px;
        }
        scrollbar {
          background: rgba(5,7,13,.7);
        }
        scrollbar slider {
          min-width: 12px;
          min-height: 36px;
          border-radius: 8px;
          background: rgba(65,233,255,.7);
        }
        scrollbar slider:hover {
          background: rgba(255,79,216,.82);
        }
        """
        provider = Gtk.CssProvider()
        provider.load_from_data(css)
        Gtk.StyleContext.add_provider_for_screen(
            Gdk.Screen.get_default(),
            provider,
            Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION,
        )

    def refresh_status(self):
        ollama = "AI READY" if self.port_open("127.0.0.1", 11434) else "AI CHECK"
        npu = "NPU READY" if Path("/dev/aipu").exists() else "NPU CHECK"
        gpu = "GPU READY" if Path("/dev/mali0").exists() else "GPU CHECK"
        self.status.set_text(f"IIAB READY   {ollama}   {npu}   {gpu}")
        return True

    def port_open(self, host, port):
        import socket

        try:
            with socket.create_connection((host, port), timeout=0.08):
                return True
        except OSError:
            return False

    def card(self, title, desc, accent, callback):
        button = Gtk.Button()
        button.get_style_context().add_class("card")
        button.get_style_context().add_class(accent)
        button.connect("clicked", lambda *_: callback())

        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        box.set_halign(Gtk.Align.FILL)
        box.set_valign(Gtk.Align.CENTER)
        button.add(box)

        t = Gtk.Label(label=title)
        t.set_xalign(0)
        t.get_style_context().add_class("card-title")
        box.pack_start(t, False, False, 0)

        d = Gtk.Label(label=desc)
        d.set_xalign(0)
        d.set_line_wrap(True)
        d.get_style_context().add_class("card-desc")
        box.pack_start(d, False, False, 0)
        return button

    def grid_page(self, name, title, note, items, columns=1):
        page = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=14)
        page.get_style_context().add_class("page")

        if title:
            label = Gtk.Label(label=title)
            label.set_xalign(0)
            label.get_style_context().add_class("section-title")
            page.pack_start(label, False, False, 0)

        if note:
            note_label = Gtk.Label(label=note)
            note_label.set_xalign(0)
            note_label.set_line_wrap(True)
            note_label.get_style_context().add_class("note")
            page.pack_start(note_label, False, False, 0)

        grid = Gtk.Grid(column_spacing=10, row_spacing=10)
        grid.set_column_homogeneous(True)
        page.pack_start(grid, True, True, 0)

        for index, item in enumerate(items):
            widget = self.card(*item)
            grid.attach(widget, index % columns, index // columns, 1, 1)

        scroller = Gtk.ScrolledWindow()
        scroller.set_policy(Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.AUTOMATIC)
        scroller.set_overlay_scrolling(False)
        scroller.set_kinetic_scrolling(True)
        scroller.add(page)

        self.stack.add_named(scroller, name)

    def build_main(self):
        self.grid_page(
            "main",
            "",
            "",
            [
                ("Offline Internet", "Open the local IIAB/Kiwix library with proper browser navigation.", "accent-cyan", self.open_offline),
                ("Hotspot Controls", "Start the standalone library Wi-Fi or restore a saved upstream connection.", "accent-amber", lambda: self.go("hotspot")),
                ("Offline Maps", "Open local IIAB maps or install the map viewer and region packs.", "accent-green", lambda: self.go("maps")),
                ("Local AI Agent", "Launch the local AI assistant workflow for chat, files, and commands.", "accent-pink", self.open_ai),
                ("Field IT Tools", "Real tools for diagnosing external machines, networks, APIs, disks, and services.", "accent-amber", lambda: self.go("field")),
                ("Network", "Interfaces, ping, DNS, ARP, Nmap, packet capture, and bandwidth tests.", "accent-green", lambda: self.go("network")),
                ("Diagnostics", "System summary, USB/PCI, logs, ports, SMART, and accelerator report.", "accent-cyan", lambda: self.go("diagnostics")),
                ("Recovery", "Disk repair, partition recovery, driver staging, and backup copy tools.", "accent-amber", lambda: self.go("recovery")),
                ("Security Audit", "Authorized scans and local audit tools. No payload or malware generation.", "accent-pink", lambda: self.go("security")),
                ("Install Tools", "Install or refresh diagnostic, recovery, and audit packages.", "accent-green", self.install_tools),
                ("Logs", "Open saved scan reports, captures, and diagnostics.", "accent-cyan", self.open_logs),
            ],
        )

    def submenu(self, name, title, note, items):
        page_items = [("Back", "Return to the Cyber Frame home screen.", "accent-amber", lambda: self.go("main"))] + items
        self.grid_page(name, title, note, page_items)

    def build_submenus(self):
        self.submenu(
            "hotspot",
            "Hotspot Controls",
            "Starting the hotspot may disconnect this device from its current Wi-Fi network.",
            [
                ("Start Offline Hotspot", "Broadcast the local IIAB library; asks for security settings before activation.", "accent-cyan", self.start_hotspot),
                ("Restore Normal Wi-Fi", "Stop using the offline AP and reconnect a saved Wi-Fi profile.", "accent-green", self.restore_wifi),
            ],
        )
        self.submenu(
            "field",
            "Field IT Tools",
            "Tools for investigating external systems you own or have explicit permission to diagnose.",
            [
                ("Wireshark", "Open packet analyzer GUI for live capture and PCAP review.", "accent-cyan", self.wireshark),
                ("API Tester", "Send HTTP requests with HTTPie/curl to a target API.", "accent-green", self.api_tester),
                ("Nmap Target Scan", "Prompt for a host/range and run service discovery.", "accent-pink", self.nmap_services),
                ("Remote Desktop", "Open Remmina for RDP/VNC/SSH remote support.", "accent-cyan", self.remote_desktop),
                ("SSH Client", "Connect to a target machine over SSH.", "accent-green", self.ssh_client),
                ("SMB/Windows Shares", "Enumerate SMB shares on a Windows/Linux target.", "accent-amber", self.smb_enum),
                ("SNMP Probe", "Query SNMP devices such as printers, switches, and routers.", "accent-amber", self.snmp_probe),
                ("Route/MTR", "Trace route and live packet-loss path to a target.", "accent-cyan", self.route_mtr),
                ("Web Probe", "HTTP headers, TLS, ports, and basic web service checks.", "accent-green", self.web_probe),
                ("External Disk Tools", "Open GParted and GNOME Disks for attached drives.", "accent-pink", self.disk_tools),
                ("Install Field Tools", "Install Wireshark, Remmina, API, SMB, SNMP, and disk tools.", "accent-amber", self.install_field_tools),
            ],
        )
        self.submenu(
            "maps",
            "Offline Maps",
            "Install and open IIAB OpenStreetMap vector maps. Detailed region packs can be large.",
            [
                ("Open Maps", "Open the local map viewer at box.lan/maps.", "accent-cyan", self.open_maps),
                ("Map Installer Page", "Open IIAB's visual map pack installer.", "accent-green", self.open_map_installer),
                ("Install Base Maps", "Install the IIAB map viewer and base world map.", "accent-amber", self.install_maps),
            ],
        )
        self.submenu(
            "network",
            "Network",
            "Discovery and diagnostics for networks you own or are authorized to test.",
            [
                ("Interfaces", "Show addresses, routes, and DNS.", "accent-cyan", self.interfaces),
                ("Ping", "Ping a host or IP address.", "accent-green", self.ping),
                ("DNS Lookup", "Resolve a domain name.", "accent-cyan", self.dns),
                ("ARP Discovery", "Local network ARP discovery.", "accent-green", self.arp),
                ("Nmap Sweep", "Discover live hosts on an authorized range.", "accent-pink", self.nmap_sweep),
                ("Nmap Services", "Service/version scan of an authorized host.", "accent-pink", self.nmap_services),
                ("Packet Capture", "Save a short packet capture to logs.", "accent-amber", self.packet_capture),
                ("Wireshark", "Open packet analyzer GUI.", "accent-cyan", self.wireshark),
                ("iperf3", "Bandwidth test server or client from the classic menu.", "accent-cyan", self.classic_menu),
            ],
        )
        self.submenu(
            "diagnostics",
            "Diagnostics",
            "Fast checks for system state, drivers, logs, disks, ports, GPU, and NPU.",
            [
                ("System Summary", "OS, kernel, CPU, memory, disks, and IPs.", "accent-cyan", self.system_summary),
                ("USB and PCI", "Connected devices and driver info.", "accent-green", self.usb_pci),
                ("Journal Errors", "Recent system warnings/errors.", "accent-amber", self.journal_errors),
                ("Kernel Errors", "dmesg warnings/errors.", "accent-amber", self.kernel_errors),
                ("Open Ports", "Local listening TCP/UDP ports.", "accent-pink", self.open_ports),
                ("SMART Disk", "Disk health report.", "accent-green", self.smart_disk),
                ("Accelerators", "NPU, Mali GPU, memory, and Ollama state.", "accent-cyan", self.accelerators),
                ("Classic Menu", "Open full terminal toolbox.", "accent-pink", self.classic_menu),
            ],
        )
        self.submenu(
            "recovery",
            "Recovery",
            "Repair and recovery helpers for field work.",
            [
                ("List Disks", "Show disks and filesystems.", "accent-cyan", self.list_disks),
                ("NTFS Fix", "Run ntfsfix on an NTFS partition.", "accent-amber", self.ntfs_fix),
                ("TestDisk", "Partition recovery.", "accent-pink", self.testdisk),
                ("PhotoRec", "File recovery.", "accent-pink", self.photorec),
                ("Driver Stager", "Copy Windows drivers to an offline Windows volume.", "accent-green", self.driver_stager),
                ("Backup Copy", "Rsync copy from source to destination.", "accent-cyan", self.backup_copy),
            ],
        )
        self.submenu(
            "security",
            "Security Audit",
            "Use only on systems and networks you own or have explicit written permission to test.",
            [
                ("Rules", "Show the authorization note.", "accent-amber", self.rules),
                ("Nmap Services", "Service/version scan of an authorized host.", "accent-pink", self.nmap_services),
                ("Lynis Audit", "Local Linux security audit.", "accent-green", self.lynis),
                ("ClamAV Scan", "Malware scan a folder.", "accent-cyan", self.clamav),
                ("Open Ports", "Local listening services.", "accent-pink", self.open_ports),
            ],
        )

    def go(self, name):
        self.stack.set_visible_child_name(name)

    def ask(self, title, default):
        dialog = Gtk.Dialog(title=title, transient_for=self, flags=0)
        dialog.add_button("Cancel", Gtk.ResponseType.CANCEL)
        dialog.add_button("Run", Gtk.ResponseType.OK)
        dialog.set_default_size(460, 110)
        entry = Gtk.Entry()
        entry.set_text(default)
        entry.set_activates_default(True)
        box = dialog.get_content_area()
        box.set_spacing(8)
        box.set_margin_top(14)
        box.set_margin_bottom(14)
        box.set_margin_start(14)
        box.set_margin_end(14)
        box.add(entry)
        dialog.set_default_response(Gtk.ResponseType.OK)
        dialog.show_all()
        response = dialog.run()
        value = entry.get_text()
        dialog.destroy()
        if response == Gtk.ResponseType.OK:
            return value
        return None

    def info(self, text):
        dialog = Gtk.MessageDialog(
            transient_for=self,
            flags=0,
            message_type=Gtk.MessageType.INFO,
            buttons=Gtk.ButtonsType.OK,
            text=text,
        )
        dialog.run()
        dialog.destroy()

    def term(self, title, command):
        if have("gnome-terminal"):
            subprocess.Popen(
                ["gnome-terminal", f"--title={title}", "--", "bash", "-lc", command + "; echo; read -r -p 'Press Enter to close...'"],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
        else:
            subprocess.Popen(["bash", "-lc", command])

    def open_offline(self):
        subprocess.Popen([str(HOME / "offline-internet-browser.sh"), "http://box.lan/kiwix/"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def start_hotspot(self):
        self.term("CyberTeK - Start Offline Hotspot", shquote(BASE / "standalone-offline-hotspot.sh"))

    def restore_wifi(self):
        self.term("CyberTeK - Restore Normal Wi-Fi", shquote(BASE / "restore-normal-wifi.sh"))

    def open_maps(self):
        subprocess.Popen([str(HOME / "offline-internet-browser.sh"), "http://box.lan/maps"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def open_map_installer(self):
        subprocess.Popen([str(HOME / "offline-internet-browser.sh"), "http://box.lan/osm-vector-maps/installer/"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def install_maps(self):
        self.term("Cyber Frame - Install Offline Maps", shquote(HOME / "install-offline-maps.sh"))

    def open_ai(self):
        subprocess.Popen([str(HOME / "local-ai-agent/local-ai-agent-touch.sh")], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def classic_menu(self):
        self.term("Cyber Frame Terminal Menu", shquote(BASE / "cyberdeck-toolbox.sh"))

    def install_tools(self):
        self.term(
            "Cyber Frame - Install Tools",
            shquote(HOME / "install-field-it-tools.sh"),
        )

    def open_logs(self):
        subprocess.Popen(["xdg-open", str(LOG_DIR)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def interfaces(self):
        self.term("Interfaces", "ip -brief addr; echo; ip route; echo; resolvectl status 2>/dev/null || cat /etc/resolv.conf")

    def ping(self):
        target = self.ask("Host/IP to ping", "8.8.8.8")
        if target:
            self.term(f"Ping {target}", f"ping -c 5 {shquote(target)}")

    def dns(self):
        target = self.ask("Domain to resolve", "example.com")
        if target:
            self.term(f"DNS {target}", f"dig {shquote(target)} 2>/dev/null || getent hosts {shquote(target)}")

    def arp(self):
        iface = self.ask("Interface for ARP scan", "eth0")
        if iface:
            self.term("ARP Discovery", f"if command -v arp-scan >/dev/null 2>&1; then sudo arp-scan --interface {shquote(iface)} --localnet; else ip neigh; fi")

    def nmap_sweep(self):
        target = self.ask("Authorized CIDR/range", "192.168.0.0/24")
        if target:
            self.term("Nmap Sweep", f"if command -v nmap >/dev/null 2>&1; then nmap -sn {shquote(target)}; else echo 'nmap is missing. Use Install Tools first.'; fi")

    def nmap_services(self):
        target = self.ask("Authorized host/IP", "192.168.0.1")
        if target:
            self.term("Nmap Services", f"if command -v nmap >/dev/null 2>&1; then nmap -sV -O --top-ports 100 {shquote(target)}; else echo 'nmap is missing. Use Install Tools first.'; fi")

    def packet_capture(self):
        iface = self.ask("Interface", "eth0")
        if not iface:
            return
        seconds = self.ask("Capture seconds", "60")
        if seconds:
            out = LOG_DIR / "capture-$(date +%Y%m%d-%H%M%S).pcap"
            self.term("Packet Capture", f"file={shquote(out)}; echo Saving to $file; sudo timeout {shquote(seconds)} tcpdump -i {shquote(iface)} -w $file; ls -lh $file")

    def wireshark(self):
        if have("wireshark"):
            subprocess.Popen(["wireshark"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        else:
            self.info("Wireshark GUI is not installed yet. Use Field IT Tools -> Install Field Tools.")

    def api_tester(self):
        url = self.ask("API URL", "http://192.168.0.1/")
        if not url:
            return
        method = self.ask("HTTP method", "GET")
        if not method:
            return
        command = (
            "if command -v http >/dev/null 2>&1; then "
            f"http --verbose {shquote(method.upper())} {shquote(url)}; "
            "else "
            f"curl -i -X {shquote(method.upper())} {shquote(url)}; "
            "fi"
        )
        self.term("API Tester", command)

    def remote_desktop(self):
        if have("remmina"):
            subprocess.Popen(["remmina"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        else:
            self.info("Remmina is not installed yet. Use Field IT Tools -> Install Field Tools.")

    def ssh_client(self):
        target = self.ask("SSH target user@host", "user@192.168.0.10")
        if target:
            self.term(f"SSH {target}", f"ssh {shquote(target)}")

    def smb_enum(self):
        target = self.ask("SMB target host/IP", "192.168.0.10")
        if target:
            self.term(
                "SMB Enumeration",
                f"target={shquote(target)}; if command -v smbclient >/dev/null 2>&1; then smbclient -L \"//$target\" -N; else echo 'smbclient is missing. Use Install Field Tools first.'; fi",
            )

    def snmp_probe(self):
        target = self.ask("SNMP target host/IP", "192.168.0.1")
        if not target:
            return
        community = self.ask("SNMP community", "public")
        if community:
            self.term(
                "SNMP Probe",
                f"if command -v snmpwalk >/dev/null 2>&1; then snmpwalk -v2c -c {shquote(community)} {shquote(target)} 1.3.6.1.2.1.1; else echo 'snmp tools are missing. Use Install Field Tools first.'; fi",
            )

    def route_mtr(self):
        target = self.ask("Target host/IP", "8.8.8.8")
        if target:
            self.term(
                "Route / MTR",
                f"if command -v mtr >/dev/null 2>&1; then mtr -rwzc 20 {shquote(target)}; else traceroute {shquote(target)}; fi",
            )

    def web_probe(self):
        target = self.ask("Web target URL or host", "http://192.168.0.1/")
        if target:
            self.term(
                "Web Probe",
                f"echo '== HTTP =='; curl -k -I --max-time 10 {shquote(target)}; echo; echo '== Nmap web ports =='; host={shquote(target)}; host=${{host#http://}}; host=${{host#https://}}; host=${{host%%/*}}; nmap -sV -p 80,443,8080,8443 \"$host\"",
            )

    def disk_tools(self):
        if have("gnome-disks"):
            subprocess.Popen(["gnome-disks"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if have("gparted"):
            subprocess.Popen(["pkexec", "gparted"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if not have("gnome-disks") and not have("gparted"):
            self.info("Disk GUI tools are not installed yet. Use Field IT Tools -> Install Field Tools.")

    def install_field_tools(self):
        self.term("Cyber Frame - Install Field IT Tools", shquote(HOME / "install-field-it-tools.sh"))

    def system_summary(self):
        self.term("System Summary", "cat /etc/os-release; echo; uname -a; echo; lscpu 2>/dev/null; echo; free -h; echo; lsblk -f; echo; ip -brief addr")

    def usb_pci(self):
        self.term("USB and PCI", "lsusb -tv 2>/dev/null || lsusb; echo; lspci -nnk 2>/dev/null || lspci")

    def journal_errors(self):
        self.term("Journal Errors", "journalctl -p warning..alert -n 200 --no-pager")

    def kernel_errors(self):
        self.term("Kernel Errors", "sudo dmesg --level=err,warn")

    def open_ports(self):
        self.term("Open Ports", "ss -tulpen")

    def smart_disk(self):
        dev = self.ask("Disk device", "/dev/sda")
        if dev:
            self.term(f"SMART {dev}", f"if command -v smartctl >/dev/null 2>&1; then sudo smartctl -a {shquote(dev)}; else echo 'smartctl is missing. Use Install Tools first.'; fi")

    def accelerators(self):
        self.term("Accelerators", "echo '== Devices =='; ls -l /dev/aipu /dev/mali0 /dev/dri/renderD* 2>/dev/null || true; echo; echo '== Modules =='; lsmod | grep -Ei 'aipu|mali|npu|drm' || true; echo; echo '== Memory =='; free -h; echo; echo '== Ollama models =='; ollama list 2>/dev/null || true")

    def list_disks(self):
        self.term("Disks", "lsblk -f")

    def ntfs_fix(self):
        dev = self.ask("NTFS device", "/dev/sda1")
        if dev:
            self.term("NTFS Fix", f"sudo ntfsfix {shquote(dev)}")

    def testdisk(self):
        self.term("TestDisk", "if command -v testdisk >/dev/null 2>&1; then sudo testdisk; else echo 'testdisk is missing. Use Install Tools first.'; fi")

    def photorec(self):
        self.term("PhotoRec", "if command -v photorec >/dev/null 2>&1; then sudo photorec; else echo 'photorec is missing. Use Install Tools first.'; fi")

    def driver_stager(self):
        mount = self.ask("Mounted Windows volume path", "/mnt/windows")
        if not mount:
            return
        src = self.ask("Driver folder containing .inf files", str(HOME / "Drivers"))
        if src:
            self.term("Stage Drivers", f"sudo mkdir -p {shquote(mount + '/CyberdeckDrivers')}; sudo rsync -avh {shquote(src + '/')} {shquote(mount + '/CyberdeckDrivers/')}; printf '%s\\n' 'Run from WinPE: pnputil /add-driver C:\\CyberdeckDrivers\\*.inf /subdirs /install' | sudo tee {shquote(mount + '/CyberdeckDrivers/INSTALL_FROM_WINPE.txt')}")

    def backup_copy(self):
        src = self.ask("Source path", "/mnt/source")
        if not src:
            return
        dst = self.ask("Destination path", str(HOME / "recovery-backup"))
        if dst:
            self.term("Backup Copy", f"mkdir -p {shquote(dst)}; rsync -aHAX --info=progress2 {shquote(src + '/')} {shquote(dst + '/')}")

    def rules(self):
        self.info("Use these tools only on systems and networks you own or have explicit written permission to test. Payload/malware generation is not included.")

    def lynis(self):
        self.term("Lynis Audit", "if command -v lynis >/dev/null 2>&1; then sudo lynis audit system; else echo 'lynis is missing. Use Install Tools first.'; fi")

    def clamav(self):
        path = self.ask("Path to scan", str(HOME))
        if path:
            self.term("ClamAV Scan", f"if command -v clamscan >/dev/null 2>&1; then clamscan -r --bell {shquote(path)}; else echo 'clamscan is missing. Use Install Tools first.'; fi")


if __name__ == "__main__":
    app = CyberFrame()
    app.show_all()
    Gtk.main()
