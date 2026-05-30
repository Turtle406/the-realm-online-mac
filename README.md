# Play The Realm Online on a Mac (Apple Silicon) 🗡️

A short, working guide to run **[The Realm Online](https://www.realmserver.com)** — the 1996 MMORPG, still run today by [Digital Alchemy Studios](https://www.realmserver.com) — on a modern **Apple Silicon Mac** (M1/M2/M3/M4) using Wine.

The game runs great under Wine. The catch is the **launcher**: out of the box it opens as a **black box** with no visible UI, so you can never reach the Play button. This repo explains *why* that happens and gives you a one-line fix plus a double-click launcher.

> **TL;DR** — The launcher renders through a GPU path (ANGLE → Direct3D) that paints black under Wine on Apple Silicon. Forcing it to **software rendering** with one Wine setting fixes it completely:
> ```
> WINEDLLOVERRIDES="av_libglesv2=d"
> ```

---

## The problem

The Digital Alchemy launcher is a modern **.NET 8 + [Avalonia](https://avaloniaui.net/) 11** app. On Windows, Avalonia draws its UI through **ANGLE**, which translates OpenGL ES → **Direct3D 11**. Under Wine on Apple Silicon that chain "succeeds" but renders **nothing** — you get a window where the background image shows but the entire UI layer is a solid black rectangle. The app is actually running fine (it even downloads your game files in the background); you just can't see or click anything.

Older guides blame WPF and tell you to set `Avalon.Graphics\DisableHWAcceleration` in the registry. That does nothing here — **this launcher isn't WPF, it's Avalonia**, which has its own renderer.

## The fix

Avalonia ships a **software (CPU) renderer** (SkiaSharp) right alongside its GPU renderer, and it will fall back to software automatically **if the GPU/ANGLE path fails to load**. So we just stop ANGLE from loading.

Avalonia names its ANGLE DLL with an `av_` prefix — `av_libglesv2.dll` — so the magic Wine setting is:

```bash
WINEDLLOVERRIDES="av_libglesv2=d"   # disable ANGLE -> Avalonia falls back to software rendering
```

With that, the launcher paints perfectly, you reach the Play button, and the game launches.

---

## Setup from scratch

### Prerequisites
- An Apple Silicon Mac (this also works on Intel Macs)
- [Homebrew](https://brew.sh) — if you don't have it:
  ```bash
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  ```

### Option A — automated (recommended)

```bash
git clone https://github.com/YOUR_USERNAME/the-realm-online-mac.git
cd the-realm-online-mac
./setup.sh
```

`setup.sh` installs Wine, downloads the **official** launcher installer, installs it into your Wine prefix, and drops a **`Play The Realm.command`** on your Desktop. Then just double-click that to play.

### Option B — manual

1. **Install Wine:**
   ```bash
   brew install --cask --no-quarantine wine-stable
   ```
2. **Download the official launcher** (this repo does not redistribute it):
   ```bash
   curl -L -o DAS-Launcher.msi \
     https://digital-alchemy-launcher.s3.us-east-1.amazonaws.com/DAS-Launcher-v1_0_11_0.msi
   ```
   *(Always grab the current link from the [official launcher page](https://www.realmserver.com/digital-alchemy-launcher).)*
3. **Install it into Wine:**
   ```bash
   WINEPREFIX="$HOME/.wine" "/Applications/Wine Stable.app/Contents/Resources/wine/bin/wine" \
     msiexec /i DAS-Launcher.msi
   ```
4. **Launch with the fix** (use the included [`play-the-realm.command`](./play-the-realm.command), or run directly):
   ```bash
   WINEPREFIX="$HOME/.wine" \
   WINEDLLOVERRIDES="av_libglesv2=d;dwmapi=n,b" \
   LIBGL_ALWAYS_SOFTWARE=1 \
   "/Applications/Wine Stable.app/Contents/Resources/wine/bin/wine" \
   "$HOME/.wine/drive_c/Program Files (x86)/Digital Alchemy Studios/Launcher/das-launcher.exe"
   ```

> **You do NOT need** `dotnet48`, `d3dcompiler_47`, `vcrun`, DXVK, or any winetricks verbs. The launcher is self-contained (it bundles its own .NET runtime). The *only* thing that matters is disabling ANGLE. Those other steps are red herrings from older guides.

---

## Playing

1. Double-click **`Play The Realm.command`** (on your Desktop after setup).
2. Pick your server:
   - **Despothes Grove** — the free, classic 1996 server.
   - **Mabon's Gamble** — the modern subscription server (current expansion: *Whispers in the Woods*).
3. Sign in (manage accounts at [realmserver.com/account/mgmt](https://www.realmserver.com/account/mgmt)) and hit **Play**.

The launcher downloads the actual game client (an SDL2-based Win32 client) the first time, then launches it. The game client itself renders fine under Wine — no special flags needed.

---

## Troubleshooting

**I can't type in the game.** Click once *inside* the game window — Wine sometimes doesn't hand keyboard focus to the game until you click it. Happens after Alt-Tab or switching monitors. Not a bug.

**The launcher is still a black box.** Make sure your launch command includes `WINEDLLOVERRIDES="av_libglesv2=d"`. If you're double-clicking the launcher's own icon instead of the `.command` script, it won't have the override. Always launch via the script.

**"Launcher update available — click here to restart and update."** Don't click it. The in-app updater relaunches the launcher through its own process *without* the override, and the black box comes back. The current build works fine. If you ever truly need the update, install the new MSI and launch it with the same override.

**Screen Recording / permissions prompts.** None of this needs them. (That's only relevant if you're scripting screenshots.)

---

## Why this matters / credits

The Realm Online has been continuously online since **1996** and is kept alive today by **[Digital Alchemy Studios](https://www.realmserver.com)** and a small, dedicated community. If you enjoy it, **[support the devs](https://www.realmserver.com)** — the modern server runs on a subscription, and indie revivals like this survive on exactly that.

This repo is an **unofficial** community guide. It is **not affiliated** with or endorsed by Digital Alchemy Studios, Virtual World Holdings, or Sierra. It does not redistribute any game files — it only links to the official installer. All trademarks belong to their owners.

The technical insight here generalizes: **if any .NET/Avalonia app shows a black window under Wine, try `WINEDLLOVERRIDES="av_libglesv2=d"` to force software rendering.**

## License

The scripts and documentation in this repo are released under the [MIT License](./LICENSE). The game and launcher are not covered by this license.
