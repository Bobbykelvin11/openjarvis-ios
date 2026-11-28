#!/usr/bin/env python3
"""Generates the OpenJarvis app icon (1024x1024, opaque)."""
import math, os
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "OpenJarvis", "Assets.xcassets", "AppIcon.appiconset", "AppIcon-1024.png")
S = 1024
img = Image.new("RGB", (S, S))
px = img.load()
a, b = (22, 22, 24), (37, 99, 235)
for y in range(S):
    for x in range(S):
        t = (x * 0.4 + y * 0.6) / S
        px[x, y] = tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))
glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
g = ImageDraw.Draw(glow)
g.ellipse([S*0.2, S*0.2, S*0.8, S*0.8], fill=(236, 72, 153, 120))
glow = glow.filter(ImageFilter.GaussianBlur(90))
img.paste(glow, (0, 0), glow)
d = ImageDraw.Draw(img)
# ring + J monogram
d.ellipse([S*0.2, S*0.2, S*0.8, S*0.8], outline=(255, 255, 255), width=int(S*0.04))
w = int(S*0.07)
d.rounded_rectangle([S*0.52, S*0.30, S*0.52+w, S*0.62], radius=w//2, fill=(255, 255, 255))
d.arc([S*0.34, S*0.46, S*0.59, S*0.70], start=0, end=180, fill=(255, 255, 255), width=w)
d.ellipse([S*0.56, S*0.24, S*0.56+w*1.2, S*0.24+w*1.2], fill=(253, 224, 71))
img.save(OUT)
print("wrote", OUT)
