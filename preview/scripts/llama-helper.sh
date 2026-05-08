#!/usr/bin/env bash

set -e  # stop on error

echo "==> Removing old llama.cpp directory..."
rm -rf ~/llama.cpp

echo "==> Cloning fresh llama.cpp from GitHub..."
git clone https://github.com/ggerganov/llama.cpp.git ~/llama.cpp

cd ~/llama.cpp

echo "==> Configuring build with CUDA support..."
cmake -B build 
-DGGML_CUDA=ON 
-DBUILD_SHARED_LIBS=ON 
-DGGML_BACKEND_DL=OFF

echo "==> Building (this may take a while)..."
cmake --build build -j$(nproc)

echo "==> Done!"
echo "Run with:"
echo "./build/bin/llama-cli -m your_model.gguf -ngl 999"

