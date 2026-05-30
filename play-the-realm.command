#!/bin/zsh
# =====================================================================
#  Play The Realm Online on macOS (Apple Silicon)
#  Double-click this file to launch the game.
#
#  The magic line is WINEDLLOVERRIDES="av_libglesv2=d" below: it disables
#  the launcher's ANGLE renderer so the Avalonia UI falls back to software
#  rendering, which Wine paints correctly. Without it, the launcher is a
#  black box. See README.md for the full explanation.
# =====================================================================

# Locate the Wine binary (Homebrew "wine-stable" cask install path).
WINE="/Applications/Wine Stable.app/Contents/Resources/wine/bin/wine"
if [[ ! -x "$WINE" ]]; then
  # Fallback: try a plain `wine` on PATH.
  WINE="$(command -v wine)"
fi
if [[ -z "$WINE" || ! -x "$WINE" ]]; then
  echo "❌ Wine not found. Install it with:  brew install --cask --no-quarantine wine-stable"
  echo "Press any key to close."; read -k1; exit 1
fi

export WINEPREFIX="${WINEPREFIX:-$HOME/.wine}"
LAUNCHER="$WINEPREFIX/drive_c/Program Files (x86)/Digital Alchemy Studios/Launcher/das-launcher.exe"
if [[ ! -f "$LAUNCHER" ]]; then
  echo "❌ Launcher not found at:"
  echo "   $LAUNCHER"
  echo "Run setup.sh first, or install DAS-Launcher-v1_0_11_0.msi into your Wine prefix."
  echo "Press any key to close."; read -k1; exit 1
fi

# --- the fix ---
export WINEDLLOVERRIDES="av_libglesv2=d;dwmapi=n,b"  # disable ANGLE -> software render
export LIBGL_ALWAYS_SOFTWARE=1
export WINEDEBUG=-all                                # quiet logs

echo "Launching The Realm Online (software-render mode)…"
"$WINE" "$LAUNCHER"
