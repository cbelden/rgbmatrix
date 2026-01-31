# Slideshows

This folder contains ZIP files of PNG frames exported from [Piskel](https://www.piskelapp.com/).

Each ZIP file represents an animated pixel art sequence that can be converted to BMP files using the `piskel2bmp` tool and displayed on the RGB matrix.

## Usage

1. Create pixel art animation in Piskel
2. Export as PNG (Export > Zip)
3. Place the ZIP file in this folder
4. Convert to BMPs: `./tools/piskel2bmp/piskel2bmp.sh assets/slideshows/<name>.zip`
