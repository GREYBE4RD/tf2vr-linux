# Titanfall 2 VR on Linux

Play [CircuitLord's Titanfall 2 VR mod](https://github.com/CircuitLord/CircuitLordVRModInstaller) on Linux. The official installer only runs on Windows. This repo does the same job on Linux, and fixes the crashes the mod hits under Proton.

- Your normal Titanfall 2 stays unmodded. The mod lives in its own `TF2VR` profile, with its own campaign save.
- Everything comes from the official release links, checked against the official checksums. This repo contains no game or mod files.

This independently maintained community project provides continued Linux and Proton support for Titanfall 2 VR.

## What you need

- An **x86_64** Linux PC with a current distro (glibc 2.38 or newer, [details](docs/TROUBLESHOOTING.md#which-headsets-and-distros-work)). A standalone Steam Frame or other ARM device can't run this ([why](docs/COMPATIBILITY.md#can-i-play-on-a-steam-frame-or-other-arm-device)).
- **Titanfall 2 on Steam**, or from the **EA app** run through Faugus, Heroic, Lutris or Bottles ([without Steam](docs/ADVANCED.md#without-steam-ea-app))
- **Proton** with VR support: Proton Experimental, GE-Proton, Proton-CachyOS... The one you already run Titanfall 2 with is fine ([which ones](docs/COMPATIBILITY.md#which-proton-should-i-use)). If you have none, `install.sh` downloads GE-Proton itself.
- A **VR runtime**: SteamVR (Settings → OpenXR → "Set SteamVR as OpenXR runtime"), or WiVRn / Monado without SteamVR ([what that needs](docs/COMPATIBILITY.md#can-i-play-without-steamvr))
- A few tools:
  - Arch, CachyOS, EndeavourOS: `sudo pacman -S --needed python unzip cabextract`
  - Debian, Ubuntu: `sudo apt install python3 curl unzip cabextract`
  - Fedora: `sudo dnf install python3 curl unzip cabextract`
- About 2 GB of free disk space

## Install

1. **Start Titanfall 2 once from Steam, the normal way.** Sign in to the EA app, wait for the main menu, then quit.
2. **Run the installer:**
   ```sh
   git clone https://github.com/GREYBE4RD/tf2vr-linux.git
   cd tf2vr-linux
   ./install.sh
   ```
   It checks your system first and tells you if anything is missing. Then it asks which mod version and which Proton to use. Enter keeps the Proton Steam runs Titanfall 2 with.
3. **Keep Steam on the same Proton as VR.** If you picked a different one than Steam's, set **Titanfall 2 → Properties → Compatibility** to it too (restart Steam if it isn't listed). Normal and VR launches share one Wine prefix, and `install.sh` warns you when they don't match.

## Play

Put your headset on, then run `tf2vr` in a terminal or pick **Titanfall 2 VR** in your app menu. It starts SteamVR and the EA app for you, and closes the EA app when you quit.

> Steam's **Play** button always starts the normal, flat game. VR only starts through `tf2vr` or the Titanfall 2 VR menu entry.

For mod settings, controls and help with the mod itself, see [CircuitLord's Discord](https://discord.gg/MTKwud2cCP).

## Project history

Originally developed by Monkellie, the Linux installer and launcher are now independently maintained here. See also the [Titanfall 2 VR on Linux | Arch, SteamVR & Steam Frame Steam guide](https://steamcommunity.com/sharedfiles/filedetails/?id=3820598621). The guide describes an earlier tested setup; use the installation instructions above for the current installer.

## Update

```sh
cd tf2vr-linux
git pull
./install.sh
```

## Uninstall

Run `./install.sh --uninstall`. Your VR campaign saves are kept. It also deletes `Proton-TF2VR` if an older version of these scripts made it, so switch Steam (Properties → Compatibility) or your launcher off that one first.

### What does `write dump: Invalid parameter` mean?

Nothing on its own. When the game quits with an error, `crash_monitor.exe` tries to save a memory dump of it, but the game has already exited, and Wine refuses. Look at the `process_exit … code=` line above it in `monitor.txt`, and at the Northstar log, for the real reason.

## Further documentation

- [Compatibility](docs/COMPATIBILITY.md): Proton, distributions, headsets, Steam Frame, WiVRn and Monado.
- [Troubleshooting](docs/TROUBLESHOOTING.md): common errors, logs and the Gamescope workaround.
- [Advanced setup](docs/ADVANCED.md): EA app, version selection, custom paths and save transfers.
- [Technical details](docs/TECHNICAL.md): installer and launcher internals, historical fixes and EA authentication.

## Credits

- **Monkellie** for developing the original Linux installer and launcher.
- **[a-Digi-a](https://github.com/a-Digi-a/tf2vr-linux)** for keeping the project publicly available after Monkellie's repository closed.
- **[CircuitLord](https://github.com/CircuitLord/CircuitLordVRModInstaller)** for the Titanfall 2 VR mod and its installer (MIT). Everything here follows that installer.
- **[polar421](https://github.com/polar421/Titanfall-2-VR-linux-fix)** for getting the mod running on Proton first, and for finding the cause of the old audio crash and the `mmdevapi.dll` fix.
- **[Northstar](https://github.com/R2Northstar/Northstar)**, the mod loader the VR mod runs on.

This is a community project. It isn't affiliated with or endorsed by Respawn, EA, Valve or CircuitLord.
