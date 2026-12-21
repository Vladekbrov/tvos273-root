#!/usr/bin/env python3
"""lancarry_server.py — LAN-сервер доставки карридеров для V31 DropZone.

Запуск (на ПК в сети TV):
    python tools/lancarry_server.py [--port 8000] [--dir <dropzone>] [--wan-ip AUTO]

Каталог по умолчанию: deep_hunt/carriers/dropzone/ (sync-точка: сюда кладутся
собранные карридеры; сервер раздаёт их TV-приложению по HTTP).
Каждое обращение логируется в lancarry_access.log (время, IP, путь, байты,
UA) + пишется маркер .lastfetch-имя файла (для сверки «доехало ли»).

manifest.txt: по одной строке на файл; строки с '#' — комментарии.
Сервер печатает LAN-IP и готовый для вставки в поле «Сетевой лог» URI.
"""
import argparse
import datetime
import http.server
import os
import socket
import sys
import threading

LOG_LOCK = threading.Lock()


def lan_ip():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("8.8.8.8", 80))
        return s.getsockname()[0]
    except OSError:
        return "127.0.0.1"
    finally:
        s.close()


class Handler(http.server.SimpleHTTPRequestHandler):
    root_log = None

    def log_message(self, fmt, *args):
        line = (f"[{datetime.datetime.now().strftime('%H:%M:%S')}] "
                f"{self.client_address[0]} {fmt % args}")
        sys.stderr.write(line + "\n")
        if Handler.root_log:
            with LOG_LOCK:
                try:
                    with open(Handler.root_log, "a", encoding="utf-8") as f:
                        f.write(line + "\n")
                except OSError:
                    pass

    def do_GET(self):
        path = self.translate_path(self.path)
        size = "-"
        try:
            if os.path.isfile(path):
                size = str(os.path.getsize(path))
        except OSError:
            pass
        if size != "-":
            with LOG_LOCK:
                try:
                    logf = os.path.join(
                        os.path.dirname(Handler.root_log or "."),
                        "lancarry_fetch.log")
                    with open(logf, "a", encoding="utf-8") as f:
                        f.write(f"{datetime.datetime.now().isoformat()} "
                                f"{self.client_address[0]} {self.path} "
                                f"{size}\n")
                    mark = path + ".lastfetch"
                    with open(mark, "w", encoding="utf-8") as f:
                        f.write(datetime.datetime.now().isoformat() + "\n")
                except OSError:
                    pass
        super().do_GET()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=8000)
    here = os.path.dirname(os.path.abspath(__file__))
    repo = os.path.dirname(here)
    default_dir = os.path.normpath(os.path.join(
        repo, "..", "work", "deep_hunt", "carriers", "dropzone"))
    ap.add_argument("--dir", default=default_dir)
    a = ap.parse_args()
    os.makedirs(a.dir, exist_ok=True)
    Handler.root_log = os.path.join(os.path.abspath("."),
                                    "lancarry_access.log")
    os.chdir(a.dir)
    ip = lan_ip()
    print("=" * 62)
    print(f"lancarry_server: раздаю {a.dir}")
    print(f"LAN-IP ПК: {ip}  порт {a.port}")
    print(f"В поле «Сетевой лог» приложения введи: {ip}")
    print(f"(приложение качает http://{ip}:{a.port}/manifest.txt + файлы)")
    print(f"manifest.txt готовь в {a.dir};.access-логи: lancarry_*")
    print("=" * 62)
    srv = http.server.ThreadingHTTPServer(("0.0.0.0", a.port), Handler)
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        print("\nstopped")


if __name__ == "__main__":
    main()