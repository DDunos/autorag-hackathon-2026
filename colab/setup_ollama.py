"""Runs on the Colab VM (via `colab exec -f colab/setup_ollama.py`).

Installs Ollama and cloudflared, starts `ollama serve`, pulls the Qwen4 model that fits the GPU,
opens a quick tunnel, and prints the tunnel URL. No keys are involved; the tunnel has no auth,
so stop the runtime (`colab stop -s qwen4`) when the experiment is done.

Model choice (override with env MODEL):
  - GPU memory >= 48 GB (G4 / A100 80GB / H100): `qwen4` (Ollama default, 4-bit, ~33-37 GB)
  - otherwise (L4 24 GB):                       Unsloth 3-bit `UD-Q3_K_XL`
"""

import os
import re
import subprocess
import time


def sh(cmd: str, check: bool = True) -> str:
    print(f"$ {cmd}", flush=True)
    out = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    text = (out.stdout or "") + (out.stderr or "")
    print(text[-3000:], flush=True)
    if check and out.returncode != 0:
        raise SystemExit(f"failed ({out.returncode}): {cmd}")
    return text


gpu = sh("nvidia-smi --query-gpu=name,memory.total --format=csv,noheader,nounits")
name, mem = [part.strip() for part in gpu.strip().splitlines()[0].split(",")]
mem_gib = int(mem) / 1024
big = mem_gib >= 48
model = os.environ.get("MODEL") or ("qwen4" if big else "hf.co/unsloth/Qwen4-35B-A3B-GGUF:UD-Q3_K_XL")
ctx = os.environ.get("CTX") or ("32768" if big else "16384")
print(f"GPU {name} {mem_gib:.0f} GiB -> model {model}, context {ctx}", flush=True)

if not os.path.exists("/usr/local/bin/ollama"):
    sh("apt-get -qq install -y zstd > /dev/null 2>&1 || true", check=False)
    sh("curl -fsSL https://ollama.com/install.sh | sh")
if not os.path.exists("/usr/local/bin/cloudflared"):
    sh(
        "wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 "
        "-O /usr/local/bin/cloudflared && chmod +x /usr/local/bin/cloudflared"
    )

env = dict(
    os.environ,
    OLLAMA_HOST="0.0.0.0",
    OLLAMA_CONTEXT_LENGTH=ctx,
    OLLAMA_FLASH_ATTENTION="1",
    OLLAMA_KV_CACHE_TYPE="q8_0",
    OLLAMA_KEEP_ALIVE="-1",
)
subprocess.Popen("nohup ollama serve > /content/ollama.log 2>&1 &", shell=True, env=env)
time.sleep(6)

t0 = time.time()
sh(f"ollama pull {model}")
print(f"pull took {time.time() - t0:.0f}s", flush=True)
sh("ollama list")

# Warm up so the first benchmark question does not pay the load time, then show memory.
sh(f"curl -s http://localhost:11434/api/generate -d '{{\"model\":\"{model}\",\"prompt\":\"hi\",\"stream\":false}}' | head -c 300")
sh("ollama ps")
sh("nvidia-smi --query-gpu=memory.used,memory.total --format=csv")

subprocess.Popen(
    "nohup cloudflared tunnel --no-autoupdate --url http://localhost:11434 > /content/tunnel.log 2>&1 &", shell=True
)
url = None
for _ in range(30):
    time.sleep(2)
    log = open("/content/tunnel.log").read() if os.path.exists("/content/tunnel.log") else ""
    match = re.search(r"https://[a-z0-9-]+\.trycloudflare\.com", log)
    if match:
        url = match.group(0)
        break
with open("/content/tunnel_url.txt", "w") as f:
    f.write(url or "")
print(f"MODEL={model}")
print(f"TUNNEL_URL={url}")
