# First independent release

Linux installer and launcher for CircuitLord's Titanfall 2 VR mod.

## Changes

- Support for the upstream v4 release manifest.
- Improved PCVR version selection and download error handling.
- Integrated Gamescope support, enabled by default when available.
- Optional Gamescope package installation, startup logging and a temporary bypass option.
- Automated upstream validation and simulated Gamescope failure-handling tests.
- Updated installation, migration and troubleshooting documentation.

## Tested configuration

- Arch Linux with Sway/Wayland
- AMD Radeon RX 9070 XT
- SteamVR and Steam Frame
- Proton 11.0
- Titanfall 2 VR 1.0.33
- Northstar 1.31.13

## Known limitations

- Actual automatic Gamescope package installation on other distributions has not been tested.
- The latest launcher logging and bypass changes have passed automated syntax checks but have not been retested in VR.
- Standalone Steam Frame installations are not supported.

See the README for installation and update instructions.
