# Troubleshooting

[Back to the main README](../README.md)

## If something goes wrong

| What you see | What to do |
|---|---|
| The game starts flat | You used Steam's Play button. Start VR with `tf2vr`. |
| `tf2vr: command not found` | Run `~/.local/bin/tf2vr`, or [add `~/.local/bin` to your PATH](COMPATIBILITY.md#arch-cachyos-and-other-arch-based-distros). |
| `install.sh` prints `FAIL` | Install what it names, then run `./install.sh` again. |
| `invalid option name set: pipefail` or `$'\r': command not found` | The scripts got Windows line endings on the way to your PC. Run `sed -i 's/\r$//' install.sh tf2vr` in the tf2vr-linux folder, or download them again with `git clone`. |
| The game says you're logged out of Origin, then quits | [Update](../README.md#update) to the latest scripts. If the EA app's window asks you to sign in, do. ([why](TECHNICAL.md#why-does-the-launcher-manage-the-ea-app)) |
| Crash with code `0xC0000409` (3221226505) | Open `stderr.txt` in the newest `TF2VR/crashes/` folder. If it says `negotiation failed`, see the next row. If you chose an old mod version, try `./install.sh --version latest`: old versions crashed on audio under Wine. ([why](TECHNICAL.md#why-did-older-versions-need-a-patched-proton)) |
| Crash with code `0xC0000409`, and `stderr.txt` says `negotiation failed with error -6` (WiVRn, Monado) | Proton's VR setup failed: no OpenVR bridge, or the VR runtime wasn't running with the headset connected when you launched. Install xrizer ([how](COMPATIBILITY.md#can-i-play-without-steamvr)), start WiVRn or Monado and connect the headset *before* `tf2vr`, then launch again. `launch.log` explains which part failed. When reporting it, attach `launch.log`, `~/.local/state/tf2vr/ea-app.log` and `~/.local/state/xrizer/xrizer.txt`. |
| The right eye lags behind the left when you turn your head | Your Proton's DXVK has the bug that causes this. Run `./install.sh` and pick another Proton; it marks the affected ones. ([why](COMPATIBILITY.md#which-proton-should-i-use)) |
| Crash in `MSVCP140.dll` right after the mod loads | Run `./install.sh` again. ([why](TECHNICAL.md#why-does-it-install-a-newer-vc-runtime)) |
| `install.sh`: `couldn't install the VC++ runtime` | Install `cabextract` and run `./install.sh` again, or run `protontricks 1237970 vcrun2022`. |
| `engine.txt` stops at `stage=openxr_instance` | Start SteamVR (or WiVRn / Monado), check the headset is detected, and check it's set as the OpenXR runtime. |
| The game runs, but the headset shows nothing | VR needs DXVK. Check `vulkaninfo --summary` shows Vulkan 1.3. ([why](TECHNICAL.md#why-does-the-launcher-ignore-some-of-my-settings)) |
| Controllers do nothing, and no hands show (Monado, WiVRn) | The mod doesn't support your controller type outside SteamVR yet. ([which ones](#which-headsets-and-distros-work)) |
| A small white EA box stays on screen, or `install.sh` says the EA app is running | Run `tf2vr` once; it clears what older versions left behind. ([why](TECHNICAL.md#why-does-the-launcher-manage-the-ea-app)) |
| `Another mod replaced DirectX files` | Remove `dxgi.dll` and `d3d11.dll` (ReShade and similar) from the game folder. |
| `write dump: Invalid parameter` | Harmless; look for the real cause in the logs below. ([why](../README.md#what-does-write-dump-invalid-parameter-mean)) |
| The game closes about a minute after it starts, every time | Happens when your Steam library is on another drive. [Update](../README.md#update) to the latest scripts. |
| Achievements don't unlock in VR | [Update](../README.md#update) to the latest scripts. ([why](TECHNICAL.md#why-does-the-launcher-manage-the-ea-app)) |
| Discord shows SteamVR instead of Titanfall 2 | [Update](../README.md#update) to the latest scripts. ([why](ADVANCED.md#why-does-discord-show-steamvr-instead-of-titanfall-2)) |
| Steam isn't found | Run `STEAM_DIR=/path/to/Steam ./install.sh`. |
| `install.sh`: `Titanfall 2 not found` or `installed in more than one place` | Point it at your copy: `./install.sh --game /path/to/Titanfall2 --prefix /path/to/prefix`. ([without Steam](ADVANCED.md#without-steam-ea-app)) |
| Which Wine prefix is mine? | The one the EA app is installed in. `install.sh` lists those it finds. To find it yourself: `grep -l Respawn ~/.local/share/Steam/steamapps/compatdata/*/pfx/system.reg` (for a non-Steam game in Steam; add your other Steam libraries' `compatdata` paths) prints `…/compatdata/<number>/pfx/system.reg`, and `…/compatdata/<number>` is the prefix. |
| `install.sh`: `… can't run the VR mod` | That Proton has no VR support, has the DXVK that makes the right eye lag, or needs a newer glibc than your system has. Pick another one from the list `./install.sh --check` shows. ([why](COMPATIBILITY.md#which-proton-should-i-use)) |
| `Proton's Wine can't run directly on this system` | You're on an ARM device. ([see here](COMPATIBILITY.md#can-i-play-on-a-steam-frame-or-other-arm-device)) |
| `install.sh`: `glibc … is too old` | Your distro release is too old for the current Proton. Upgrade to one with glibc 2.38 or newer. ([which ones](#which-headsets-and-distros-work)) |

**Still stuck?** [Open an issue](https://github.com/GREYBE4RD/tf2vr-linux/issues) with these files. Collect them after the game has closed, or they'll be cut off:
- `~/.local/state/tf2vr/launch.log`, and `~/.local/state/tf2vr/ea-app.log` if VR didn't start (Proton's VR setup messages)
- `Titanfall2/TF2VR/plugins/Titanfall2VR-data/engine.txt`
- the newest `Titanfall2/TF2VR/logs/nslog*.txt`
- the newest folder in `Titanfall2/TF2VR/crashes/`

`Titanfall2/` is `<Steam library>/steamapps/common/Titanfall2`, or the folder the EA app installed it to. For a Proton log as well, launch with `tf2vr --proton-log`; it's saved to `~/.local/state/tf2vr/steam-1237970.log`.

## Wayland and Gamescope

On an earlier version of the mod, an Arch Linux system with Sway, an AMD Radeon RX 9070 XT, two 1920 × 1080 monitors and SteamVR required Gamescope to avoid a startup crash associated with the OpenXR backbuffer size. Try the normal launcher first. If the same problem occurs, install Gamescope (on Arch: `sudo pacman -S --needed gamescope`) and try:

```sh
gamescope -w 2780 -h 2780 -W 1280 -H 720 -- tf2vr
```

The dimensions are from the tested configuration, not mandatory headset settings. This workaround has not been retested with the current installer.

## Which headsets and distros work?

Tested on PikaOS (Debian sid) on Wayland, with an NVIDIA GPU, a Valve Index, SteamVR, GE-Proton11-11, mod 1.0.27 beta and Northstar 1.31.13 (earlier: Proton Experimental 11.0 and mod 1.0.10). The main menu and the campaign run in VR with tracked controllers and audio.

- **Other headsets:** polar421 has played the campaign on a Quest 3S through WiVRn with a similar setup. With these scripts, it works on CachyOS with WiVRn and a Quest 2 ([#9](https://github.com/a-Digi-a/tf2vr-linux/issues/9)), and on Bazzite with the WiVRn Flatpak and no SteamVR ([#5](https://github.com/a-Digi-a/tf2vr-linux/issues/5)).
- **Other distros:** anything x86_64 with **glibc 2.38 or newer** should work: Ubuntu 24.04+, Linux Mint 22+, Pop!_OS 24.04+, Debian 13+, Fedora 39+, and current Arch and its derivatives (see the [Arch notes](COMPATIBILITY.md#arch-cachyos-and-other-arch-based-distros)). Steam runs Proton inside its own runtime, which brings a newer glibc, but these scripts run Proton outside it, so your system's glibc has to be new enough. Ubuntu 22.04, Mint 21 and Pop!_OS 22.04 (2.35) and Debian 12 (2.36) are too old. `install.sh` checks this.
- **Untested:** SteamOS on x86 (Steam Deck), Flatpak Steam (`~/.var/app/com.valvesoftware.Steam/.local/share/Steam`), and EA-app copies through Faugus, Heroic, Lutris or Bottles.
- **Two GPUs:** the game has to render on a GPU that has a monitor attached, and it has to be the same GPU your VR runtime uses.
- **Controllers on Monado and WiVRn:** the mod has full input bindings only for **Valve Index** and **Oculus/Meta Touch** controllers, plus OpenXR's generic profile (hand position, select and menu only). SteamVR remaps any controller onto those, so on SteamVR everything works. Monado and WiVRn don't remap, so Vive wands, WMR controllers and others may get no input in the game ([#2](https://github.com/a-Digi-a/tf2vr-linux/issues/2)). Adding them needs a change in the mod itself; tell CircuitLord on the [mod's Discord](https://discord.gg/MTKwud2cCP).

Reports welcome.
