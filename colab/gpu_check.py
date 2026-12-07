"""Runs on the Colab VM: shows why llama-server did or did not use the GPU."""

import subprocess

CMD = r"""
grep -n -i -E "cuda|backend|offload|device|gpu|error|failed|warn" /content/llama-server.log | cut -c1-220 | head -40
echo "--- libs"; ls /content/llama/llama-b13034 | grep -i -E "cuda|ggml|cublas" | head -20
echo "--- driver"; nvidia-smi --query-gpu=driver_version --format=csv,noheader; ls /usr/local | grep -i cuda
"""
print(subprocess.run(CMD, shell=True, capture_output=True, text=True).stdout)
