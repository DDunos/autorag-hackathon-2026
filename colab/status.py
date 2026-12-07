"""Runs on the Colab VM: prints llama-server state, download size, GPU memory, and the tunnel URL."""

import subprocess

CMD = r"""
echo "--- server process"; pgrep -fa llama-server | cut -c1-100
echo "--- health"; curl -s -m 3 http://localhost:11434/health
echo; echo "--- log tail"; tail -c 1200 /content/llama-server.log
echo; echo "--- cache"; du -sh ~/.cache/llama.cpp 2>/dev/null
echo "--- gpu"; nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader
echo "--- tunnel"; grep -o 'https://[a-z0-9-]*\.trycloudflare\.com' /content/tunnel.log 2>/dev/null | head -1
"""
print(subprocess.run(CMD, shell=True, capture_output=True, text=True).stdout)
