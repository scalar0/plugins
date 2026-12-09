"""Check plugin decisions with simulated device commands."""

import hashlib
import json
import os
import re
import shutil
import stat
import subprocess
import sys
from pathlib import Path

import pytest

PLUGIN = Path(__file__).resolve().parents[1]
SKILLS = PLUGIN / "skills"
SERIAL = "S9FIXTURE"
OLD_BOOT = "11111111-2222-3333-4444-555555555555"
NAMESPACE_UID = "12345678-1234-1234-1234-0123456789ab"

FAKE_ADB = r'''
import gzip
import json
import os
import re
import sys
from pathlib import Path

root = Path(os.environ["FIXTURE"])
parts = dict(BOOT="sda5", VENDOR="sda23", SYSTEM="sda24", USERDATA="sda25")
args = sys.argv[1:]
with (root / "adb.log").open("a") as log:
    print(json.dumps(args), file=log)
if args == ["devices", "-l"]:
    print("List of devices attached")
    print(os.environ.get("DEVICES", "S9FIXTURE recovery usb:2-1"))
    sys.exit(0)

assert args[:2] == ["-s", "S9FIXTURE"], args
args = args[2:]
if args == ["features"]:
    print("cmd,shell_v2")
elif args[:1] == ["exec-out"]:
    name = re.search(r"/by-name/([A-Z]+)", args[1]).group(1)
    sys.stdout.buffer.write((root / name).read_bytes())
elif args[:1] == ["push"]:
    (root / "transfer").write_bytes(Path(args[1]).read_bytes())
else:
    assert args[:3] == ["shell", "-n", "-T"], args
    command = args[3]
    if command.startswith("getprop "):
        properties = {
            "ro.product.model": os.environ.get("PHONE_MODEL", "SM-G960F"),
            "ro.product.device": "starlte",
            "ro.product.cpu.abi": "arm64-v8a",
            "ro.twrp.version": "3.7.0_9-0",
        }
        print(properties.get(command.split()[1], ""))
    elif command == "id -u":
        print(0)
    elif command.startswith(("test -b ", "set -o pipefail && command -v", "command -v gzip")):
        pass
    elif command.startswith("readlink -f "):
        print("/dev/block/" + parts[command.rsplit("/", 1)[1]])
    elif command.startswith("blockdev --getsize64 "):
        print((root / command.rsplit("/", 1)[1]).stat().st_size)
    elif command == "cat /proc/mounts":
        print(os.environ.get("RECOVERY_MOUNTS", ""))
    elif command.startswith("mktemp -d "):
        print("/tmp/starlte.Fixture")
    elif command == "df -kP /tmp":
        print("tmpfs 65536 0 65536 0% /tmp")
    elif command.startswith("sha256sum /tmp/starlte."):
        import hashlib
        print(hashlib.sha256((root / "transfer").read_bytes()).hexdigest() + "  image.gz")
    elif "gzip -dc" in command:
        name = re.search(r"dd of=/[^ ]*/by-name/([A-Z]+)", command).group(1)
        path = root / name
        raw = gzip.decompress((root / "transfer").read_bytes())
        path.write_bytes(raw + path.read_bytes()[len(raw):])
    elif "head -c " in command:
        import hashlib
        size, name = re.search(r"head -c ([0-9]+) /[^ ]*/by-name/([A-Z]+)", command).groups()
        if os.environ.get("FAIL_READ_FOR") == name:
            sys.exit(1)
        print(hashlib.sha256((root / name).read_bytes()[:int(size)]).hexdigest() + "  -")
    elif command.startswith("blkid -s "):
        if not (root / "formatted").exists():
            sys.exit(2)
        print("ext4" if "-s TYPE" in command else "s9-srv")
    elif command.startswith("mke2fs "):
        (root / "formatted").touch()
    elif command.startswith(("rm -f /tmp/starlte.", "rmdir /tmp/starlte.")):
        pass
    else:
        sys.exit(f"Unexpected recovery command: {command}")
'''

