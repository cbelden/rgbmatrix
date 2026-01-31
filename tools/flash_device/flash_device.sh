#!/bin/bash
#
# flash_device - Copy a device script to the CIRCUITPY drive
#
# Usage: ./flash_device.sh <script_name>
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

# Get the repo root (parent of tools directory)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
DEVICE_DIR="$REPO_ROOT/device"

# CIRCUITPY mount point
CIRCUITPY="/Volumes/CIRCUITPY"

usage() {
    echo "Usage: $0 <script_name>"
    echo ""
    echo "Arguments:"
    echo "  script_name    Name of a subfolder under device/ containing code.py"
    echo ""
    echo "Available scripts:"
    if [ -d "$DEVICE_DIR" ]; then
        for dir in "$DEVICE_DIR"/*/; do
            if [ -f "${dir}code.py" ]; then
                echo "  - $(basename "$dir")"
            fi
        done
    fi
    exit 1
}

error() {
    echo -e "${RED}Error: $1${NC}" >&2
    exit 1
}

warn() {
    echo -e "${YELLOW}Warning: $1${NC}" >&2
}

success() {
    echo -e "${GREEN}$1${NC}"
}

# Check arguments
if [ $# -lt 1 ]; then
    usage
fi

if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    usage
fi

SCRIPT_NAME="$1"
SOURCE_FILE="$DEVICE_DIR/$SCRIPT_NAME/code.py"

# Validate script exists
if [ ! -d "$DEVICE_DIR/$SCRIPT_NAME" ]; then
    error "Script folder not found: device/$SCRIPT_NAME"
fi

if [ ! -f "$SOURCE_FILE" ]; then
    error "code.py not found in device/$SCRIPT_NAME/"
fi

# Check if CIRCUITPY is mounted
if [ ! -d "$CIRCUITPY" ]; then
    error "CIRCUITPY drive not mounted at $CIRCUITPY"
fi

# Copy the file
echo "Copying device/$SCRIPT_NAME/code.py to CIRCUITPY..."
cp "$SOURCE_FILE" "$CIRCUITPY/code.py"

success "Done! Flashed $SCRIPT_NAME to CIRCUITPY"
