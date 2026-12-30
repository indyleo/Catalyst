#!/usr/bin/env bash
function print_logo() {
    command cat << "EOF"
   ██████╗ █████╗ ████████╗ █████╗ ██╗  ██╗   ██╗███████╗████████╗
  ██╔════╝██╔══██╗╚══██╔══╝██╔══██╗██║  ╚██╗ ██╔╝██╔════╝╚══██╔══╝
  ██║     ███████║   ██║   ███████║██║   ╚████╔╝ ███████╗   ██║
  ██║     ██╔══██║   ██║   ██╔══██║██║    ╚██╔╝  ╚════██║   ██║   Archlinux System Crafting Tool
  ╚██████╗██║  ██║   ██║   ██║  ██║███████╗██║   ███████║   ██║   By: Indyleo
   ╚═════╝╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝╚══════╝╚═╝   ╚══════╝   ╚═╝
EOF
}
# Clear and then print the logo
clear
print_logo
set -Eeuo pipefail # Exit on error, propagate ERR trap into functions
trap 'echo "Error occurred at line $LINENO"' ERR

# Always run relative to this script's own directory
cd "$(dirname "${BASH_SOURCE[0]}")"

# Make sure ~/.local/bin is on PATH for the rest of this script
export PATH="$HOME/.local/bin:$PATH"

# Check if utils is there
if [[ ! -f ./utils.sh ]]; then
    echo "utils.sh file not found. Exiting."
    exit 1
fi
# Source the utils.sh file
source ./utils.sh
echo "Creating directories..."
create_directories
# Check if the package.conf file exists
if [[ ! -f ./package.conf ]]; then
    echo "package.conf file not found. Exiting."
    exit 1
fi
# Source the package.conf file
source ./package.conf
echo "Starting system setup..."
if [[ -f ./pacman.conf ]]; then
    sudo cp -fv ./pacman.conf /etc/pacman.conf
fi
echo "Updating system..."
sudo pacman -Syu
echo "Installing yay..."
check_source ./yay.sh
echo "Installing all packages..."
install_packages "${ALL[@]}"
echo "Sunshine wayland stuff..."
if command -v sunshine >/dev/null 2>&1; then
    sudo setcap cap_sys_admin+p "$(readlink -f "$(command -v sunshine)")"
else
    echo "sunshine not found on PATH, skipping setcap."
fi
echo "Espanso wayland stuff..."
if command -v espanso >/dev/null 2>&1; then
    sudo setcap cap_sys_admin+p "$(readlink -f "$(command -v espanso)")"
else
    echo "espanso not found on PATH, skipping setcap."
fi
echo "Configuring flatpaks..."
flatpak --user remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
echo "Installing flatpaks..."
install_flatpak "${FLATPAKS[@]}"
echo "Compiling apps..."
echo "Cloning repositories..."
git_clone https://github.com/indyleo/scripts.git ~/.local/scripts
echo "Installing lua linter..."
sudo luarocks install luacheck
echo "Installing spotdl..."
pipx install spotdl
hash -r
echo "Installing repomix..."
sudo npm install -g repomix
hash -r
echo "Installing Autin..."
curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | sh
hash -r
echo "Dot files..."
check_source ./dots.sh
echo "Downloading Themes..."
check_source ./themer.sh
echo "Configuring zsh plugins..."
check_source ./zsh-plugins.sh
echo "Setting up UFW..."
check_source ./ufw.sh
echo "Configuring services..."
enable_services "${SERVICES[@]}"
echo "Setting tailscale..."
sudo tailscale set --operator="$USER" --ssh
echo "Setting zsh as default shell..."
if command -v zsh >/dev/null 2>&1; then
    sudo usermod -s "$(command -v zsh)" "$USER"
else
    echo "zsh not found on PATH, skipping shell change."
fi
echo "User Services..."
if ! systemctl --user is-enabled wivrn.service &> /dev/null; then
    echo "Enabling wivrn (user)..."
    systemctl --user enable --now wivrn.service
fi
echo "Setting up groups..."
sudo usermod -aG libvirt "$USER"
echo "Installing the v4l2loopback dkms..."
sudo dkms install v4l2loopback/"$(modinfo v4l2loopback | grep "^version" | awk '{print $2}')"
echo "Loading the v4l2loopback module..."
sudo modprobe v4l2loopback video_nr=10,11 card_label="QS-Main,QS-Overlay" exclusive_caps=1,1
echo "Setting up udev rules..."
check_source ./udev.sh
echo "Setting up Touchpad..."
check_source ./touchpad.sh
echo "System setup complete!"
echo "Please reboot your system to apply changes (shell and group changes require a new login)."
