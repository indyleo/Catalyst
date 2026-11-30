#!/bin/env bash
ORIGINAL_DIR=$(pwd)

echo "Downloading Wallpapers..."
git_clone https://github.com/indyleo/Wallpapers.git ~/Pictures/Wallpapers/

echo "Tell GTK4 / Libadwaita apps to prefer dark mode..."
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'

echo "Papirus Icons Colour..."
papirus-folders -C cyan -t Papirus

echo "Conways GOL Wallpaper..."
git_clone https://github.com/indyleo/life-wallpaper ~/Projects/life-wallpaper
cd ~/Projects/life-wallpaper
./install.sh
cd "$ORIGINAL_DIR"

echo "Done"
