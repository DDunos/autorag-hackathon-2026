#!/bin/bash
# Runs on a fresh Colab VM over `colab ssh`: fetches the llama.cpp CUDA prebuilt and cloudflared.
# Then start the model with colab/start_server.sh (e.g. CTX=32768 bash /content/start_server.sh).
set -e
BUILD="${LLAMA_BUILD:-b13034}"
BASE="https://github.com/ggml-org/llama.cpp/releases/download/$BUILD"
nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
mkdir -p /content/llama && cd /content/llama
if [ ! -f .done ]; then
  for name in "llama-$BUILD-bin-ubuntu-cuda-12.8-x64.tar.gz" "cudart-llama-$BUILD-bin-ubuntu-cuda-12.8-x64.tar.gz"; do
    wget -q "$BASE/$name" && tar xzf "$name" && rm "$name"
  done
  touch .done
fi
if [ ! -x /usr/local/bin/cloudflared ]; then
  wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 -O /usr/local/bin/cloudflared
  chmod +x /usr/local/bin/cloudflared
fi
find /content/llama -name llama-server -type f | head -1
echo SETUP-DONE
