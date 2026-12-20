# appleTvRoot — tvOS 27.3 beta (24K5286g) root PoC / jailbreak research

Research application for **Apple TV 4K 3rd generation** (AppleTV14,1 / J255AP / T8110)
running **tvOS 27.3 beta `24K5286g`** (Darwin 27.3.0, xnu-13432.60.57~13).

> ## ⚠️ HARD RULE: NEVER UPDATE THE DEVICE
> The public release tvOS 27.3 (`24K312`, 2026-12-14) patches every vector used here
> (CVE-2026-132409 and friends, incl. the PAC-bypass CVE-2026-113926). The beta IPSW
> is not distributed or signed anymore — there is no way back. Disable auto-updates.
> Losing build 24K5286g ends this chain permanently.

## What's inside

| Component | Role |
| --- | --- |
| `Sources/ExploitRunner.c` | UI-driven triggers V1, V1b, V2, V3, V4 (on-screen log) |
| `trigger_vnode_link_lock.c` | engine stage: CVE-2026-132409 vnode link-lock UAF |
| `trigger_vmo_snapshot.c`, `trigger_iokit.c` | secondary candidates |
| `krw.c`, `kx_table.*` | kernel R/W + uid-0 escalation scaffolding |
| `JB_ROADMAP.md` | full path to a semi-untethered jailbreak (stages 0–5) |
| `scripts/gen_kx_table.py` | symbol-table generator for the target kernelcache |
| `.github/workflows/tvos.yml` | CI: unsigned `appleTvRoot-unsigned.ipa` artifact |

### Triggers

- **V1 — vnode link-lock fan-out**: 64 slots, holder×recycler race shape
  (CVE-2026-132409, "app may gain root privileges", fixed only in 24K312).
- **V1b — HotLink × Suspend (targeted)**: built from a machine-level diff of the
  beta vs release kernels: the release added a vnode *suspended*-state gate
  (`vp+0x58`) and a PAC-signed lock-owner field (`vp+0x68`); the beta lacks both.
  V1b concentrates a hot inode (1024 hardlinks) with clonefile-driven suspension
  activity on the same inode.
- **V2/V3/V4** — vmo-snapshot fault, UPL retype, phystokv probes (negative controls
  so far on device; kept for oracle completeness).

Oracle for everything: kernel panic → Device Logs (Xcode) / `exploit.log` in the
app container. See `work/vnode_fix_diff/` methodology in the research tree for the
static analysis that produced V1b.

## Build

CI produces the artifact automatically on push (`tvos-app` workflow), or locally on macOS:

```bash
brew install xcodegen
./build.sh          # -> dist/appleTvRoot-unsigned.ipa (UNSIGNED)
```

## Live logs from the device (UDP mirror)

The app can mirror every log line over UDP to your PC in real time — no Xcode/Mac needed
for iteration telemetry:

1. On the PC: `python tools/loglisten.py` (default port 5140, appends to `tvos-logs.txt`).
2. Windows firewall, once (admin):
   `netsh advfirewall firewall add rule name="tvos-root-logs" dir=in action=allow protocol=UDP localport=5140`
3. In the app: field «IP приёмника» = your PC's LAN IP (persisted). Empty = disabled.

Limits: a kernel panic cuts the stream (the last line before the reboot is the marker;
the TV visibly reboots). Full crash-report retrieval still needs Xcode/Device Logs or,
post-jailbreak, SSH.

## Sign & install

1. Sign the unsigned IPA with your own certificate: Sideloadly / AltStore / Xcode.
   A free Apple ID works — certificates last 7 days (re-install weekly while iterating).
2. Install on the Apple TV (same Wi-Fi as the signing machine, or via Xcode →
   Window → Devices and Simulators).
3. Launch **tvOS Root**, press the trigger button, watch the on-screen log.

## Legal / ethics

Research on a device you own, for interoperability and security study.
Based on a responsibly disclosed bug (credit: Pawel Platek, Trail of Bits —
CVE-2026-132409). No malicious use intended or endorsed.
