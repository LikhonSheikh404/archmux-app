#!/bin/bash
set -e # Exit immediately if a command exits with a non-zero status.

# --- Configuration ---
ARCH_URL="http://os.archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz"
SIG_URL="${ARCH_URL}.sig"
GPG_KEY_ID="68B3537F39A313B3E574D06777193F152BDBE6A6"
KEYSERVER="hkp://keyserver.ubuntu.com"
INSTALL_DIR="$HOME/.archmux/arch"
TAR_FILE="$INSTALL_DIR/arch.tar.gz"
SIG_FILE="$INSTALL_DIR/arch.tar.gz.sig"

# --- Functions ---
info() {
    echo "[INFO] $1"
}

error() {
    echo "[ERROR] $1" >&2
    exit 1
}

cleanup() {
    info "Cleaning up downloaded files..."
    rm -f "$TAR_FILE" "$SIG_FILE"
}

# --- Main Script ---
info "Starting Arch Linux ARM installation for ArchMux."

# Ensure cleanup runs on script exit
trap cleanup EXIT

# Create installation directory
mkdir -p "$INSTALL_DIR"
info "Installation directory created at $INSTALL_DIR"

# Import GPG Key
info "Importing GPG public key..."
gpg --keyserver "$KEYSERVER" --recv-keys "$GPG_KEY_ID"
if [ $? -ne 0 ]; then
    error "Failed to import GPG key. Please check your network connection."
fi

# Download files
info "Downloading Arch Linux ARM bootstrap from $ARCH_URL..."
curl --progress-bar -L "$ARCH_URL" -o "$TAR_FILE"
info "Downloading signature from $SIG_URL..."
curl --progress-bar -L "$SIG_URL" -o "$SIG_FILE"

# Verify signature
info "Verifying the integrity of the bootstrap file..."
gpg --verify "$SIG_FILE" "$TAR_FILE"
if [ $? -ne 0 ]; then
    error "GPG signature verification failed! The bootstrap file may be corrupt or tampered with. Aborting installation."
fi
info "GPG verification successful."

# Extract the bootstrap tarball
info "Extracting bootstrap filesystem... (This may take a while)"
proot --link2symlink tar -C "$INSTALL_DIR" -xzf "$TAR_FILE" --strip-components=1

info "Arch Linux ARM installation is complete."
info "You can now launch it by running the 'arch' command."

exit 0
