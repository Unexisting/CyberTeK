#!/usr/bin/env bash
set -euo pipefail

echo "Cyberdeck touch keyboard setup"
echo
echo "This disables GNOME's desktop on-screen keyboard and installs Maliit,"
echo "a touch-focused keyboard framework for Wayland/GTK/Qt apps."
echo

sudo apt-get update
sudo apt-get install -y maliit-keyboard maliit-framework maliit-inputcontext-gtk3

mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/maliit-keyboard.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Maliit Keyboard
Comment=Touch on-screen keyboard
Exec=maliit-server
Terminal=false
NoDisplay=true
X-GNOME-Autostart-enabled=true
EOF

gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled false

echo
echo "Done."
echo "Log out and back in once, then Maliit should be the desktop touch keyboard."
echo "The login screen keyboard is unchanged."
