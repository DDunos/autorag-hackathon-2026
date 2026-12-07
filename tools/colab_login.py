"""Starts `colab new` and feeds it the Google authorization code from a local file once it appears.

Usage: python tools/colab_login.py <code-file> <log-file> [session] [gpu]
Output goes to the log file as it arrives, so the sign-in URL can be read while this waits.
The code file is deleted right after use; never commit it.
"""

import os
import subprocess
import sys
import threading
import time

code_file, log_file = sys.argv[1], sys.argv[2]
session = sys.argv[3] if len(sys.argv) > 3 else "qwen4"
gpu = sys.argv[4] if len(sys.argv) > 4 else "G4"
colab = os.path.join(os.path.dirname(sys.executable), "colab.exe")

env = dict(os.environ, PYTHONIOENCODING="utf-8", PYTHONUNBUFFERED="1")
proc = subprocess.Popen(
    [colab, "new", "-s", session, "--gpu", gpu],
    stdin=subprocess.PIPE,
    stdout=subprocess.PIPE,
    stderr=subprocess.STDOUT,
    env=env,
)


def pump() -> None:
    with open(log_file, "wb") as log:
        while True:
            chunk = proc.stdout.read(1)
            if not chunk:
                break
            log.write(chunk)
            log.flush()


threading.Thread(target=pump, daemon=True).start()
while proc.poll() is None and not os.path.exists(code_file):
    time.sleep(0.5)
if proc.poll() is None:
    with open(code_file, "rb") as f:
        code = f.read().decode("ascii", "ignore").strip()
    os.remove(code_file)
    proc.stdin.write(code.encode("ascii") + b"\n")
    proc.stdin.close()
proc.wait()
time.sleep(1)
with open(log_file, "ab") as log:
    log.write(f"\nEXIT {proc.returncode}\n".encode())
