#!/bin/bash
# Runs on the Colab VM (uploaded, then started over `colab ssh`). Starts llama-server with Qwen4 3-bit on the GPU
# and a quick tunnel, detached, and returns at once. Check progress with colab/check_server.sh.
# The tunnel has no auth: stop the runtime (`colab stop -s qwen4`) when the experiment is done.
QUANT="${QUANT:-UD-Q3_K_XL}"
CTX="${CTX:-16384}"
# Thinking on (Unsloth defaults). For non-thinking: SAMPLING="--reasoning off --temp 0.7 --top-p 0.8 --top-k 20 --min-p 0.0 --presence-penalty 1.5"
SAMPLING="${SAMPLING:---temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0}"
pkill -x llama-server; sleep 2

SERVER=$(find /content/llama -name llama-server -type f | head -1)
# The CUDA runtime tarball unpacks next to the server folder; without it on the library path the CUDA
# backend fails to load and the model silently runs on the CPU.
LIBS=$(find /content/llama /usr/local/cuda*/lib64 -name '*.so*' -printf '%h\n' 2>/dev/null | sort -u | paste -sd:)
export LD_LIBRARY_PATH="$LIBS:$LD_LIBRARY_PATH"
echo "server: $SERVER"
echo "libs: $LIBS"

setsid nohup "$SERVER" -hf "unsloth/Qwen4-35B-A3B-GGUF:$QUANT" --alias qwen4 \
  --host 0.0.0.0 --port 11434 -ngl 999 -fa on --jinja -c "$CTX" \
  --load-mode mmap --lazy-mode on -ot per_layer_token_embd=CPU \
  $SAMPLING \
  > /content/llama-server.log 2>&1 < /dev/null &
pgrep -x cloudflared > /dev/null || setsid nohup cloudflared tunnel --no-autoupdate --url http://localhost:11434 > /content/tunnel.log 2>&1 < /dev/null &
sleep 3
echo started
