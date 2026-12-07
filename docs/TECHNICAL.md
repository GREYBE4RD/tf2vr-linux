# Technical details

[Back to the main README](../README.md)

## What does `install.sh` actually do?

It follows the official installer (`src/titanfall.rs`) step by step:
- It reads the mod releases and release channels (like beta) from CircuitLord's `manifest-v4.json`, and older versions from the `mod-packages` release on CircuitLord's GitHub, with their SHA-256 checksums. It reads the Northstar version, download URL and SHA-256 checksum from `src/titanfall.rs` at the Windows installer commit specified in the manifest. It selects the PCVR mod entry, not the standalone Steam Frame entry.
- It downloads both and checks their SHA-256 checksums.
- It runs the mod's own `asset_patcher.exe` under Proton, which builds the mod's game assets from your game files, then checks every file it built.
- It lays the files out the same way: Northstar and the mod in `Titanfall2/TF2VR`, and `Titanfall2VRLauncher.exe` next to the game. `Titanfall2.exe` is never touched.

On top of that, it:
- installs Microsoft's current VC++ runtime into the Titanfall 2 prefix, if the one there is too old
- offers to install Gamescope when missing and enables it by default when available; Gamescope wraps the launcher in a 1280 x 720 desktop window without overriding the internal resolution
- adds the `tf2vr` command in `~/.local/bin` and the Titanfall 2 VR app-menu entry
- adds `~/.local/share/tf2vr/discord-presence.py`, which the launcher uses to set your [Discord status](#why-does-discord-show-steamvr-instead-of-titanfall-2)

`./install.sh --check` runs only the checks and changes nothing. When you update, it installs a new mod release if there is one (unless you [chose a version](ADVANCED.md#choose-a-version) to stay on), and removes files the old version used that the new one doesn't. `./install.sh --force` reinstalls from scratch. `./install.sh --check-upstream` checks current PCVR metadata and download URLs without installing the mod. GitHub Actions checks Bash syntax, Gamescope selection and upstream availability.

## Why did older versions need a patched Proton?

Mod 1.0.10 captured game audio through `ActivateAudioInterfaceAsync("VAD\Process_Loopback")`. Wine doesn't know that device and returns an error, and the mod then crashed with `0xC0000409`. [polar421](https://github.com/polar421/Titanfall-2-VR-linux-fix) found this and fixed it by changing one jump in Proton's `mmdevapi.dll`, so the request landed on the default playback device. That patch only matched some Proton builds, so these scripts kept a patched copy of Proton Experimental.

Current mod versions run without it: 1.0.27 beta plays the campaign on an unpatched GE-Proton11-11. If an old mod version you chose crashes with `0xC0000409`, switch to `latest`.

## Why does it install a newer VC++ runtime?

The EA app installs `msvcp140.dll` 14.34 into the prefix. The mod is built with a newer compiler, and with that older runtime its `std::mutex` use reads a null pointer, so it crashes in `MSVCP140.dll` right after loading. Runtime 14.40 or newer fixes it, which is what an up-to-date Windows PC has.

Microsoft's installer sometimes does nothing under Wine. Then `install.sh` copies the DLLs out of it with `cabextract` or `bsdtar`, the way winetricks does. The runtime stays in the prefix after you uninstall; it's harmless.

## Why can't Steam's Play button start VR?

Steam always starts `Titanfall2.exe`, the normal game. The Proton you set in Steam only picks the Proton build. The VR mod starts through Northstar's launcher instead, the way the official installer's Play button does it. `tf2vr` does exactly that: `crash_monitor.exe` starts `Titanfall2VRLauncher.exe` with the TF2VR profile and the arguments from the mod's `launch.json`.

The launcher also sets `SteamGameId=1237970`. Proton's `steam.exe` only sets up its VR bridge (the OpenXR and Vulkan data `wineopenxr` reads from `HKCU\Software\Wine\VR`) for programs it thinks Steam started.

Copying CircuitLord's installer over `Titanfall2.exe` to run it in Proton is a dead end, and you don't need it: `install.sh` does the installer's job. Verify the game files in Steam to get `Titanfall2.exe` back, and remove any `PROTON_USE_WINED3D` or `WINEDLLOVERRIDES` launch options you added for it.

## Why does the launcher manage the EA app?

Titanfall 2 needs a signed-in EA app, and it checks the sign-in once, when it starts. So the launcher:
- **Starts the EA app and waits until it's signed in**, then starts the game. Older versions waited a fixed 8 seconds. When the EA app took longer, the game decided you were logged out of Origin and quit (exit code 274).
- **Tells the game which EA product it is.** When Steam starts Titanfall 2, EA's launcher gives the game `ContentId=Origin.OFR.50.0001456`, the EA offer your Steam copy is linked to. Without it, the game falls back to its built-in ID, the EA app can't match the session to your copy, and it refuses every achievement ("Entitlement not found" in `EADesktopVerbose.log`). The launcher sets the same value. The EA app still checks that you own the game. For EA-app copies it sets nothing, because the built-in ID is the one the EA store uses.
- **Deletes the EA app's `backgroundservice.ini` first.** A session that was ended by force leaves this file behind. If the next EA background service happens to get the same Wine process ID, the EA app trusts the old port in the file and signs in 20 seconds late.
- **Closes the EA app and its Wine session when you quit.** `proton run` doesn't return while the EA app is open, and Steam keeps showing Titanfall 2 as running. So the launcher follows `crash_monitor.exe` instead, reports the game's exit code, and then ends the session.
- **Cleans up after Wine.** With the kernel's ntsync driver, which Proton 11 uses whenever `/dev/ntsync` exists, Wine processes that are waiting when the wineserver exits never wake up again. One of them is `explorer.exe`, whose tray window keeps showing the EA icon: the white box. The launcher ends whatever outlives the wineserver, after each session and before the next launch.

## Why does the launcher ignore some of my settings?

The launcher doesn't go through Steam, so Steam launch options don't apply, but variables you set globally (for example in `/etc/environment` or `~/.config/environment.d`) do. It removes these, with a warning:
- `PROTON_USE_WINED3D`: VR needs DXVK. Proton's OpenXR bridge hands the game's frames to the headset as DXVK textures, so with wined3d the headset shows nothing. If Titanfall 2 only starts with wined3d, your GPU or driver can't run DXVK, which needs Vulkan 1.3.
- `PROTON_ENABLE_WAYLAND` and `PROTON_USE_WAYLAND`: the EA app and VR are only tested with Wine's X11 driver. The launcher sets both to `0`, because some Proton builds (Wineland) turn Wine's Wayland driver on by default.
- `MANGOHUD`: overlays aren't tested with the EA app and VR.

## Why does Discord show SteamVR instead of Titanfall 2?

Discord recognises games by their program name, and it doesn't know `Titanfall2VRLauncher.exe`. So all it detects during a VR session is SteamVR's status window, or `crash_monitor`. The mod's own Discord plugin can't fix that: it looks for Discord on a Windows pipe, and under Wine nothing connects that pipe to Linux Discord. Its `[DSCRD-RPC] waiting for handshake...` line in the nslog never gets an answer.

So the launcher sets your status itself, through Discord's local socket: **Playing Titanfall 2 VR**, with the chapter, difficulty and play time, under Titanfall 2's icon. Discord ranks a status with details like these above apps it only detected, so this one shows instead of SteamVR, for you and for your friends. It works with the Discord app (native, Flatpak or Snap) and with Vesktop, and it clears when the game closes. `launch.log` says `Discord: showing "Playing Titanfall 2 VR"` once it's connected.

SteamVR can still appear as a second activity on your own profile. To remove it completely, turn off its detection in Discord's **Settings → Registered Games**.
