---
name: prove-phone-k3s
description: Install and verify standalone K3s on a Linux phone with SSH access.
---

# Prove standalone K3s on a Linux phone

1. Verify the SSH host identity and confirm that the user requests a standalone K3s server.
2. Use [the installation reference](references/install.md) to check Linux support and prepare a verified release.
3. For the verified Nura S9 profile, use [the S9 settings](references/starlte.md).
4. Start K3s manually and run the [initial proof](scripts/k3s-proof).
5. Enable the service for boot after the initial proof passes.
6. Reboot the selected phone when the task authorizes a restart.
7. Reconnect with the pinned SSH host key and run the post-reboot proof.
8. Remove the proof namespace after you save the result.

Run the helper on the phone with the local K3s administrator account.
Copy the script and its [manifest](assets/proof.yaml) with their `scripts/` and `assets/` paths intact.
Use an owned run directory with mode `0700` on storage that survives reboot.
Install Bash and `jq` from the phone's configured repositories if the helper needs them.
Use the same node name and run directory for these commands.

```bash
./scripts/k3s-proof before --node "$node" --run-dir "$run_dir"
./scripts/k3s-proof after --node "$node" --run-dir "$run_dir"
./scripts/k3s-proof clean --node "$node" --run-dir "$run_dir"
```

The first check writes a known value to a persistent volume.
The second check requires a new boot ID and reads that value through the Service DNS name.
Report the version, node status, storage location, verified access path, and boot result.

If a check fails, save the proof namespace events and service logs before you clean the namespace.
Stop or disable the service that this run added, then restore the firewall and service settings that this run changed.
Keep K3s data and the rollback record for diagnosis.
