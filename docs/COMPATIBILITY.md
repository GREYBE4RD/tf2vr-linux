# Compatibility

[Back to the main README](../README.md)

## Which Proton should I use?

Whichever you like, as long as it has VR support: Proton Experimental, Proton Hotfix, GE-Proton, Proton-CachyOS, Proton-EM and Wineland can all run it. Wineland's EA app may fail to start on NVIDIA (`Failed to create OpenGL context`).

`install.sh` uses the Proton Steam runs Titanfall 2 with (Properties → Compatibility, or Steam's default for all games). An interactive run lists every Proton it finds in Steam's, Heroic's and umu's Proton folders and lets you pick another, and `./install.sh --proton NAME` picks one without asking (the folder name, like `GE-Proton11-11`, or the folder). If you keep Steam's, VR follows Steam: after switching Titanfall 2 to another Proton, run `./install.sh` again, and `tf2vr` warns at launch until you do. Without Steam it uses Proton Experimental, or else the newest build it finds, and downloads GE-Proton11-11 if there's none.

Keep Steam (or your launcher) and VR on the same Proton. Normal and VR launches share one Wine prefix, and switching Wine versions on a prefix makes Proton upgrade or downgrade it every time, which breaks things.

It won't use a build that can't run the mod:
- no VR support (`wineopenxr.dll` and `vrclient_x64.dll`), like Proton 4.11
- DXVK `v3.1.1-60` to `v3.1.1-67` (Proton Experimental and Hotfix from about 5 to 13 October 2026). That DXVK can finish a frame before the game has submitted the right eye's rendering, so the headset shows the right eye one frame late ([#4](https://github.com/a-Digi-a/tf2vr-linux/issues/4), found by Molier). `tf2vr` warns at launch too.
- a newer glibc than your system has ([which distros](#which-headsets-and-distros-work))

`./install.sh --check` lists what it found, and `launch.log` shows which Proton and DXVK each launch used.

Older versions of these scripts made `compatibilitytools.d/Proton-TF2VR`, a 1.5 GB patched copy of Proton Experimental ([why](TECHNICAL.md#why-did-older-versions-need-a-patched-proton)). It still works, but it isn't needed any more. `install.sh` offers to delete it once neither Steam nor VR uses it.

## Arch, CachyOS and other Arch-based distros

- **`~/.local/bin` isn't on your PATH by default**, so a plain `tf2vr` isn't found. Use the app-menu entry, run `~/.local/bin/tf2vr`, or add it to your PATH: `export PATH="$HOME/.local/bin:$PATH"` in `~/.bashrc` or `~/.zshrc`, or `fish_add_path ~/.local/bin` in fish.
- **`python` and `unzip` aren't part of a minimal install:** `sudo pacman -S --needed python unzip cabextract`.
- **A few libraries come from your system**, because the scripts run Proton directly rather than inside Steam's runtime: `gnutls` (the EA app needs it to sign in), `vulkan-icd-loader`, `libx11` and `libpulse`. `install.sh` checks for them.
- **Wine plays sound through PulseAudio.** With PipeWire, install `pipewire-pulse`, or the game has no sound.
- **Arch and CachyOS kernels ship ntsync**, which made older versions of these scripts leave hung Wine processes behind after you quit. [Update](../README.md#update) to the latest scripts.

## Can I play on a Steam Frame or other ARM device?

Not on the headset itself. A standalone Steam Frame is an ARM device, so it runs x86 games through FEX emulation inside Steam's own runtime. These scripts start Proton's x86 Wine directly, outside Steam, which can't work there. `install.sh` stops with "Proton's Wine can't run directly on this system" before changing anything.

**Instead, run the game on a PC and stream it to the headset:**
- **From an x86_64 Linux PC:** follow [Install](../README.md#install) on the PC and make SteamVR the active OpenXR runtime. Connect the headset to the PC's SteamVR through Steam's PC VR streaming (on the Frame, with its wireless adapter). Then start SteamVR on the PC and run `tf2vr`.
- **From a Windows PC:** you don't need these scripts. Use [CircuitLord's official installer](https://github.com/CircuitLord/CircuitLordVRModInstaller), connect the headset to SteamVR, and press Play in the installer.

PCVR streaming to a Steam Frame was tested with Arch Linux, Sway, an AMD Radeon RX 9070 XT, SteamVR, Proton 11.0 and PCVR mod 1.0.33. The [Gamescope workaround](TROUBLESHOOTING.md#wayland-and-gamescope) was required on this setup. This does not establish standalone ARM support.

## Can I play without SteamVR?

Yes, with WiVRn or Monado as your OpenXR runtime. Start it and connect the headset, then run `tf2vr`. The launcher only starts SteamVR when SteamVR is your OpenXR runtime.

Proton needs one more piece: an **OpenVR bridge**, xrizer or OpenComposite. Before the game can use OpenXR, Proton starts the OpenVR runtime named in `~/.config/openvr/openvrpaths.vrpath` to ask which Vulkan extensions VR needs. Without one that starts, Proton's OpenXR refuses to load (`negotiation failed with error -6` in `TF2VR/crashes/…/stderr.txt`), and the game crashes with `0xC0000409` ([#11](https://github.com/a-Digi-a/tf2vr-linux/issues/11)). SteamVR only works as the bridge while it's running.

- **WiVRn Flatpak:** brings its own bridge and registers it when it starts. It needs to be allowed to write to `~/.config/openxr` and `~/.config/openvr` to do that ([#5](https://github.com/a-Digi-a/tf2vr-linux/issues/5)). `install.sh` checks, and prints the command if it can't:
  ```
  flatpak override --user --filesystem=xdg-config/openxr:create --filesystem=xdg-config/openvr:create io.github.wivrn.wivrn
  ```
  Restart WiVRn after that. The same applies after a WiVRn update: start WiVRn once before `tf2vr` so it registers the new version.
- **WiVRn from your distro's package, or Monado:** install [xrizer](https://github.com/Supreeeme/xrizer) (your distro's package, or build it and put it in `~/.local/share/xrizer`, so that `~/.local/share/xrizer/bin/linux64/vrclient.so` exists). If it isn't registered in `openvrpaths.vrpath`, `tf2vr` finds it in `~/.local/share/xrizer`, `/usr/lib`, `/usr/share` or `/opt` and uses it for the game only.

The bridge starts your OpenXR runtime, so WiVRn or Monado has to be running with the headset connected **before** you run `tf2vr`; `tf2vr` warns when it can't see `wivrn-server` or `monado-service`. `launch.log` shows the bridge each launch used (`OpenVR bridge: …`), and `./install.sh --check` shows it too. If OpenXR still can't start, `launch.log` says whether the bridge or the runtime failed, and xrizer writes its reason to `~/.local/state/xrizer/xrizer.txt`.

## Which headsets and distros work?

Current installer tested on Arch Linux with Sway/Wayland, AMD Radeon RX 9070 XT, SteamVR streaming to a Steam Frame, Proton 11.0, PCVR mod 1.0.33 and Northstar 1.31.13. Gamescope was required and the integrated launcher worked.

Earlier testing by the original project: PikaOS (Debian sid) on Wayland, with an NVIDIA GPU, a Valve Index, SteamVR, GE-Proton11-11, mod 1.0.27 beta and Northstar 1.31.13 (earlier: Proton Experimental 11.0 and mod 1.0.10). The main menu and the campaign run in VR with tracked controllers and audio.

- **Other headsets:** polar421 has played the campaign on a Quest 3S through WiVRn with a similar setup. With these scripts, it works on CachyOS with WiVRn and a Quest 2 ([#9](https://github.com/a-Digi-a/tf2vr-linux/issues/9)), and on Bazzite with the WiVRn Flatpak and no SteamVR ([#5](https://github.com/a-Digi-a/tf2vr-linux/issues/5)).
- **Other distros:** anything x86_64 with **glibc 2.38 or newer** should work: Ubuntu 24.04+, Linux Mint 22+, Pop!_OS 24.04+, Debian 13+, Fedora 39+, and current Arch and its derivatives (see the [Arch notes](#arch-cachyos-and-other-arch-based-distros)). Steam runs Proton inside its own runtime, which brings a newer glibc, but these scripts run Proton outside it, so your system's glibc has to be new enough. Ubuntu 22.04, Mint 21 and Pop!_OS 22.04 (2.35) and Debian 12 (2.36) are too old. `install.sh` checks this.
- **Untested:** SteamOS on x86 (Steam Deck), Flatpak Steam (`~/.var/app/com.valvesoftware.Steam/.local/share/Steam`), and EA-app copies through Faugus, Heroic, Lutris or Bottles.
- **Two GPUs:** the game has to render on a GPU that has a monitor attached, and it has to be the same GPU your VR runtime uses.
- **Controllers on Monado and WiVRn:** the mod has full input bindings only for **Valve Index** and **Oculus/Meta Touch** controllers, plus OpenXR's generic profile (hand position, select and menu only). SteamVR remaps any controller onto those, so on SteamVR everything works. Monado and WiVRn don't remap, so Vive wands, WMR controllers and others may get no input in the game ([#2](https://github.com/a-Digi-a/tf2vr-linux/issues/2)). Adding them needs a change in the mod itself; tell CircuitLord on the [mod's Discord](https://discord.gg/MTKwud2cCP).

Reports welcome.
