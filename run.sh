#!/bin/bash
set -e

echo "=== DSpico Firmware Build Script ==="
echo

# Check if docker is installed
if ! command -v docker &> /dev/null; then
    echo "[ERROR] Docker not found. Please install Docker first."
    exit 1
fi

echo "[INFO] Docker found. Proceeding..."

# Check if default.nds exists in root
if [ ! -f "default.nds" ]; then
    echo "[ERROR] default.nds not found in project root."
    echo "[INFO] Please place your DS ROM file as 'default.nds' in this directory."
    exit 1
fi

# Get ROM size for info (BSD/macOS compatible)
if stat -f%z default.nds &>/dev/null; then
    ROM_SIZE=$(stat -f%z default.nds)
else
    ROM_SIZE=$(stat -c%s default.nds 2>/dev/null || echo "0")
fi
echo "[INFO] Found default.nds: $(($ROM_SIZE / 1024)) KB"

# Clone dspico-firmware repository if not present
if [ ! -d "dspico-firmware" ]; then
    echo "[INFO] Cloning dspico-firmware repository..."
    git clone https://github.com/LNH-team/dspico-firmware.git
fi
echo "[INFO] Initializing submodules..."
cd dspico-firmware && git submodule update --init && cd pico-sdk && git submodule update --init && cd ../..

# Clean previous container/images if they exist (for fresh start)
echo "[INFO] Preparing clean build environment..."
docker rm dspico-build-container 2>/dev/null || true
docker rmi dspico-firmware-image:latest 2>/dev/null || true

# Build the docker image
echo "[BUILD] Constructing firmware compilation environment..."
docker build -t dspico-firmware-image:latest .

# Run the container with volume mount for the already-cloned repository
echo "[EXECUTE] Launching build container..."
docker run --rm \
    --name dspico-build-container \
    -v "$(pwd)/dspico-firmware:/dspico/dspico-firmware:rw" \
    -v "$(pwd)/default.nds:/dspico/default.nds:ro" \
    -v "$(pwd):/dspico:rw" \
    dspico-firmware-image:latest

# Final status
if [ -f "DSpico.uf2" ]; then
    # Get UF2 size for info (BSD/macOS compatible)
    if stat -f%z DSpico.uf2 &>/dev/null; then
        UF2_SIZE=$(stat -f%z DSpico.uf2)
    else
        UF2_SIZE=$(stat -c%s DSpico.uf2 2>/dev/null || echo "0")
    fi
    echo "[SUCCESS] Firmware build completed!"
    echo "[OUTPUT] DSpico.uf2 generated: $(($UF2_SIZE / 1024)) KB"
else
    echo "[ERROR] Build completed but DSpico.uf2 not found."
    exit 1
fi