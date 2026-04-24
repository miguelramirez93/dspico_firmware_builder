#!/bin/bash
set -e

echo "Starting firmware build process inside Docker container..."

# The repository should already be mounted at /dspico/dspico-firmware from the host
cd /dspico/dspico-firmware

# Verify we have the ROM file
if [ ! -f "/dspico/default.nds" ]; then
    echo "ERROR: default.nds not found in /dspico/"
    echo "Please ensure the ROM file is mounted correctly."
    exit 1
fi

# Create roms directory and copy the ROM
echo "Setting up roms directory..."
mkdir -p roms
cp /dspico/default.nds roms/

# Check ROM size and provide info (Linux inside container)
ROM_SIZE=$(stat -c%s roms/default.nds)
echo "ROM size: $ROM_SIZE bytes (~$(($ROM_SIZE / 1024)) KB)"

# If ROM is reasonably sized, let the user know
if [ $ROM_SIZE -lt $((1500 * 1024)) ]; then
    echo "ROM size is acceptable for RP2040 flashing."
else
    echo "WARNING: ROM size may be too large for RP2040 flash memory."
fi

# Compile the firmware
echo "Compiling firmware..."
./compile.sh

# Copy the resulting .uf2 file to the host-mounted directory
echo "Copying firmware to shared directory..."
cp build/DSpico.uf2 /dspico/

echo "Build completed successfully!"
echo "Firmware file: /dspico/DSpico.uf2"