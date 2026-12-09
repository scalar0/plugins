---
title: Linux phone package maintenance
---

# Maintain Linux packages

Read `/etc/os-release` on the phone and use its package manager.
Run maintenance when the user requests it.
Check the package manager's proposed changes before a full upgrade.

| Distribution           | Refresh           | Upgrade                 |
| ---------------------- | ----------------- | ----------------------- |
| Alpine or postmarketOS | `sudo apk update` | `sudo apk upgrade`      |
| Debian or Ubuntu       | `sudo apt update` | `sudo apt full-upgrade` |

On Alpine, APK tracks explicitly requested packages in `/etc/apk/world`.
Use `apk del PACKAGE` when the user requests package removal.
On Debian or Ubuntu, preview optional dependency removal with `apt -s autoremove`.
Run `sudo apt autoremove` when the user requests those removals.

Keep the configured distribution repositories.
Check that SSH and the active workloads still work after an upgrade.
