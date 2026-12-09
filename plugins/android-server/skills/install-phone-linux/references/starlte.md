---
title: Exynos Galaxy S9 flash and access
---

# Exynos Galaxy S9 flash and access

Use the [device profile](../assets/starlte.json) for URLs, filenames, byte counts, checksums, and partition names.
This profile covers the Exynos SM-G960F with codename `starlte`.
It uses Windows Samloader and Windows Platform Tools from WSL.
Use Bash, jq, and the WSL support tools for the checked steps.
Use a private WSL run directory that Windows processes can access through `wslpath -w`.
Make space for the release images, the compressed transfer files, and full backups of three partitions.

## Prepare the run

1. Put the three Linux images and the recovery image in the run directory.
2. Verify the Samloader archive against the profile before you extract the Windows executable.
3. Identify the stock restore firmware for the exact model and compatible bootloader revision.
4. Record the firmware source, verification result, and recovery procedure in `stock-restore.txt`.
5. Ask the owner to confirm that they saved the user data they need.
6. Run `s9-flash android` while the selected Android phone has an authorized ADB connection.

Invoke [the helper](../scripts/s9-flash) by its path.
Pass `--run-dir PATH --serial SERIAL --adb PATH` to each command.
Supply Windows `adb.exe` as the ADB executable.
For phases that write the phone, pass `--approve SERIAL` only when the owner approved the exact operation.

## Install recovery and Linux

1. Move the selected phone into Samsung Download Mode.
2. Confirm one connected Download Mode phone with product name SM-G960F and an unlocked bootloader on its screen.
3. Run `s9-flash recovery` with `--samloader PATH --confirm-download`.
4. Boot directly into TWRP so Android cannot restore the stock recovery.
5. Confirm the same USB phone in ADB recovery and run `s9-flash check`.
6. Run `s9-flash backup` to record the full boot, vendor, and system partition images.
7. Run `s9-flash write` after the backup verification passes.
8. Unmount user data and internal storage in TWRP.
9. Run `s9-flash format` after all three written ranges pass read-back verification.
10. Boot into Linux after the ext4 label check passes.

When TWRP is already active for the recorded phone, start at the recovery check.
Use Volume Down and Power to leave Download Mode.
When the display goes dark, hold Volume Up, Bixby, and Power to enter recovery. [TWRP device instructions](https://twrp.me/samsung/samsunggalaxys9.html)

The helper verifies the Download Mode partition table and writes only recovery in that mode.
TWRP writes the Linux image ranges in profile order.
When a write fails, keep TWRP running and save the exact error.
Confirm that the interrupted write has stopped before you retry.
Use the verified ranges and backups to choose a retry or the recorded restore procedure.
A retry skips ranges that already match.
The user data format requires a separate helper command. [Community Nura release](https://github.com/philipplinux/s9-postmarketos/releases/tag/v2026.10.16-s9)

## Set up access

Use the on-phone Network screen to select USB networking.
If NCM appears on Windows but packets get no reply, choose **Windows network** for RNDIS.
Reboot if the phone asks you to apply the USB setting.
Read the current phone IPv4 address and the Windows USB interface address.
Check the host route and confirm SSH on that link. [Community USB networking notes](https://github.com/philipplinux/s9-postmarketos#status)

Set up Wi-Fi from the phone screen.
If the owner requests the command-line path, the Nura helper takes `wifi-setup SSID [PASSWORD]`.
Use it at the private phone console because it replaces the saved Wi-Fi configuration and restarts Wi-Fi.
Keep the USB or console path during this change.
Verify the associated network, route, and new SSH connection before you use the Wi-Fi address.
Use a router reservation when K3s needs a stable address.

Get the SSH host key fingerprint from the phone console before you trust the connection.
Enroll a supplied public key only after you verify the host key.
Confirm key access before you replace the image's initial login credential.
