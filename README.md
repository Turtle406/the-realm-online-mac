# The Realm Online on a Mac

How to get **[The Realm Online](https://www.realmserver.com)** — the MMORPG from 1996 that is somehow still online and still being worked on — running on an Apple Silicon Mac (M1/M2/M3/M4).

![The Realm Online launcher running on macOS](images/launcher.png)

## Why I made this

I switched to a Mac almost 20 years ago, but I never quit The Realm — and I kept paying for my account the whole time. I kept a Windows machine around for a thing or two, but it always just collected dust, and it finally aged out. Not long ago I realized there wasn't a Microsoft OS in the house. I still wanted to play. So this is what came out of that.

I'd tried getting it running on the Mac a few times over the years and always hit the same wall: the launcher opens as a black box. The window's there but it's empty — no Play button, nothing to click. The game's actually running behind it (it'll even download your files), you just can't see any of it.

I'm not a developer, and the forum threads I found all pointed at the wrong fix. The thing that actually worked is one line. I figured I'm probably not the only Mac player who's been quietly paying for this game and staring at a black rectangle, so I wrote it down. If it gets a few more people back in and supporting the folks keeping a 25+ year old MMO alive, that's worth a first repo.

— Dan

## The short version

The launcher shows up black because of *how* it draws its window on a Mac under Wine. One Wine setting forces it to draw a different way, and then it works:

```
WINEDLLOVERRIDES="av_libglesv2=d"
```

That's the whole trick. Everything below is just how to get there starting from nothing — and an explanation of why, if you're curious.

## Does it work?

Confirmed working on my setup:

- **Apple M1 Pro**, macOS 26.5
- **Wine** 10.0 (the `wine-stable` Homebrew cask)
- Launcher v1.0.11, both the Despothes Grove and Mabon's Gamble clients

It should work on any Apple Silicon Mac, and almost certainly on Intel Macs too. But I've only tested it on mine — so if it **doesn't** work for you, please [open an issue](https://github.com/Turtle406/the-realm-online-mac/issues) and tell me what you ran and what happened. I'd genuinely like to help, and it'll make this guide better for the next person. If it *did* work for you, I'd love to hear that too.

## What's actually going on (if you care)

The launcher is a modern .NET 8 app built with [Avalonia](https://avaloniaui.net/). On Windows it draws its interface through something called ANGLE, which hands the drawing off to Direct3D (the graphics system). Running that under Wine on an Apple Silicon Mac, that hand-off quietly fails — the window comes up, the background image even shows, but the whole interface layer paints solid black.

The good part: Avalonia also ships a plain software renderer that draws everything on the CPU instead of the graphics card, and it'll switch to it automatically *if the graphics path won't load*. So the fix is just to stop that graphics path from loading. The file behind it is named `av_libglesv2.dll`, and `WINEDLLOVERRIDES="av_libglesv2=d"` tells Wine "don't load that," which kicks Avalonia over to software drawing. Wine paints that with no problem.

A lot of older guides tell you to disable hardware acceleration in the Windows registry for "WPF." That does nothing here — this launcher isn't WPF, it's Avalonia, which is a different thing with its own renderer. That's the part I wish someone had told me up front.

## Setup

You'll need [Homebrew](https://brew.sh). If you don't have it, paste this into Terminal:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### The easy way

```bash
git clone https://github.com/Turtle406/the-realm-online-mac.git
cd the-realm-online-mac
./setup.sh
```

That installs Wine, downloads the official launcher, installs it, and puts a **Play The Realm.command** file on your Desktop. Double-click that whenever you want to play.

### The manual way

If you'd rather do it by hand:

1. Install Wine:
   ```bash
   brew install --cask --no-quarantine wine-stable
   ```
2. Download the official launcher (grab the current link from the [launcher page](https://www.realmserver.com/digital-alchemy-launcher) — this repo doesn't host it):
   ```bash
   curl -L -o DAS-Launcher.msi \
     https://digital-alchemy-launcher.s3.us-east-1.amazonaws.com/DAS-Launcher-v1_0_11_0.msi
   ```
3. Install it into Wine:
   ```bash
   WINEPREFIX="$HOME/.wine" "/Applications/Wine Stable.app/Contents/Resources/wine/bin/wine" \
     msiexec /i DAS-Launcher.msi
   ```
4. Launch it with the fix (or just use the included [`play-the-realm.command`](./play-the-realm.command)):
   ```bash
   WINEPREFIX="$HOME/.wine" \
   WINEDLLOVERRIDES="av_libglesv2=d;dwmapi=n,b" \
   LIBGL_ALWAYS_SOFTWARE=1 \
   "/Applications/Wine Stable.app/Contents/Resources/wine/bin/wine" \
   "$HOME/.wine/drive_c/Program Files (x86)/Digital Alchemy Studios/Launcher/das-launcher.exe"
   ```

One thing worth saying: you do **not** need dotnet48, d3dcompiler, vcrun, DXVK, or any of the other winetricks stuff that comes up when you search this. I tried all of it. The launcher bundles its own .NET, so none of that matters. The only thing that actually fixed it was disabling ANGLE.

## Playing

Double-click **Play The Realm.command**, then:

- Pick a server. **Despothes Grove** is the free, classic 1996 server. **Mabon's Gamble** is the modern subscription server (its current expansion is *Whispers in the Woods*).
- Sign in (you can manage your account at [realmserver.com/account/mgmt](https://www.realmserver.com/account/mgmt)) and hit **Play**.

The first time, the launcher downloads the actual game client, then runs it. The game itself runs fine — the black-box thing was only ever the launcher.

## If something breaks

**You can't type in the game.** Click once *inside* the game window. Wine sometimes doesn't give the game keyboard focus until you click it — happens after you Alt-Tab or move it between monitors. It's not broken.

**The launcher is still black.** Your launch command needs `WINEDLLOVERRIDES="av_libglesv2=d"`. If you double-clicked the launcher's own icon instead of the `.command` script, it won't have it. Use the script.

**There's a yellow "update available — restart and update" bar.** Don't click it. It restarts the launcher without the fix and you're back to a black box. The current version works fine. (If you ever do need to update, install the new installer and launch it with the same setting.)

## About the game

The Realm Online has been online since **1996**, which is wild. It's kept going today by [Digital Alchemy Studios](https://www.realmserver.com) and a small community. If you play it, [throw them some support](https://www.realmserver.com) — the modern server runs on a subscription and that's what keeps the lights on for an MMO this old.

This is an unofficial fan guide. It's not affiliated with or endorsed by Digital Alchemy Studios, Virtual World Holdings, or Sierra, and it doesn't include any game files — just a link to the official installer. All trademarks belong to their owners.

If you're a developer who landed here for a different reason: the takeaway is that **a black-window .NET/Avalonia app under Wine can often be fixed with `WINEDLLOVERRIDES="av_libglesv2=d"`** to force software rendering.

## License

The scripts and writeup here are [MIT licensed](./LICENSE). The game and launcher are not mine and aren't covered by it.
