#!/bin/bash

# Buildroot Asset Wrapper - Build Script
# This script performs an out-of-tree build of Buildroot.

set -e

# --- Configuration ---
CONFIG_NAME="vkmark-arm64.config"
CONTINUE_BUILD=false
BUILDROOT_DIR="buildroot"
OUTPUT_DIR="output"
ARTIFACTS_DIR="artifacts"

# --- Argument Parsing ---
show_help() {
    echo "Usage: $0 [options] [config_name]"
    echo "Options:"
    echo "  --continue-build    Resume build using existing output/.config"
    echo "  --help              Show this help message"
    echo ""
    echo "Default config: ${CONFIG_NAME}"
}

while [[ "$#" -gt 0 ]]; do
    case $1 in
        --continue-build) CONTINUE_BUILD=true ;;
        --help) show_help; exit 0 ;;
        -*) echo "Unknown option: $1"; show_help; exit 1 ;;
        *) CONFIG_NAME=$1 ;;
    esac
    shift
done

CONFIG_FILE="configs/${CONFIG_NAME}"

# --- Environment Setup ---
# Get the absolute path of the project root
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${PROJECT_ROOT}"

echo "Project root: ${PROJECT_ROOT}"
echo "Using config: ${CONFIG_FILE}"

# --- Submodule Check ---
if [ ! -f "${BUILDROOT_DIR}/Makefile" ]; then
    echo "Initializing buildroot submodule..."
    git submodule update --init --recursive
fi

# --- Prepare Directories ---
mkdir -p "${ARTIFACTS_DIR}"
mkdir -p "${OUTPUT_DIR}"

# --- Buildroot Command Base ---
# Use O= to perform an out-of-tree build.
# This keeps the buildroot submodule clean.
BR_MAKE="make -C ${BUILDROOT_DIR} O=${PROJECT_ROOT}/${OUTPUT_DIR}"

# --- Apply Configuration ---
if [ "$CONTINUE_BUILD" = true ]; then
    echo "Continuing build using existing configuration..."
    if [ ! -f "${OUTPUT_DIR}/.config" ]; then
        echo "Error: ${OUTPUT_DIR}/.config not found. Cannot continue build."
        exit 1
    fi
else
    echo "Applying configuration from ${CONFIG_FILE}..."
    if [ ! -f "${CONFIG_FILE}" ]; then
        echo "Error: Configuration file ${CONFIG_FILE} not found!"
        exit 1
    fi

    # Copy the config to the output directory as .config
    cp "${CONFIG_FILE}" "${OUTPUT_DIR}/.config"

    # Update the config to match the current buildroot version (non-interactive)
    echo "Ensuring configuration is up-to-date..."
    ${BR_MAKE} olddefconfig
fi

# --- Build ---
echo "Starting Buildroot build (this may take a long time)..."
${BR_MAKE}

# --- Artifact Collection ---
echo "Collecting artifacts..."
# Copy images if they exist
if [ -d "${OUTPUT_DIR}/images" ]; then
    cp -v ${OUTPUT_DIR}/images/* "${ARTIFACTS_DIR}/"
fi

# Capture reproducibility metadata
echo "Capturing metadata..."
cp "${OUTPUT_DIR}/.config" "${ARTIFACTS_DIR}/buildroot.config"
(cd "${BUILDROOT_DIR}" && git rev-parse HEAD) > "${ARTIFACTS_DIR}/buildroot-version.txt"

echo "-------------------------------------------------------"
echo "Build successful!"
echo "Artifacts are available in: ${ARTIFACTS_DIR}/"
ls -lh "${ARTIFACTS_DIR}/"
echo "-------------------------------------------------------"
