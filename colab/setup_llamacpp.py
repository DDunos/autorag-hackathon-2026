"""Runs on the Colab VM (via `colab exec -f colab/setup_llamacpp.py`).

Serves Qwen4-35B-A3B (Unsloth 3-bit UD-Q3_K_XL) with llama.cpp's OpenAI-compatible server on an L4 (24 GB)
and opens a quick tunnel. Ollama cannot pull this repo (sharded GGUF), so llama.cpp is used instead.
Flags follow the Unsloth Qwen4 guide: the n-gram ("engram") table stays off the GPU.
The tunnel has no auth: stop the runtime (`colab stop -s qwen4`) when the experiment is done.
"""

import os
import re
import subprocess
import time
import urllib.request

BUILD = os.environ.get("LLAMA_BUILD", "b13034")
QUANT = os.environ.get("QUANT", "UD-Q3_K_XL")
CTX = os.environ.get("CTX", "16384")
PORT = "11434"
BASE = f"https://github.com/ggml-org/llama.cpp/releases/download/{BUILD}"


def sh(cmd: str, check: bool = True) -> str:
    print(f"$ {cmd}", flush=True)
    out = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    text = (out.stdout or "") + (out.stderr or "")
    print(text[-2500:], flush=True)
    if check and out.returncode != 0:
        raise SystemExit(f"failed ({out.returncode}): {cmd}")
    return text


sh("nvidia-smi --query-gpu=name,memory.total --format=csv,noheader")
sh("pkill -x ollama ; pkill -x llama-server ; pkill -x cloudflared ; sleep 2 ; true", check=False)

os.makedirs("/content/llama", exist_ok=True)
if not os.path.exists("/content/llama/.done"):
    for name in (f"llama-{BUILD}-bin-ubuntu-cuda-12.8-x64.tar.gz", f"cudart-llama-{BUILD}-bin-ubuntu-cuda-12.8-x64.tar.gz"):
        sh(f"cd /content/llama && wget -q {BASE}/{name} && tar xzf {name} && rm {name}")
    sh("touch /content/llama/.done")
server = sh("find /content/llama -name llama-server -type f | head -1").strip().splitlines()[-1]
# The CUDA runtime tarball unpacks next to (not inside) the server folder; without it on the library
# path the CUDA backend silently fails to load and the model runs on the CPU.
libdir = ":".join(
    sorted(set(sh("find /content/llama -name '*.so*' -printf '%h\\n' | sort -u").strip().splitlines()))
)
if not os.path.exists("/usr/local/bin/cloudflared"):
    sh(
        "wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 "
        "-O /usr/local/bin/cloudflared && chmod +x /usr/local/bin/cloudflared"
    )

cmd = (
    f"LD_LIBRARY_PATH={libdir}:$LD_LIBRARY_PATH setsid nohup {server} "
    f"-hf unsloth/Qwen4-35B-A3B-GGUF:{QUANT} --alias qwen4 "
    f"--host 0.0.0.0 --port {PORT} -ngl 999 -fa on --jinja -c {CTX} "
    "--load-mode mmap --lazy-mode on -ot per_layer_token_embd=CPU "
    "--reasoning off --temp 0.7 --top-p 0.8 --top-k 20 --min-p 0.0 --presence-penalty 1.5 "
    "> /content/llama-server.log 2>&1 &"
)
print(cmd, flush=True)
t0 = time.time()
subprocess.Popen(cmd, shell=True)

ready = False
for _ in range(360):  # up to 30 min: the model download is ~29 GB
    time.sleep(5)
    print(".", end="", flush=True)  # keeps `colab exec` from timing out on silence
    try:
        with urllib.request.urlopen(f"http://localhost:{PORT}/health", timeout=3) as r:
            if r.status == 200:
                ready = True
                break
    except Exception:
        pass
    if subprocess.run("pgrep -f llama-server", shell=True, capture_output=True).returncode != 0:
        break
print(f"server ready={ready} after {time.time() - t0:.0f}s", flush=True)
sh("tail -n 25 /content/llama-server.log", check=False)
if not ready:
    raise SystemExit("llama-server did not become ready")
sh("grep -i -E 'cuda|offloaded' /content/llama-server.log | cut -c1-200 | head -8", check=False)
used = sh("nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits").strip().splitlines()[-1]
if int(used) < 1000:
    raise SystemExit("llama-server is not using the GPU (memory.used < 1 GB)")
sh(
    f"curl -s http://localhost:{PORT}/v1/chat/completions -H 'Content-Type: application/json' "
    "-d '{\"model\":\"qwen4\",\"messages\":[{\"role\":\"user\",\"content\":\"What is the capital of Korea? One word.\"}],\"max_tokens\":64}' | head -c 900"
)

subprocess.Popen(
    f"setsid nohup cloudflared tunnel --no-autoupdate --url http://localhost:{PORT} > /content/tunnel.log 2>&1 &", shell=True
)
url = None
for _ in range(30):
    time.sleep(2)
    log = open("/content/tunnel.log").read() if os.path.exists("/content/tunnel.log") else ""
    match = re.search(r"https://[a-z0-9-]+\.trycloudflare\.com", log)
    if match:
        url = match.group(0)
        break
print(f"TUNNEL_URL={url}")
