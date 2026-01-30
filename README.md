# piskel2bmp

Convert Piskel pixel art exports to BMP files for Adafruit RGB Matrix Portal (32x64).

## Requirements

- ffmpeg

## Usage

```bash
./piskel2bmp.sh <input.zip> [output_dir]
```

### Arguments

- `input.zip` - ZIP file exported from Piskel containing PNG frames
- `output_dir` - Output directory for BMP files (default: `./bmps`)

### Example

```bash
# Export from Piskel as ZIP, then convert
./piskel2bmp.sh my_animation.zip

# Specify custom output directory
./piskel2bmp.sh my_animation.zip ./output
```

## Output

- 24-bit BMP files compatible with Adafruit Matrix Portal
- Filenames are sanitized (spaces replaced with underscores, special characters removed)

## Testing

```bash
./test/run_tests.sh
```

## References

- [Piskel](https://www.piskelapp.com/) - Free online pixel art editor
- [Adafruit Matrix Portal](https://learn.adafruit.com/pixel-art-matrix-display) - LED matrix display guide
