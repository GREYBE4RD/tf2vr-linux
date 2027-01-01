# Titanfall 2 VR on Linux

Play [CircuitLord's Titanfall 2 VR mod](https://github.com/CircuitLord/CircuitLordVRModInstaller) on Linux. The official installer only runs on Windows. This repo does the same job on Linux, and includes compatibility fixes for running the mod under Proton.

- Your normal Titanfall 2 stays unmodded. The mod lives in its own `TF2VR` profile, with its own campaign save.
- Everything comes from the official release links, checked against the official checksums. This repo contains no game or mod files.

This independently maintained community project provides continued Linux and Proton support for Titanfall 2 VR.

## What you need

- An **x86_64** Linux PC with a current distro (glibc 2.38 or newer, [details](docs/COMPATIBILITY.md#which-headsets-and-distros-work)). A standalone Steam Frame or other ARM device can't run this ([why](docs/COMPATIBILITY.md#can-i-play-on-a-steam-frame-or-other-arm-device)).
- **Titanfall 2 on Steam**, or from the **EA app** run through Faugus, Heroic, Lutris or Bottles ([without Steam](docs/ADVANCED.md#without-steam-ea-app))
- **Proton** with VR support: Proton Experimental, GE-Proton, Proton-CachyOS... The one you already run Titanfall 2 with is fine ([which ones](docs/COMPATIBILITY.md#which-proton-should-i-use)). If you have none, `install.sh` downloads GE-Proton itself.
- A **VR runtime**: SteamVR (Settings → OpenXR → "Set SteamVR as OpenXR runtime"), or WiVRn / Monado without SteamVR ([what that needs](docs/COMPATIBILITY.md#can-i-play-without-steamvr))
- **Gamescope (recommended):** prevents OpenXR backbuffer crashes on some systems. The installer offers to install it if missing. The launcher uses it by default when installed. See [Gamescope setup](docs/TROUBLESHOOTING.md#wayland-and-gamescope).
- A few tools:
  - Arch, CachyOS, EndeavourOS: `sudo pacman -S --needed git curl python unzip cabextract`
  - Debian, Ubuntu: `sudo apt install git python3 curl unzip cabextract`
  - Fedora: `sudo dnf install git python3 curl unzip cabextract`
- Recommended Gamescope packages (optional; the installer also offers to install Gamescope):
  - Arch, CachyOS, EndeavourOS: `sudo pacman -S --needed gamescope`
  - Debian, Ubuntu: `sudo apt install gamescope`
  - Fedora: `sudo dnf install gamescope`
  - Package availability depends on the distribution and release.
- About 2 GB of free disk space

## Install

1. **Start Titanfall 2 once from Steam, the normal way.** Sign in to the EA app, wait for the main menu, then quit.
2. **Run the installer:**
   ```sh
   git clone https://github.com/GREYBE4RD/tf2vr-linux.git
   cd tf2vr-linux
   ./install.sh
   ```
   It checks your system first and tells you if anything is missing. Then it asks which mod version and which Proton to use. Enter keeps the Proton Steam runs Titanfall 2 with. Gamescope defaults to Enabled when available and remembers your choice on updates. If it is missing, the installer offers to install it; declining or a failed package installation does not stop mod installation.
3. **Keep Steam on the same Proton as VR.** If you picked a different one than Steam's, set **Titanfall 2 → Properties → Compatibility** to it too (restart Steam if it isn't listed). Normal and VR launches share one Wine prefix, and `install.sh` warns you when they don't match.

## Play

Put your headset on, then run `tf2vr` in a terminal or pick **Titanfall 2 VR** in your app menu. It starts SteamVR and the EA app for you, and closes the EA app when you quit. Gamescope is used automatically when enabled and installed. To bypass it for one launch, run `tf2vr --no-gamescope`.

> Steam's **Play** button always starts the normal, flat game. VR only starts through `tf2vr` or the Titanfall 2 VR menu entry.

If the EA app hangs and the game reports an Origin LSX timeout, try `tf2vr --ea-silent`. This starts the EA app with Steam's `-silent -mode=razor` options for that launch only. Sign in by launching Titanfall 2 normally first, since silent mode may hide EA sign-in or update screens. See [troubleshooting](docs/TROUBLESHOOTING.md#failed-to-initialize-origin-lsx-timeout).

For mod settings, controls and help with the mod itself, see [CircuitLord's Discord](https://discord.gg/MTKwud2cCP).

## Update

```sh
cd tf2vr-linux
git pull --ff-only
./install.sh
```

### Migrate an existing clone

If you previously cloned Monkellie's or a-Digi-a's repository, change the remote to this repository before updating. From your existing installer directory, run:

```sh
git remote set-url origin https://github.com/GREYBE4RD/tf2vr-linux.git && git pull --ff-only
```

If the pull succeeds, run `./install.sh`. If Git reports divergent history or conflicting local changes, keep the old directory and clone a fresh copy into a different directory:

```sh
git clone https://github.com/GREYBE4RD/tf2vr-linux.git tf2vr-linux-current && cd tf2vr-linux-current && ./install.sh
```

This does not require deleting your game, Proton prefix or campaign saves.

## Uninstall

Run `./install.sh --uninstall`. Your VR campaign saves are kept. Gamescope and the VC++ runtime are not removed. It also deletes `Proton-TF2VR` if an older version of these scripts made it, so switch Steam (Properties → Compatibility) or your launcher off that one first.

## Project history

Originally developed by Monkellie, the Linux installer and launcher are now independently maintained here. See also the [Titanfall 2 VR on Linux | Arch, SteamVR & Steam Frame Steam guide](https://steamcommunity.com/sharedfiles/filedetails/?id=3820598621). The guide describes an earlier tested setup; use the installation instructions above for the current installer.

## Further documentation

- [Compatibility](docs/COMPATIBILITY.md): Proton, distributions, headsets, Steam Frame, WiVRn and Monado.
- [Troubleshooting](docs/TROUBLESHOOTING.md): common errors, logs and the Gamescope workaround.
- [Advanced setup](docs/ADVANCED.md): EA app, version selection, custom paths and save transfers.
- [Technical details](docs/TECHNICAL.md): installer and launcher internals, historical fixes and EA authentication.

## Credits

- **Monkellie** for developing the original Linux installer and launcher.
- **[a-Digi-a](https://github.com/a-Digi-a/tf2vr-linux)** for keeping the project publicly available after Monkellie's repository closed.
- **[CircuitLord](https://github.com/CircuitLord/CircuitLordVRModInstaller)** for the Titanfall 2 VR mod and its MIT-licensed installer. Everything here follows that installer.
- **[polar421](https://github.com/polar421/Titanfall-2-VR-linux-fix)** for getting the mod running on Proton first, and for finding the cause of the old audio crash and the `mmdevapi.dll` fix.
- **[Northstar](https://github.com/R2Northstar/Northstar)**, the mod loader the VR mod runs on.

This is a community project. It isn't affiliated with or endorsed by Respawn, EA, Valve or CircuitLord.

## License

[MIT](LICENSE): use, copy, modify, share and sell it freely, as long as you keep the license notice. The mod, Northstar and the game have their own licenses and aren't included here.
