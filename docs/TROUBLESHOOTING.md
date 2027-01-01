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
| `Failed to Initialize Origin: The LSX server didn't respond within the set timeout` | If EA is already signed in, try `tf2vr --ea-silent` ([details](#failed-to-initialize-origin-lsx-timeout)). |
| Crash with code `0xC0000409` (3221226505) | Open `stderr.txt` in the newest `TF2VR/crashes/` folder. If it reports a backbuffer mismatch, see [Gamescope](#wayland-and-gamescope). If it says `negotiation failed`, see the next row. If you chose an old mod version, try `./install.sh --version latest`: old versions crashed on audio under Wine. ([why](TECHNICAL.md#why-did-older-versions-need-a-patched-proton)) |
| Crash with code `0xC0000409`, and `stderr.txt` says `negotiation failed with error -6` (WiVRn, Monado) | Proton's VR setup failed: no OpenVR bridge, or the VR runtime wasn't running with the headset connected when you launched. Install xrizer ([how](COMPATIBILITY.md#can-i-play-without-steamvr)), start WiVRn or Monado and connect the headset *before* `tf2vr`, then launch again. `launch.log` explains which part failed. When reporting it, attach `launch.log`, `~/.local/state/tf2vr/ea-app.log` and `~/.local/state/xrizer/xrizer.txt`. |
| The right eye lags behind the left when you turn your head | Your Proton's DXVK has the bug that causes this. Run `./install.sh` and pick another Proton; it marks the affected ones. ([why](COMPATIBILITY.md#which-proton-should-i-use)) |
| Crash in `MSVCP140.dll` right after the mod loads | Run `./install.sh` again. ([why](TECHNICAL.md#why-does-it-install-a-newer-vc-runtime)) |
| `install.sh`: `couldn't install the VC++ runtime` | Install `cabextract` and run `./install.sh` again, or run `protontricks 1237970 vcrun2022`. |
| `engine.txt` stops at `stage=openxr_instance` | Start SteamVR (or WiVRn / Monado), check the headset is detected, and check it's set as the OpenXR runtime. |
| The game runs, but the headset shows nothing | VR needs DXVK. Check `vulkaninfo --summary` shows Vulkan 1.3. ([why](TECHNICAL.md#why-does-the-launcher-ignore-some-of-my-settings)) |
| Controllers do nothing, and no hands show (Monado, WiVRn) | The mod doesn't support your controller type outside SteamVR yet. ([which ones](COMPATIBILITY.md#which-headsets-and-distros-work)) |
| A small white EA box stays on screen, or `install.sh` says the EA app is running | Run `tf2vr` once; it clears what older versions left behind. ([why](TECHNICAL.md#why-does-the-launcher-manage-the-ea-app)) |
| `Another mod replaced DirectX files` | Remove `dxgi.dll` and `d3d11.dll` (ReShade and similar) from the game folder. |
| `write dump: Invalid parameter` | Harmless; look for the real cause in the logs below. ([why](#what-does-write-dump-invalid-parameter-mean)) |
| The game closes about a minute after it starts, every time | Happens when your Steam library is on another drive. [Update](../README.md#update) to the latest scripts. |
| Achievements don't unlock in VR | [Update](../README.md#update) to the latest scripts. ([why](TECHNICAL.md#why-does-the-launcher-manage-the-ea-app)) |
| Discord shows SteamVR instead of Titanfall 2 | [Update](../README.md#update) to the latest scripts. ([why](TECHNICAL.md#why-does-discord-show-steamvr-instead-of-titanfall-2)) |
| Steam isn't found | Run `STEAM_DIR=/path/to/Steam ./install.sh`. |
| `install.sh`: `Titanfall 2 not found` or `installed in more than one place` | Point it at your copy: `./install.sh --game /path/to/Titanfall2 --prefix /path/to/prefix`. ([without Steam](ADVANCED.md#without-steam-ea-app)) |
| Which Wine prefix is mine? | The one the EA app is installed in. `install.sh` lists those it finds. To find it yourself: `grep -l Respawn ~/.local/share/Steam/steamapps/compatdata/*/pfx/system.reg` (for a non-Steam game in Steam; add your other Steam libraries' `compatdata` paths) prints `…/compatdata/<number>/pfx/system.reg`, and `…/compatdata/<number>` is the prefix. |
| `install.sh`: `… can't run the VR mod` | That Proton has no VR support, has the DXVK that makes the right eye lag, or needs a newer glibc than your system has. Pick another one from the list `./install.sh --check` shows. ([why](COMPATIBILITY.md#which-proton-should-i-use)) |
| `Proton's Wine can't run directly on this system` | You're on an ARM device. ([see here](COMPATIBILITY.md#can-i-play-on-a-steam-frame-or-other-arm-device)) |
| `install.sh`: `glibc … is too old` | Your distro release is too old for the current Proton. Upgrade to one with glibc 2.38 or newer. ([which ones](COMPATIBILITY.md#which-headsets-and-distros-work)) |

**Still stuck?** [Open an issue](https://github.com/GREYBE4RD/tf2vr-linux/issues) with these files. Collect them after the game has closed, or they'll be cut off:
- `~/.local/state/tf2vr/launch.log`, and `~/.local/state/tf2vr/ea-app.log` if VR didn't start (Proton's VR setup messages)
- `Titanfall2/TF2VR/plugins/Titanfall2VR-data/engine.txt`
- the newest `Titanfall2/TF2VR/logs/nslog*.txt`
- the newest folder in `Titanfall2/TF2VR/crashes/`

`Titanfall2/` is `<Steam library>/steamapps/common/Titanfall2`, or the folder the EA app installed it to. For a Proton log as well, launch with `tf2vr --proton-log`; it's saved to `~/.local/state/tf2vr/steam-1237970.log`.

## Failed to Initialize Origin: LSX timeout

If Titanfall 2 opens on the desktop but reports an LSX server timeout, the EA app may be hanging while it handles the game's request. See [issue #2](https://github.com/GREYBE4RD/tf2vr-linux/issues/2) for a reported workaround.

First, launch Titanfall 2 normally through Steam (or your usual EA game launcher), sign in to the EA app, then close the game. Try starting VR with:

```sh
tf2vr --ea-silent
```

This **opt-in** option starts `EADesktop.exe` with `-silent -mode=razor`, as Steam normally does. Without the flag, the launcher keeps starting the EA app in its normal windowed mode. Silent mode may hide sign-in and update prompts, so do not use it for initial EA app setup. If the EA app is already running, this flag cannot change its mode: close the EA app and try again. The workaround is user-reported, not yet verified on a fresh install.

## Wayland and Gamescope

Gamescope is recommended. On Arch Linux with Sway, an AMD Radeon RX 9070 XT and SteamVR streaming to a Steam Frame, PCVR mod 1.0.33 with Proton 11.0 crashes without Gamescope:

```text
Titanfall2VR: game backbuffer differs from OpenXR startup dimensions
```

The installer offers to install Gamescope if it is missing, using pacman, apt-get or dnf when available. It asks before requesting administrator permissions. If installation fails or the offer is declined, mod installation continues without Gamescope. You can also install it manually. On Arch Linux:

```sh
sudo pacman -S --needed gamescope
```

Choose Enabled (recommended) or Disabled in the installer. Enabled uses Gamescope when available, with a 1280 x 720 desktop window. No internal resolution override is needed on the tested setup.

The installer remembers your Gamescope preference across updates. To change it, run one of these commands from the installer directory:

- `./install.sh --auto-gamescope` (default: use Gamescope when installed)
- `./install.sh --gamescope` (require Gamescope)
- `./install.sh --no-gamescope` (disable Gamescope)

The interactive Enabled setting uses automatic mode. If Gamescope is not installed, it warns and launches without it, and uses Gamescope if it is installed later. The explicit `--gamescope` option requires Gamescope at launch when installation succeeded; if Gamescope cannot be installed during setup, the installer falls back to automatic mode.

If Gamescope fails to start, check `~/.local/state/tf2vr/launch.log` for Gamescope's output. To test without it for one launch, run `tf2vr --no-gamescope`. This does not change your saved preference. You can also combine it with `--proton-log` before any game arguments. If the game still crashes, check the mod crash logs described above.

The manual workaround for older launchers is:

```sh
gamescope -W 1280 -H 720 -- tf2vr
```

## What does `write dump: Invalid parameter` mean?

Nothing on its own. When the game quits with an error, `crash_monitor.exe` tries to save a memory dump of it, but the game has already exited, and Wine refuses. Look at the `process_exit … code=` line above it in `monitor.txt`, and at the Northstar log, for the real reason.
