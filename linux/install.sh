#!/bin/sh
# Adds the app to the menu of the current user. Run it again to update.
set -e
id=com.arnauencina.shelfside
from=$(dirname "$(readlink -f "$0")")
share=${XDG_DATA_HOME:-$HOME/.local/share}
app=$HOME/.local/lib/shelfside

rm -rf "$app"
mkdir -p "$app" "$share/applications" "$share/icons/hicolor/512x512/apps"
cp -r "$from/." "$app"
cp "$from/shelfside.png" "$share/icons/hicolor/512x512/apps/$id.png"
cat > "$share/applications/$id.desktop" <<END
[Desktop Entry]
Type=Application
Name=Shelfside
GenericName=CD Player
Exec="$app/shelfside"
Icon=$id
Categories=AudioVideo;Audio;Player;
StartupWMClass=$id
END
echo "Shelfside is in your applications menu"
