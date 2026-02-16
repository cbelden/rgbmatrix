#!/bin/bash
#
# piskel2bmp - Convert Piskel PNG exports to BMP files for Adafruit Matrix Portal
#
# Usage: ./piskel2bmp.sh [options] <input.zip> [output_dir]
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# Default options
ORIENTATION="landscape"
OUTPUT_DIR="./bmps"

usage() {
    echo "Usage: $0 [options] <input.zip>"
    echo ""
    echo "Arguments:"
    echo "  input.zip            ZIP file exported from Piskel containing PNG frames"
    echo ""
    echo "Options:"
    echo "  -o, --output <dir>   Output directory for BMP files (default: ./bmps)"
    echo "  -p, --portrait       Rotate images 90° for portrait mode (default: landscape)"
    echo "  -h, --help           Show this help message"
    exit 1
}

error() {
    echo -e "${RED}Error: $1${NC}" >&2
    exit 1
}

success() {
    echo -e "${GREEN}$1${NC}"
}

# Sanitize filename: remove spaces and special characters
sanitize_filename() {
    local name="$1"
    # Replace spaces with underscores, remove special chars except dash/underscore
    echo "$name" | tr ' ' '_' | tr -cd '[:alnum:]._-'
}

# Parse options
while [[ $# -gt 0 ]]; do
    case $1 in
        -o|--output)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        -p|--portrait)
            ORIENTATION="portrait"
            shift
            ;;
        -h|--help)
            usage
            ;;
        -*)
            error "Unknown option: $1"
            ;;
        *)
            break
            ;;
    esac
done

# Check arguments
if [ $# -lt 1 ]; then
    usage
fi

INPUT_ZIP="$1"

# Validate input file
if [ ! -f "$INPUT_ZIP" ]; then
    error "Input file not found: $INPUT_ZIP"
fi

if [[ ! "$INPUT_ZIP" =~ \.zip$ ]]; then
    error "Input file must be a ZIP file"
fi

# Check for Python3 with Pillow
if ! python3 -c "from PIL import Image" &> /dev/null; then
    error "Python3 with Pillow is required but not installed (pip install Pillow)"
fi

# Create temp directory
TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR" EXIT

echo "Extracting $INPUT_ZIP..."
unzip -q "$INPUT_ZIP" -d "$TEMP_DIR"

# Find PNG files (handle nested directories from Piskel export)
PNG_FILES=$(find "$TEMP_DIR" -name "*.png" -type f | sort)

if [ -z "$PNG_FILES" ]; then
    error "No PNG files found in ZIP"
fi

PNG_COUNT=$(echo "$PNG_FILES" | wc -l | tr -d ' ')
echo "Found $PNG_COUNT PNG file(s)"
echo "Mode: $ORIENTATION"

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Convert PNGs to indexed-color BMPs using Pillow
# Indexed BMP3 format is required by CircuitPython's displayio.OnDiskBitmap
CONVERTED=0
while IFS= read -r png_file; do
    # Get base filename without path and extension
    base_name=$(basename "$png_file" .png)

    # Sanitize the filename
    safe_name=$(sanitize_filename "$base_name")

    output_file="$OUTPUT_DIR/${safe_name}.bmp"

    echo "Converting: $(basename "$png_file") -> ${safe_name}.bmp"

    python3 -c "
from PIL import Image
img = Image.open('$png_file')
if '$ORIENTATION' == 'portrait':
    img = img.transpose(Image.ROTATE_270)
img = img.convert('P', colors=256)
img.save('$output_file')
"

    ((CONVERTED++))
done <<< "$PNG_FILES"

# Clean up macOS resource fork files that cause issues on FAT volumes
dot_clean "$OUTPUT_DIR" 2>/dev/null || true

success "Done! Converted $CONVERTED file(s) to $OUTPUT_DIR/"
