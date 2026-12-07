#!/bin/bash
# Runs on the Colab VM: server process, health, GPU memory, backend lines, log tail, tunnel URL.
echo "--- process"; pgrep -a llama-server | cut -c1-70
echo "--- health"; curl -s -m 3 http://localhost:11434/health; echo
echo "--- gpu"; nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader
echo "--- backend"; grep -i -E 'cuda|offloaded|error|failed' /content/llama-server.log | cut -c1-200 | head -10
echo "--- log tail"; tail -c 700 /content/llama-server.log; echo
echo "--- tunnel"; grep -o 'https://[a-z0-9-]*\.trycloudflare\.com' /content/tunnel.log | head -1
