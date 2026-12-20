#!/usr/bin/env python3
"""loglisten.py - accept UDP log mirror from the tvOS Root app.

Run on the signing/analysis PC:
    python tools/loglisten.py [port] [outfile]
Defaults: port 5140, outfile tvos-logs.txt (append).

Windows firewall (one-time, admin):
    netsh advfirewall firewall add rule name="tvos-root-logs" ^
        dir=in action=allow protocol=UDP localport=5140

In the app: Settings-like field "IP priemnika" = this machine's LAN IP.
"""
import datetime
import pathlib
import socket
import sys


def main() -> None:
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 5140
    out = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else pathlib.Path("tvos-logs.txt")

    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.bind(("0.0.0.0", port))
    print(f"listening on udp/0.0.0.0:{port}  ->  {out.resolve()}   (Ctrl+C to stop)")

    while True:
        data, addr = s.recvfrom(65535)
        line = data.decode("utf-8", "replace").rstrip("\r\n")
        ts = datetime.datetime.now().strftime("%H:%M:%S.%f")[:-3]
        print(f"[{ts}] {line}")
        with out.open("a", encoding="utf-8") as f:
            f.write(f"{ts} {line}\n")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("bye")
