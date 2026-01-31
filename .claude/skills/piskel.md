# Piskel Import and Flash

Import and flash pixel art from Piskel to the RGB matrix.

## Usage

```
/piskel <action> <file>
```

### Actions

- `import <path>` - Copy a Piskel ZIP export to assets/slideshows/
- `flash <name>` - Convert a slideshow to BMPs and copy to CIRCUITPY
- `import-flash <path>` - Import and flash in one step

## Instructions

When the user invokes this skill:

### For `import`:
1. Copy the specified ZIP file to `assets/slideshows/`
2. Use the original filename unless the user specifies a different name
3. Confirm the import was successful

### For `flash`:
1. The `<name>` should be the name of a ZIP file in `assets/slideshows/` (with or without .zip extension)
2. Run `rm -rf /Volumes/CIRCUITPY/bmps`
2. Run `./tools/piskel2bmp/piskel2bmp.sh assets/slideshows/<name>.zip -o /Volumes/CIRCUITPY/bmps`
3. This converts the PNGs to BMPs and copies them directly to the CIRCUITPY drive
4. Confirm the flash was successful and report how many frames were converted

### For `import-flash`:
1. First import the file to assets/slideshows/
2. Then flash it to CIRCUITPY
3. This is a convenience for doing both steps at once

### Error handling:
- If CIRCUITPY is not mounted, inform the user to connect their Matrix Portal device
- If the ZIP file doesn't exist, inform the user
- If piskel2bmp fails, show the error output

### Examples:
- `/piskel import ~/Downloads/flame_demo.zip`
- `/piskel flash flame_demo`
- `/piskel import-flash ~/Downloads/new_animation.zip`
