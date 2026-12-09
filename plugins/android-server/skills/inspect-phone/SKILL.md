---
name: inspect-phone
description: Identify an authorized Android phone over USB and assess it for a Linux installation.
---

# Inspect a phone over USB

1. Use [the inspection helper](scripts/inspect-phone) with the ADB executable that controls the USB connection.
2. Select the serial when ADB lists more than one device.
3. Record the device identity, processor, ABI, boot mode, and available bootloader state in the private run record.
4. Match the device to a verified profile when the user requests Linux installation.

Use native ADB where it controls USB.
In WSL, use Windows `adb.exe` when Windows controls USB.
Where Bash is unavailable, use `adb devices -l` and `adb -s SERIAL shell getprop PROPERTY` for the same inspection.
Use the property names in the helper. [Android ADB](https://developer.android.com/tools/adb)

If ADB reports `unauthorized`, ask the owner to approve the prompt on the phone.
If the transport is offline or absent, check the data cable, USB mode, and host driver before you retry.
If ADB omits the transport, use `--confirm-usb` only after the owner confirms the physical connection.
A blank bootloader property means the bootloader state is unknown.
ADB authorization establishes access to Android.

The [Linux installation skill](../install-phone-linux/SKILL.md) contains the profile for the Exynos Galaxy S9.
For other phones, report the exact identity and any documented compatible Linux port.
A verified device profile is the prerequisite for flash operations.
If the phone already runs Linux and the user requests K3s, use [the K3s skill](../prove-phone-k3s/SKILL.md) over verified SSH.
