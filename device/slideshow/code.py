# SPDX-FileCopyrightText: 2020 Melissa LeBlanc-Williams for Adafruit Industries
# SPDX-FileCopyrightText: 2020 Erin St Blaine for Adafruit Industries
# SPDX-FileCopyrightText: 2026 Calvin Belden for Yusuf and Musa
#
# SPDX-License-Identifier: MIT

"""
Based on "Code the slideshow:"
https://learn.adafruit.com/matrix-portal-rgb-display-handbag/code-the-slideshow

But simplified to just display a set of bmps. Planning on using this to show
animations on the RGB matrix.
"""

import time
import board
import displayio
import busio
from digitalio import DigitalInOut, Pull
from adafruit_matrixportal.matrix import Matrix
from adafruit_slideshow import PlayBackOrder, SlideShow, HorizontalAlignment

DWELL_SEC = 0.1
IMAGE_FOLDER = "/bmps"

matrix = Matrix(bit_depth=6)
display = matrix.display

i = 0
NUM_FOLDERS = 2 #first folder is numbered 0

slideshow = SlideShow(
    display,
    None,
    folder=IMAGE_FOLDER,
    order=PlayBackOrder.ALPHABETICAL,
    auto_advance=True,
    fade_effect=False,
    dwell=DWELL_SEC,
    h_align=HorizontalAlignment.RIGHT,
)

empty_group = displayio.Group()

while slideshow.update():
    pass
