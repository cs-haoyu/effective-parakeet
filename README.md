FYI This is ~95% vibed by GPT-6.2 Astra.

# Attack Weaver

A melee attack input mod for Warhammer 40,000: Darktide. Assign separate hold-to-repeat keybinds for light attacks, weapon specials, or a combination of the two.

## Download

**Current version: v0.1.2**

[**Download Attack Weaver v0.1.2 (ZIP)**](downloads/AttackWeaver_v0.1.2.zip?raw=true)

[Browse downloads](downloads/)

## Installation and updating

1. Install and enable [Darktide Mod Loader](https://www.nexusmods.com/warhammer40kdarktide/mods/19) and [Darktide Mod Framework (DMF)](https://www.nexusmods.com/warhammer40kdarktide/mods/8).
2. Close Darktide and download the ZIP above.
3. Extract the `AttackWeaver` folder into the game's `mods` directory. Replace the existing files if updating.
4. Add `AttackWeaver` on its own line in `mods/mod_load_order.txt` if it is not already listed.
5. Launch Darktide, open Mod Options → Attack Weaver, and assign your preferred keybinds.

## Settings

| Keybind | Function |
| --- | --- |
| **Light Weave** | Repeats light melee attacks while held. |
| **Special Weave** | Repeats weapon special attacks while held. |
| **Combined Weave** | Alternates between light and special attacks while held, advancing when the corresponding weapon action is detected. |

All keybinds are unassigned by default. Release the assigned key to stop repeating attacks. The mod targets melee weapons; individual weapon movesets can affect the resulting sequence.

## Changelog

### v0.1.2

- Corrected inputs for local prediction and online missions. This addresses attacks starting and snapping back when connected to a high latency mission server.

### v0.1.1

- Renamed the three keybind labels to Light Weave, Special Weave and Combined Weave.
- No changes to attack logic or saved keybind IDs.

### v0.1.0

- Initial release with three assignable hold-to-repeat attack modes.
