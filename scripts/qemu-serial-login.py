#!/usr/bin/env python3
import select
import socket
import sys
import time

PORT = 5555
USER = "root"
PASSWORD = "lnx"

s = socket.create_connection(("127.0.0.1", PORT))
s.setblocking(False)
buf = b""


def read_until(token, timeout=30):
    global buf
    deadline = time.time() + timeout
    out = b""
    while time.time() < deadline:
        r, _, _ = select.select([s], [], [], 0.2)
        if r:
            try:
                chunk = s.recv(4096)
            except BlockingIOError:
                continue
            if not chunk:
                break
            out += chunk
            buf += chunk
        if token.encode().lower() in buf.lower():
            return True
    return False


def send(text):
    s.sendall(text.encode() + b"\n")
    time.sleep(0.4)


# Estado actual: login o password.
if read_until("login:", 3):
    send(USER)
    if read_until("Password:", 5):
        send(PASSWORD)
elif read_until("Password:", 2):
    send(PASSWORD)
else:
    # Puede haber un prompt de shell; probar directamente.
    pass

time.sleep(1.5)
send("echo SERIAL_LOGIN_OK; id")
time.sleep(1)
try:
    while True:
        r, _, _ = select.select([s], [], [], 0.2)
        if not r:
            break
        chunk = s.recv(4096)
        if not chunk:
            break
        sys.stdout.buffer.write(chunk)
except BlockingIOError:
    pass
s.close()
