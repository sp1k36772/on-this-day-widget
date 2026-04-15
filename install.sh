#!/usr/bin/env bash
# Install (or reinstall) the On This Day Plasma widget
set -e

WIDGET_ID="com.local.onthisday"
WIDGET_DIR="$(cd "$(dirname "$0")" && pwd)"
INSTALL_DIR="$HOME/.local/share/plasma/plasmoids/$WIDGET_ID"

echo "Installing $WIDGET_ID to $INSTALL_DIR …"
rm -rf "$INSTALL_DIR"
mkdir -p "$INSTALL_DIR"
cp "$WIDGET_DIR/metadata.json" "$INSTALL_DIR/"
cp -r "$WIDGET_DIR/contents" "$INSTALL_DIR/"

echo "Reloading Plasma shell …"
if kwriteconfig6 --file plasmarc --group "PlasmaViews" --key dummy dummy 2>/dev/null; then
    plasmashell --replace &>/dev/null &
else
    # Fallback for Plasma 5
    kquitapp5 plasmashell && kstart5 plasmashell &>/dev/null &
fi

echo ""
echo "Done!  Right-click your desktop → Add Widgets → search 'On This Day'."
