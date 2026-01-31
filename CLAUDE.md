# RGB Matrix Project

This project controls an RGB LED matrix via a Matrix Portal device running CircuitPython.

## Project Structure

- `assets/slideshows/` - Piskel ZIP exports for animations
- `tools/piskel2bmp/` - Script to convert Piskel exports to BMP format
- `/Volumes/CIRCUITPY/` - Mounted Matrix Portal device

## Piskel Workflow

### Create art

Create pixel art using https://www.piskelapp.com.

Tip: For best results, make sure your image is 32x64 pixels (to match the RGB matrix dimensions).

Once you're done, export as a zip file,

### Import a Piskel animation
Copy a Piskel ZIP export to the assets folder:
```
cp ~/Downloads/animation.zip assets/slideshows/
```

And then commit to the repo.

### Flash to device
1. Remove existing BMPs: `rm -rf /Volumes/CIRCUITPY/bmps`
2. Convert and copy: `./tools/piskel2bmp/piskel2bmp.sh assets/slideshows/<name>.zip -o /Volumes/CIRCUITPY/bmps`

Note: Just read `./tools/piskel2bmp/piskel2bmp.sh` implementation to see what other options/args exist.

### Error handling
- If CIRCUITPY is not mounted, the Matrix Portal device needs to be connected
- The piskel2bmp script converts PNGs from the ZIP to BMPs and copies them to the device
- Assume the device is an Adafruit matrix portal powering a 32x64 RGB matrix.