FAKE_K3S = r'''
import json
import os
import sys
from pathlib import Path

root = Path(os.environ["FIXTURE"])
assert sys.argv[1:3] == ["kubectl", "--kubeconfig=/etc/rancher/k3s/k3s.yaml"]
args = sys.argv[3:]
with (root / "kube.log").open("a") as log:
    print(json.dumps(args), file=log)
args = [arg for arg in args if not arg.startswith("--request-timeout")]
namespace = ""
if "-n" in args:
    position = args.index("-n")
    namespace = args[position + 1]
    del args[position:position + 2]
if args[:2] == ["config", "view"]:
    print(os.environ.get("API", "https://127.0.0.1:6443"))
elif args[:2] == ["get", "nodes"]:
    print(json.dumps({"items": [{"metadata": {"name": "s9", "labels": {
        "node-role.kubernetes.io/control-plane": "true", "kubernetes.io/hostname": "s9"
    }}}]}))
elif args[:2] in (["create", "namespace"], ["get", "namespace"]):
    print(os.environ.get("NAMESPACE_UID", "12345678-1234-1234-1234-0123456789ab"))
elif args[:2] == ["delete", "namespace"]:
    pass
elif args[:1] == ["apply"]:
    (root / "proof.yaml").write_text(sys.stdin.read())
elif args[:1] in (["wait"], ["rollout"]):
    pass
elif args[:2] == ["get", "svc"]:
    print("10.43.1.25")
elif "/etc/resolv.conf" in args:
    domain = os.environ.get("CLUSTER_DOMAIN", "cluster.local")
    print(f"search {namespace}.svc.{domain} svc.{domain} {domain}")
elif "nslookup" in args:
    print("Address: 10.43.1.25")
elif "wget" in args:
    print((root / "sentinel").read_text())
elif args[:2] == ["exec", "deployment/storage-http"]:
    (root / "sentinel").write_text(args[-1])
else:
    sys.exit(f"Unexpected K3s command: {args}")
'''


def executable(path, content):
    path.write_text(content)
    path.chmod(stat.S_IRWXU)
    return path


def invoke(*args, fixture, **settings):
    env = {**os.environ, "FIXTURE": str(fixture), **settings}
    return subprocess.run(
        args, check=False, capture_output=True, text=True, timeout=30, env=env
    )


def calls(path):
    if not path.exists():
        return []
    return [json.loads(line) for line in path.read_text().splitlines()]


@pytest.fixture
def adb(tmp_path):
    return executable(tmp_path / "adb.exe", f"#!{sys.executable}\n{FAKE_ADB}")


@pytest.mark.parametrize(
    ("devices", "serial_option"),
    [
        ("S9FIXTURE device usb:1-1\nOTHER device usb:1-2", []),
        ("S9FIXTURE unauthorized usb:1-1", ["--serial", SERIAL]),
        ("192.0.2.2:5555 device", ["--serial", "192.0.2.2:5555"]),
    ],
)
def test_inspection_rejects_ambiguous_or_unavailable_usb(adb, tmp_path, devices, serial_option):
    """Protect target selection against an implicit, unauthorized, or TCP transport.

    The original device inspection used one authorized USB phone.
    """
    result = invoke(
        SKILLS / "inspect-phone/scripts/inspect-phone",
        "--adb", adb, *serial_option, fixture=tmp_path, DEVICES=devices,
    )
    assert result.returncode != 0
    assert calls(tmp_path / "adb.log") == [["devices", "-l"]]


def test_inspection_queries_only_the_selected_serial(adb, tmp_path):
    """Protect explicit serial selection on a host with two authorized phones.

    The original run did not exercise selection between two phones.
    """
    result = invoke(
        SKILLS / "inspect-phone/scripts/inspect-phone",
        "--adb", adb, "--serial", SERIAL, fixture=tmp_path,
        DEVICES="OTHER device usb:1-1\nS9FIXTURE device usb:1-2",
    )
    assert result.returncode == 0, result.stderr
    assert "SM-G960F" in result.stdout
    assert all(call[:2] == ["-s", SERIAL] for call in calls(tmp_path / "adb.log")[1:])


