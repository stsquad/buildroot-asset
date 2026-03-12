# Implementation Plan: Buildroot Asset Wrapper

## Overview

Build a CI/CD pipeline that automates building Buildroot images and publishes them as GitHub release assets with reproducibility metadata.

## Components to Create

### 1. Buildroot Submodule Setup

- Add Buildroot as a git submodule (e.g., `git submodule add https://github.com/buildroot/buildroot.git buildroot`)
- Create a `.gitmodules` file to track the submodule

### 2. Build Script (`scripts/build.sh`)

A shell script that:
- Initializes and updates the buildroot submodule
- Applies a defconfig (or custom `.config`)
- Runs the buildroot build (`make`)
- Copies output images from `buildroot/output/images/` to an `artifacts/` directory
- Captures metadata:
  - The `.config` used for the build
  - The buildroot `HEAD` commit reference
- Cleans up the build tree (`make clean` or removing `output/`)

### 3. Configuration (`configs/`)

- Directory for storing defconfig files or custom configurations
- Example: `configs/qemu_arm_defconfig` or a custom config

### 4. GitHub Actions Workflow (`.github/workflows/build-and-release.yml`)

A workflow that:
- Triggers on pushes to main/tags or manual dispatch
- Checks out the repo with submodules
- Runs the build script
- Creates a GitHub release with:
  - Built images (e.g., `rootfs.ext2`, `zImage`, etc.)
  - `.config` file
  - `buildroot-version.txt` (containing the HEAD reference)

### 5. Artifact Packaging Script (`scripts/package-assets.sh`)

- Bundles images + metadata into a tarball or zip
- Generates a manifest or README for the release

---

## Directory Structure

```
buildroot-asset.git/
├── .github/
│   └── workflows/
│       └── build-and-release.yml
├── buildroot/                  # submodule
├── configs/
│   └── default_defconfig
├── scripts/
│   ├── build.sh
│   └── package-assets.sh
├── artifacts/                  # .gitignore'd, build outputs go here
├── .gitignore
├── .gitmodules
└── README.md
```

---

## Implementation Steps

| Step | Task                               | Status | Details                                                       |
|------|------------------------------------|--------|---------------------------------------------------------------|
| 1    | Add `.gitignore`                   | ✅     | Ignore `artifacts/`, `buildroot/output/`, build intermediates |
| 2    | Add Buildroot submodule            | ✅     | `git submodule add` the official buildroot repo               |
| 3    | Create `configs/`                  | ✅     | Add at least one defconfig to build                           |
| 4    | Create `scripts/build.sh`          | ✅     | Main build logic with cleanup                                 |
| 5    | Create `scripts/package-assets.sh` | ⬜     | Package images + metadata                                     |
| 6    | Create GitHub Actions workflow     | ⬜     | Automate build & release on tags                              |
| 7    | Update `README.md`                 | ⬜     | Document usage, rebuilding instructions                       |

---

## Notes

- The buildroot build can take significant time (30min+), so GitHub Actions runners need sufficient timeout
- Consider caching strategies for faster rebuilds (ccache, dl/ directory caching)
- The artifacts should be self-contained enough for users to reproduce the build manually
