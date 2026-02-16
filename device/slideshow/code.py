# SPDX-FileCopyrightText: 2020 Melissa LeBlanc-Williams for Adafruit Industries
# SPDX-FileCopyrightText: 2020 Erin St Blaine for Adafruit Industries
# SPDX-FileCopyrightText: 2026 Calvin Belden for Yusuf and Musa
#
# SPDX-License-Identifier: MIT

"""
Manual slideshow for RGB matrix that keeps the current frame visible
while loading the next one, preventing blinking between frames.
"""

import os
import time
import displayio
from adafruit_matrixportal.matrix import Matrix

FPS = 2
DWELL_SEC = 1.0 / FPS
IMAGE_FOLDER = "/bmps"

matrix = Matrix(bit_depth=6)
display = matrix.display

# Get sorted list of BMP files
files = sorted([
    IMAGE_FOLDER + "/" + f
    for f in os.listdir(IMAGE_FOLDER)
    if f.endswith(".bmp") and not f.startswith(".")
])

if not files:
    raise RuntimeError("No BMP files found in " + IMAGE_FOLDER)

group = displayio.Group()
display.root_group = group

# Load the first frame
bitmap = displayio.OnDiskBitmap(files[0])
tile_grid = displayio.TileGrid(bitmap, pixel_shader=bitmap.pixel_shader)
group.append(tile_grid)

frame = 0
last_advance = time.monotonic()

while True:
    now = time.monotonic()
    if now - last_advance >= DWELL_SEC:
        frame = (frame + 1) % len(files)
        new_bitmap = displayio.OnDiskBitmap(files[frame])
        new_tile_grid = displayio.TileGrid(new_bitmap, pixel_shader=new_bitmap.pixel_shader)
        # Swap: add new frame first, then remove old one
        group.append(new_tile_grid)
        group.pop(0)
        bitmap = new_bitmap
        tile_grid = new_tile_grid
        last_advance = now