def test_flash_checks_images_and_written_ranges_before_format(adb, tmp_path):
    """Protect verified backups, image order, and the separate wipe boundary.

    The real S9 run covered the happy path. This catches corruption and an unapproved wipe.
    """
    skills = tmp_path / "skills"
    shutil.copytree(SKILLS, skills)
    assets = skills / "install-phone-linux/assets"
    profile_path = assets / "starlte.json"
    profile = json.loads(profile_path.read_text())
    run_dir = tmp_path / "private"
    run_dir.mkdir(mode=0o700)
    original = b"original partition."
    for name in ("BOOT", "SYSTEM", "VENDOR", "USERDATA"):
        (tmp_path / name).write_bytes(original)
    (run_dir / "stock-restore.txt").write_text("Verified the fixture stock firmware.")
    for image in profile["linux"]["images"]:
        payload = image["partition"].encode()
        image["size"] = len(payload)
        image["sha256"] = hashlib.sha256(payload).hexdigest()
        (run_dir / image["name"]).write_bytes(payload)
    profile_path.write_text(json.dumps(profile))
    executable(tmp_path / "wslpath", '#!/bin/sh\nprintf "%s\\n" "$2"\n')

    def flash(phase, *options, **settings):
        return invoke(
            skills / "install-phone-linux/scripts/s9-flash", phase,
            "--adb", adb, "--serial", SERIAL, "--run-dir", run_dir, *options,
            fixture=tmp_path, PATH=f"{tmp_path}:{os.environ['PATH']}", **settings,
        )

    wrong_model = flash("android", DEVICES="S9FIXTURE device usb:2-1", PHONE_MODEL="SM-G9600")
    assert wrong_model.returncode != 0
    assert not (run_dir / "android-serial").exists()
    identity = flash("android", DEVICES="S9FIXTURE device usb:2-1")
    assert identity.returncode == 0, identity.stderr
    backup = flash("backup")
    assert backup.returncode == 0, backup.stderr
    assert (run_dir / "rollback/SYSTEM.img").read_bytes() == original

    system_image = run_dir / profile["linux"]["images"][0]["name"]
    correct = system_image.read_bytes()
    system_image.write_bytes(b"X" * len(correct))
    result = flash("write", "--approve", SERIAL)
    assert "SHA-256 mismatch" in result.stderr
    assert all("dd of=" not in " ".join(call) for call in calls(tmp_path / "adb.log"))
    system_image.write_bytes(correct)

    result = flash("write", "--approve", SERIAL, FAIL_READ_FOR="SYSTEM")
    assert "Could not read SYSTEM" in result.stderr
    assert all("dd of=" not in " ".join(call) for call in calls(tmp_path / "adb.log"))

    result = flash("write", "--approve", SERIAL)
    assert result.returncode == 0, result.stderr
    written = [re.search(r"/by-name/([A-Z]+)", call[-1]).group(1)
               for call in calls(tmp_path / "adb.log") if "dd of=" in call[-1]]
    assert written == ["SYSTEM", "VENDOR", "BOOT"]

    assert flash("format").returncode != 0
    assert not (tmp_path / "formatted").exists()
    system = tmp_path / "SYSTEM"
    verified = system.read_bytes()
    system.write_bytes(original)
    result = flash("format", "--approve", SERIAL)
    assert "Read-back SHA-256 mismatch" in result.stderr
    assert not (tmp_path / "formatted").exists()
    system.write_bytes(verified)
    result = flash("format", "--approve", SERIAL)
    assert result.returncode == 0, result.stderr
    assert (tmp_path / "formatted").exists()


def test_k3s_proof_requires_reboot_and_owns_its_namespace(tmp_path):
    """Protect the reboot claim and ownership of the namespace used for the proof.

    The original proof ran manually. These fixtures catch stale boot IDs and replacement namespaces.
    """
    binary = executable(tmp_path / "k3s", f"#!{sys.executable}\n{FAKE_K3S}")
    run_dir = tmp_path / "private"
    run_dir.mkdir(mode=0o700)

    def proof(phase, **settings):
        return invoke(
            SKILLS / "prove-phone-k3s/scripts/k3s-proof", phase,
            "--k3s", binary, "--node", "s9", "--run-dir", run_dir,
            fixture=tmp_path, **settings,
        )

    assert proof("before", API="https://192.0.2.2:6443").returncode != 0
    assert not any("create" in call for call in calls(tmp_path / "kube.log"))
    initial = proof("before")
    assert initial.returncode == 0, initial.stderr
    state = run_dir / "k3s-proof.tsv"
    assert state.read_text().endswith("\tready\n")
    assert "@HOSTNAME@" not in (tmp_path / "proof.yaml").read_text()
    assert "has not rebooted" in proof("after").stderr

    fields = state.read_text().strip().split("\t")
    fields[2] = OLD_BOOT
    state.write_text("\t".join(fields[:-1] + ["pending"]) + "\n")
    assert "initial proof must pass" in proof("after").stderr
    state.write_text("\t".join(fields) + "\n")

    assert "UID does not match" in proof("clean", NAMESPACE_UID=OLD_BOOT).stderr
    assert (tmp_path / "sentinel").exists()
    after = proof("after", NAMESPACE_UID=NAMESPACE_UID, CLUSTER_DOMAIN="phone.test")
    assert after.returncode == 0, after.stderr
    assert ["nslookup", f"storage-http.{fields[0]}.svc.phone.test"] == next(
        call[-2:] for call in reversed(calls(tmp_path / "kube.log")) if "nslookup" in call
    )
    writes = [call for call in calls(tmp_path / "kube.log") if "deployment/storage-http" in call and "exec" in call]
    assert len(writes) == 1
    assert proof("clean").returncode == 0
    assert not state.exists()
