---
name: install-phone-linux
description: Install a verified Linux image on a USB-connected Android phone and set up Wi-Fi and SSH.
---

# Install Linux on a phone

1. Run [USB inspection](../inspect-phone/SKILL.md) before you choose a flash profile.
2. Use [the Exynos S9 profile](references/starlte.md) for the Samsung Galaxy S9 SM-G960F with codename `starlte`.
3. Verify the Linux boot and SSH host key before you provision access.
4. Verify a separate SSH login before you release the local console or USB link.

For other phones, report the exact device and the available Linux support.
A verified profile and an unlocked bootloader are prerequisites for flash operations.
Obtain approval for the selected device, image, partition writes, and user data format.
Reuse approval that covers the operation and current device identity.

Keep downloaded images, stock restore instructions, backups, and device identifiers in an owned directory with mode `0700`.
Use a private on-device prompt for passwords.
Use the phone console to get the SSH host key fingerprint.
Compare it with the key received by the client.
Use strict host key checking with a per-run known-hosts file.

When the user supplies a public key, use `ssh-copy-id -i PUBLIC_KEY` with the verified SSH options.
Verify a second login that uses the intended key.
Preserve existing authorized keys.

Use [package maintenance](references/package-maintenance.md) when the user requests updates.
Use [standalone K3s proof](../prove-phone-k3s/SKILL.md) when the user requests a server.
