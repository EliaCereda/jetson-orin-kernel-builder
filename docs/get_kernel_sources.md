# Kernel Source Setup Script Documentation

## Overview

This Bash script automates the process of downloading, extracting, and configuring the kernel source for NVIDIA Jetson devices running Linux for Tegra (L4T) version 36.X (Ubuntu 22.04 Jammy) or 39.X (Ubuntu 24.04 Noble). It retrieves the kernel source, out-of-tree modules, and display driver source from NVIDIA's developer site, extracts them to `/usr/src/`, and configures them with the current kernel settings. The script also manages existing kernel sources based on user input or command-line flags, ensures necessary dependencies are installed, and logs all actions to a timestamped file for reference.

## Requirements

To run this script successfully, the following are required:

- **Operating System**: A Jetson device running Ubuntu 22.04 Jammy with L4T 36.X (JetPack 6.X), or Ubuntu 24.04 Noble with L4T 39.X (JetPack 7.X).
- **Internet Access**: Required to download the kernel source files from NVIDIA's developer site.
- **Sudo Privileges**: Necessary for writing to `/usr/src/`, extracting files, and installing packages.
- **Utilities**: 
  - `wget`: For downloading the source file (typically pre-installed on Ubuntu).
  - `tar`: For extracting tarballs (typically pre-installed on Ubuntu).
- **Dependency**: 
  - `libssl-dev`: Required for kernel building; the script will install it if absent.
- **File Access**: Read access to `/etc/nv_tegra_release` for L4T version detection and `/proc/config.gz` for kernel configuration.

## Usage
```bash
./scripts/get_kernel_sources.sh [--force-replace | --force-backup] [--l4t-version <X.Y.Z>]
```

### Options
--force-replace:
Deletes existing kernel sources in /usr/src/kernel without prompting and downloads fresh sources.

--force-backup:
Backs up existing kernel sources to a timestamped directory (e.g., /usr/src/kernel_backup_YYYYMMDD_HHMMSS) without prompting and downloads fresh sources.

--l4t-version <X.Y.Z>:
Fetches the sources of the given L4T release (e.g. `39.2.2`) instead of the one in /etc/nv_tegra_release. Use it to build a custom kernel for a release before upgrading the L4T packages to it. The `.config` and `LOCALVERSION` are still taken from the running kernel, so set `LOCALVERSION` to the new release's ABI before building.

If no options are provided and kernel sources already exist in /usr/src/kernel, the script will prompt you to choose an action:
[K]eep: Retain existing sources and exit (default).

[R]eplace: Delete existing sources and download new ones.

[B]ackup: Backup existing sources to a timestamped directory and download new ones.

## Notes
The script requires sudo privileges and will prompt for a password if necessary.

All actions are logged to a timestamped file in the ./logs directory (e.g., ./logs/get_kernel_sources_YYYYMMDD_HHMMSS.log).



