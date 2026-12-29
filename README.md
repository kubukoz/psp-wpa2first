# wpa2first

A PSP plugin that lets [wpa2psp](https://github.com/Kethen/wpa2psp) join networks offering **both WPA and WPA2** ("mixed mode"), without changing the router. It doesn't add WPA2 support itself: **you need both plugins**.

## The problem

With wpa2psp alone, a mixed WPA/WPA2 network with AES loops between "connecting to access point" and "exchanging key information". When a network offers AES under both WPA and WPA2, the PSP's own Wi-Fi driver (`sceWlan_Driver`) discards the WPA2 half and joins with WPA. wpa2psp then does a WPA2 key exchange, so the two sides never agree.

wpa2first changes one branch in the driver so that it discards the WPA half instead.

## Install

1. Install wpa2psp.
2. Download `wpa2first.prx` from the [latest release](https://github.com/kubukoz/psp-wpa2first/releases/latest) and copy it to `ms0:/seplugins/`. To build it yourself, run `nix build` and use `result/seplugins/wpa2first.prx`.
3. Have both lines in `ms0:/seplugins/vsh.txt` (main menu) and `ms0:/seplugins/game.txt` (games):

   ```
   ms0:/seplugins/wpa2psp.prx 1
   ms0:/seplugins/wpa2first.prx 1
   ```

4. Turn the PSP fully off and on, then set the network up with **WPA-PSK (AES)**.

If the PSP misbehaves, hold R while turning it on and disable the plugin in the recovery menu.

## Compatibility and safety

- Tested on one PSP-3000 with firmware 6.61 PRO-C. Nothing else has been tried.
- Only RAM is changed, never the flash. The plugin looks for the exact instructions it expects, and does nothing if they aren't there exactly once.
- Networks that offer only WPA or only WPA2 should be unaffected by the changed branch.
- The flake builds on Apple Silicon Macs only. Elsewhere, `make` should work with [pspdev](https://github.com/pspdev/pspdev) installed.

## Licence

Copyright 2026 Jakub Kozłowski. Licensed under the [Apache License 2.0](LICENSE).
