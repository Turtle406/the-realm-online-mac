#!/bin/zsh
# =====================================================================
#  The Realm Online on macOS — automated setup
#  Installs Wine, the Digital Alchemy launcher, and a Desktop play button.
# =====================================================================
set -e

LAUNCHER_URL="https://digital-alchemy-launcher.s3.us-east-1.amazonaws.com/DAS-Launcher-v1_0_11_0.msi"
WINE_APP="/Applications/Wine Stable.app"
WINE="$WINE_APP/Contents/Resources/wine/bin/wine"
export WINEPREFIX="${WINEPREFIX:-$HOME/.wine}"

echo "=== The Realm Online — macOS setup ==="

# 1. Homebrew
if ! command -v brew >/dev/null 2>&1; then
  echo "❌ Homebrew is required. Install it from https://brew.sh then re-run."
  exit 1
fi

# 2. Wine
if [[ ! -x "$WINE" ]]; then
  echo "• Installing Wine (wine-stable)…"
  brew install --cask --no-quarantine wine-stable
else
  echo "• Wine already installed: $("$WINE" --version)"
fi

# 3. Download the official launcher installer
TMP_MSI="$(mktemp -t das-launcher).msi"
echo "• Downloading official launcher installer…"
curl -L --fail -o "$TMP_MSI" "$LAUNCHER_URL"

# 4. Install into the Wine prefix
echo "• Installing launcher into Wine prefix ($WINEPREFIX)…"
WINEPREFIX="$WINEPREFIX" "$WINE" msiexec /i "$TMP_MSI" /qn || \
WINEPREFIX="$WINEPREFIX" "$WINE" msiexec /i "$TMP_MSI"
rm -f "$TMP_MSI"

# 5. Drop a Desktop launcher
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DESKTOP_CMD="$HOME/Desktop/Play The Realm.command"
cp "$SCRIPT_DIR/play-the-realm.command" "$DESKTOP_CMD"
chmod +x "$DESKTOP_CMD"

echo ""
echo "✅ Done!  Double-click \"Play The Realm.command\" on your Desktop to play."
echo "   (Pick a server, sign in, hit Play. Black-box fix is baked in.)"
