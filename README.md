# DSpico Firmware Build Guide

This repository contains the necessary files to build the DSpico firmware using Docker for an isolated, reproducible build environment.

## Prerequisites

- [Docker](https://www.docker.com/get-started) installed and running
- A valid DS ROM file named `default.nds` placed in the project root directory
  - The ROM must contain NTR blowfish keys for proper functionality
  - ROM size should be reasonable for RP2040 flash memory (<1.5MB recommended)
  - The ROM file can be obtained from the TWiLightMenu release: download https://github.com/DS-Homebrew/TWiLightMenu/releases/latest/download/TWiLightMenu-Flashcard.7z, extract BOOT.NDS and rename it to default.nds
- The build script is designed to work on both Linux and macOS environments.

## Files in this Repository

- `run.sh` - Main script to build the firmware
- `firmware_builder.sh` - Script executed inside the Docker container
- `Dockerfile` - Defines the build environment
- `dspico_config.md` - Context and requirements documentation
- `default.nds` - Your DS ROM file (must be provided by user)
- `dspico-firmware/` - Cloned repository (created during build process)
- `DSpico.uf2` - Generated firmware output (created after successful build)

## How to Build the Firmware

1. **Ensure Docker is running** on your system

2. **Place your DS ROM file** as `default.nds` in this directory:
   ```
   cp /path/to/your/rom.nds ./default.nds
   ```

3. **Run the build script**:
   ```bash
   ./run.sh
   ```

4. **Wait for the build to complete**. The script will:
   - Check for Docker and your ROM file
   - Download the latest DSpico firmware release
   - Initialize and update submodules
   - Build the firmware inside an isolated Docker container
   - Generate the `DSpico.uf2` file in the project root

5. **Locate the output**: After successful completion, you'll find:
   ```
   ./DSpico.uf2
   ```

## Build Process Details

The build process follows these steps:
1. Validates prerequisites (Docker, ROM file)
2. Cleans any previous build artifacts for a fresh start
3. Builds a Docker image with all required dependencies
4. Runs the container with your code and ROM mounted
5. Compiles the firmware using the provided `compile.sh` script
6. Copies the resulting `DSpico.uf2` back to the host directory

## Troubleshooting

- **Docker not found**: Install Docker from https://www.docker.com/get-started
- **ROM file not found**: Ensure `default.nds` exists in the project root
- **Build failures**: Check the output for specific error messages
- **File permissions**: Ensure scripts are executable (`chmod +x run.sh firmware_builder.sh`)

## Important Notes

- The build process uses the latest release of the dspico-firmware repository
- All compilation happens inside the Docker container - your host system remains clean
- The repository is cloned on your host machine, then mounted read-only into the container
- Retrying the build will automatically clean previous containers and images for a fresh start
- The resulting `DSpico.uf2` file is what you'll flash to your DSpico hardware

## Flashing the Firmware

Once you have the `DSpico.uf2` file:
1. Put your DSpico board into bootloader mode
2. Copy the `DSpico.uf2` file to the device when it appears as a USB mass storage device
3. Wait for the flash process to complete and the board to reboot

For more information about the DSpico project, visit the GitHub repository:
https://github.com/LNH-team/dspico-firmware