#!/usr/bin/env python3
"""logwatch.py - tail the tvOS log mirror file and wake the operator on key events.

Usage:
    python tools/logwatch.py [logfile]

Exit codes:
    0 = event captured (completion marker) or timeout reached
    3 = stream cut suspected (silence after activity => kernel panic / reboot)

Printed immediately with WATCH: prefix:
    FAILED / status -NNN / clean= / bus= / segv= / скормлено / завершено / panic / [+] / [!]
Hard-end: 'завершено' or 'скормлено' => summarized exit (0).
Idle cut: no new lines for IDLE_SEC after the first line => exit 3.
Timeout: MAX_MIN minutes total => exit 0.
"""
import pathlib
import re
import sys
import time

LOG = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path("tvos-logs.txt")

KEY = re.compile(
    r"(FAILED|status -?\d+|clean=|bus=|segv=|скормлено|завершено|panic|PANIC"
    r"|\[\+\]|\[!\]|ИДЁТ|старт|round \d+)"
)
HARD_END = re.compile(r"(завершено|скормлено|PANIC|panic)")

IDLE_SEC = 100        # silence after activity -> stream-cut suspect
MAX_MIN = 60          # overall watchdog horizon
POLL = 1.0


def main():
    print(f"WATCH: tailing {LOG.resolve()} (idle-cut {IDLE_SEC}s, horizon {MAX_MIN}m)")

    # start from the current end of file (fresh session; old lines are history)
    pos = LOG.stat().st_size if LOG.exists() else 0

    start = time.time()
    last_activity = None
    seen_any = False
    captured = []

    while True:
        if not LOG.exists():
            time.sleep(POLL)
            if time.time() - start > MAX_MIN * 60:
                print("WATCH: timeout — файл лога так и не появился")
                return 0
            continue

        with LOG.open("r", encoding="utf-8", errors="replace") as f:
            f.seek(pos)
            chunk = f.read()
            pos = f.tell()

        for ln in chunk.splitlines():
            ln = ln.rstrip()
            if not ln:
                continue
            seen_any = True
            last_activity = time.time()
            if KEY.search(ln):
                print(f"WATCH: {ln}", flush=True)
                captured.append(ln)
                if HARD_END.search(ln):
                    print(f"WATCH: HARD-END marker captured ({len(captured)} key lines)")
                    return 0

        if seen_any and last_activity is not None:
            if time.time() - last_activity > IDLE_SEC:
                print(f"WATCH: STREAM CUT — {IDLE_SEC}s тишины после активности. "
                      f"Вероятно kernel panic / перезагрузка устройства. "
                      f"Последние ключевые строки:")
                for ln in captured[-12:]:
                    print(f"  | {ln}")
                return 3

        if time.time() - start > MAX_MIN * 60:
            print(f"WATCH: timeout {MAX_MIN}m — итог сессии ({len(captured)} key lines)")
            for ln in captured[-12:]:
                print(f"  | {ln}")
            return 0

        time.sleep(POLL)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        print("WATCH: bye")
        sys.exit(0)
