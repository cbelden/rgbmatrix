#!/bin/bash
#
# piskel2bmp - Convert Piskel PNG exports to BMP files for Adafruit Matrix Portal
#
# Usage: ./piskel2bmp.sh <input.zip> [output_dir]
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

usage() {
    echo "Usage: $0 <input.zip> [output_dir]"
    echo ""
    echo "Arguments:"
    echo "  input.zip   ZIP file exported from Piskel containing PNG frames"
    echo "  output_dir  Output directory for BMP files (default: ./bmps)"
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

# Check arguments
if [ $# -lt 1 ]; then
    usage
fi

INPUT_ZIP="$1"
OUTPUT_DIR="${2:-./bmps}"

# Validate input file
if [ ! -f "$INPUT_ZIP" ]; then
    error "Input file not found: $INPUT_ZIP"
fi

if [[ ! "$INPUT_ZIP" =~ \.zip$ ]]; then
    error "Input file must be a ZIP file"
fi

# Check for ffmpeg
if ! command -v ffmpeg &> /dev/null; then
    error "ffmpeg is required but not installed"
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

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Convert each PNG to BMP
CONVERTED=0
while IFS= read -r png_file; do
    # Get base filename without path and extension
    base_name=$(basename "$png_file" .png)

    # Sanitize the filename
    safe_name=$(sanitize_filename "$base_name")

    output_file="$OUTPUT_DIR/${safe_name}.bmp"

    echo "Converting: $(basename "$png_file") -> ${safe_name}.bmp"

    # Convert PNG to 24-bit BMP using ffmpeg
    # -nostdin prevents ffmpeg from consuming stdin (which breaks the while-read loop)
    ffmpeg -y -nostdin -i "$png_file" -pix_fmt bgr24 "$output_file" -loglevel error

    ((CONVERTED++))
done <<< "$PNG_FILES"

success "Done! Converted $CONVERTED file(s) to $OUTPUT_DIR/"
