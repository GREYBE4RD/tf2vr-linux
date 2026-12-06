# Advanced setup

[Back to the main README](../README.md)

## Without Steam (EA app)

If you own Titanfall 2 on the EA app and run it with Proton through Faugus, Heroic, Lutris or Bottles, nothing here needs Steam:

1. **In your launcher, install the EA app and sign in, then install Titanfall 2 with it** (on any drive, an SD card included) and start the game once the normal way. Then quit.
2. **Run the installer:**
   ```sh
   git clone https://github.com/GREYBE4RD/tf2vr-linux.git
   cd tf2vr-linux
   ./install.sh
   ```
   It looks through the Wine prefixes of Faugus (`~/Faugus`), Heroic and Lutris (`~/Games`), Bottles and `~/.wine`, and through Steam's `compatdata` if you added the EA app to Steam as a non-Steam game. It reads where the EA app installed Titanfall 2 from each prefix's registry, so it also finds the game on another drive or an SD card. If it finds none or several, point it at yours: `./install.sh --game /path/to/Titanfall2 --prefix /path/to/prefix`.
   It lists the Proton builds it finds and asks which one VR should use. If you have none that can run VR, it downloads [GE-Proton11-11](https://github.com/GloriousEggroll/proton-ge-custom/releases/tag/GE-Proton11-11) (about 565 MB, checked against its published checksum) into `~/.local/share/Steam/compatibilitytools.d`.
3. **In your launcher, set the EA app's (and Titanfall 2's) Proton to the same one,** so the normal game and VR use the same Wine. `install.sh` prints which one at the end. If your launcher doesn't list it, choose that folder as a custom Proton.
4. **Play with `tf2vr`**, as below. In Heroic you can also add `~/.local/bin/tf2vr` as a native Linux app.

Starting the game from your launcher keeps starting the normal, flat game.

## Choose a version

`./install.sh` asks which mod version to install, and Enter keeps the one you picked last time:

- **latest**: the current release, and new releases when you update. This is the default.
- **beta**: CircuitLord's beta. Like the official installer, you get the release instead whenever it's newer than the beta.
- **a specific version**, e.g. `1.0.24`, to stay on it (beta builds are listed as `beta-1.0.22`). Updating keeps that version until you pick another.

Without the question, e.g. from a script:

```sh
./install.sh --version latest     # or beta, or 1.0.24
./install.sh --list-versions      # what can be installed
```

Older versions are offered for as long as CircuitLord keeps them on GitHub.

## Transfer an existing Windows VR campaign save

With the game closed, back up the destination save before copying the Windows VR save.

- Windows: `%LOCALAPPDATA%\Respawn\Titanfall2_VR\profile\savegames\savegame.sav`
- Linux (Steam): `<Steam library>/steamapps/compatdata/1237970/pfx/drive_c/users/steamuser/AppData/Local/Respawn/Titanfall2_VR/profile/savegames/savegame.sav`

Use the actual location of the game's Proton prefix if it is in a different Steam library. Keep the VR save separate from the normal campaign save.

## Why does Discord show SteamVR instead of Titanfall 2?

Discord recognises games by their program name, and it doesn't know `Titanfall2VRLauncher.exe`. So all it detects during a VR session is SteamVR's status window, or `crash_monitor`. The mod's own Discord plugin can't fix that: it looks for Discord on a Windows pipe, and under Wine nothing connects that pipe to Linux Discord. Its `[DSCRD-RPC] waiting for handshake...` line in the nslog never gets an answer.

So the launcher sets your status itself, through Discord's local socket: **Playing Titanfall 2 VR**, with the chapter, difficulty and play time, under Titanfall 2's icon. Discord ranks a status with details like these above apps it only detected, so this one shows instead of SteamVR, for you and for your friends. It works with the Discord app (native, Flatpak or Snap) and with Vesktop, and it clears when the game closes. `launch.log` says `Discord: showing "Playing Titanfall 2 VR"` once it's connected.

SteamVR can still appear as a second activity on your own profile. To remove it completely, turn off its detection in Discord's **Settings → Registered Games**.
