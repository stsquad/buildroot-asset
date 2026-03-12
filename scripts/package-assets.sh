#!/bin/bash

# Buildroot Asset Wrapper - Packaging Script
# This script bundles images and metadata into a release-ready package.

set -e

# --- Configuration ---
ARTIFACTS_DIR="artifacts"
PACKAGE_DIR="release_assets"
DEFAULT_PACKAGE_NAME="buildroot-assets-$(date +%Y%m%d-%H%M%S).tar.gz"
PACKAGE_NAME="${1:-$DEFAULT_PACKAGE_NAME}"

# --- Environment Setup ---
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${PROJECT_ROOT}"

if [ ! -d "${ARTIFACTS_DIR}" ]; then
    echo "Error: ${ARTIFACTS_DIR} does not exist. Run scripts/build.sh first."
    exit 1
fi

mkdir -p "${PACKAGE_DIR}"

# --- Create Manifest ---
echo "Generating manifest..."
cat <<EOF > "${ARTIFACTS_DIR}/manifest.txt"
Build Date: $(date)
Buildroot Version: $(cat ${ARTIFACTS_DIR}/buildroot-version.txt)
Files included:
$(ls -1 "${ARTIFACTS_DIR}")
EOF

# --- Package ---
echo "Creating archive ${PACKAGE_NAME}..."
tar -cvzf "${PACKAGE_DIR}/${PACKAGE_NAME}" -C "${ARTIFACTS_DIR}" .

echo "-------------------------------------------------------"
echo "Packaging successful!"
echo "Asset created: ${PACKAGE_DIR}/${PACKAGE_NAME}"
echo "-------------------------------------------------------"
