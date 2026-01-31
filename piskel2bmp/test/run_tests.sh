#!/bin/bash
#
# Test suite for piskel2bmp
#

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
TEST_DIR="$SCRIPT_DIR/tmp"

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

pass() {
    echo -e "${GREEN}✓ $1${NC}"
}

fail() {
    echo -e "${RED}✗ $1${NC}"
    exit 1
}

cleanup() {
    rm -rf "$TEST_DIR"
}

setup() {
    cleanup
    mkdir -p "$TEST_DIR/fixtures"
    mkdir -p "$TEST_DIR/output"
}

# Generate test PNG files using ffmpeg
generate_test_pngs() {
    echo "Generating test fixtures..."

    # Create 32x64 test images with different colors
    ffmpeg -y -f lavfi -i "color=c=red:s=32x64:d=1" -frames:v 1 \
        "$TEST_DIR/fixtures/frame_001.png" -loglevel error

    ffmpeg -y -f lavfi -i "color=c=green:s=32x64:d=1" -frames:v 1 \
        "$TEST_DIR/fixtures/frame_002.png" -loglevel error

    ffmpeg -y -f lavfi -i "color=c=blue:s=32x64:d=1" -frames:v 1 \
        "$TEST_DIR/fixtures/frame 003 with spaces.png" -loglevel error

    # Create the test ZIP
    (cd "$TEST_DIR/fixtures" && zip -q "../test_input.zip" *.png)
}

# Test: Basic conversion
test_basic_conversion() {
    "$PROJECT_DIR/piskel2bmp.sh" -o "$TEST_DIR/output" "$TEST_DIR/test_input.zip"

    # Check that BMP files were created
    if [ ! -f "$TEST_DIR/output/frame_001.bmp" ]; then
        fail "Basic conversion: frame_001.bmp not created"
    fi

    if [ ! -f "$TEST_DIR/output/frame_002.bmp" ]; then
        fail "Basic conversion: frame_002.bmp not created"
    fi

    pass "Basic conversion"
}

# Test: Filename sanitization (spaces removed)
test_filename_sanitization() {
    # The file "frame 003 with spaces.png" should become "frame_003_with_spaces.bmp"
    if [ ! -f "$TEST_DIR/output/frame_003_with_spaces.bmp" ]; then
        fail "Filename sanitization: spaces not converted to underscores"
    fi

    pass "Filename sanitization"
}

# Test: BMP dimensions are correct
test_bmp_dimensions() {
    # Use ffprobe to check dimensions
    dims=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height \
        -of csv=p=0 "$TEST_DIR/output/frame_001.bmp")

    if [ "$dims" != "32,64" ]; then
        fail "BMP dimensions: expected 32,64 but got $dims"
    fi

    pass "BMP dimensions (32x64)"
}

# Test: Missing input file
test_missing_input() {
    if "$PROJECT_DIR/piskel2bmp.sh" "/nonexistent/file.zip" 2>/dev/null; then
        fail "Missing input: should have failed"
    fi

    pass "Missing input file handling"
}

# Test: Invalid file type
test_invalid_file_type() {
    echo "not a zip" > "$TEST_DIR/fake.txt"

    if "$PROJECT_DIR/piskel2bmp.sh" "$TEST_DIR/fake.txt" 2>/dev/null; then
        fail "Invalid file type: should have failed"
    fi

    pass "Invalid file type handling"
}

# Test: Portrait mode rotation
test_portrait_mode() {
    mkdir -p "$TEST_DIR/portrait_output"

    "$PROJECT_DIR/piskel2bmp.sh" -p -o "$TEST_DIR/portrait_output" "$TEST_DIR/test_input.zip"

    # Check that BMP was created
    if [ ! -f "$TEST_DIR/portrait_output/frame_001.bmp" ]; then
        fail "Portrait mode: frame_001.bmp not created"
    fi

    # Verify dimensions are rotated (64x32 instead of 32x64)
    dims=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height \
        -of csv=p=0 "$TEST_DIR/portrait_output/frame_001.bmp")

    if [ "$dims" != "64,32" ]; then
        fail "Portrait mode: expected 64,32 but got $dims"
    fi

    pass "Portrait mode rotation (64x32)"
}

# Run all tests
main() {
    echo "Running piskel2bmp tests..."
    echo ""

    setup
    generate_test_pngs

    echo ""
    echo "Running tests..."

    test_basic_conversion
    test_filename_sanitization
    test_bmp_dimensions
    test_portrait_mode
    test_missing_input
    test_invalid_file_type

    echo ""
    echo -e "${GREEN}All tests passed!${NC}"

    cleanup
}

main "$@"
