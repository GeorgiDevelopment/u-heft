#!/usr/bin/env python3
"""Testseiten mit Stempeln und Aufklebern für die OCR-Messung (tool/ocr_bench.sh).

    tool/ocr_testpages.py <ergebnisseite.png> <ausgabeverzeichnis>

Eingabe: eine ausgefüllte U4-Ergebnisseite als PNG (~1165 × 1653 px, Körpermaße 6120/61/40, Datum 15.07.2026).
Ausgabe: stempel_violett, stempel_blau, stempel_rot_rund, aufkleber, aufkleber_schraeg (PNG); Foto-Fassungen
(Perspektive, Rauschen) lassen sich wie die übrigen Testbilder mit ImageMagick erzeugen. Die Sollwerte
stehen in integration_test/ocr_benchmark_test.dart. Benötigt Pillow (python3 -m pip install pillow) und macOS-Schriften.
"""
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

random.seed(7)
if len(sys.argv) != 3:
    sys.exit(__doc__)
source, out = sys.argv[1:]
os.makedirs(out, exist_ok=True)
base = Image.open(source).convert("RGB")
W, H = base.size
arial = "/System/Library/Fonts/Supplemental/Arial.ttf"
hand = "/System/Library/Fonts/Supplemental/Bradley Hand Bold.ttf"

def stamp_layer(size, color, lines, shape):
    """Stempel auf transparenter Fläche: leicht unvollständige Farbe, Rahmen oder Kreis."""
    w, h = size
    im = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    f = ImageFont.truetype(arial, int(h / (len(lines) + 1.6)))
    if shape == "rect":
        d.rectangle([4, 4, w - 5, h - 5], outline=color, width=5)
    else:
        d.ellipse([4, 4, w - 5, h - 5], outline=color, width=6)
        d.ellipse([22, 22, w - 23, h - 23], outline=color, width=2)
    y = h * 0.14
    for t in lines:
        tw = d.textlength(t, font=f)
        d.text(((w - tw) / 2, y), t, font=f, fill=color)
        y += f.size * 1.2
    # Stempelfarbe ungleichmäßig: zufällige Löcher
    px = im.load()
    for _ in range(int(w * h * 0.06)):
        x, yy = random.randrange(w), random.randrange(h)
        r, g, b, a = px[x, yy]
        px[x, yy] = (r, g, b, int(a * 0.35))
    return im.filter(ImageFilter.GaussianBlur(0.8))

def paste_rot(page, layer, center, angle, alpha=0.82):
    rot = layer.rotate(angle, expand=True, resample=Image.BICUBIC)
    r, g, b, a = rot.split()
    a = a.point(lambda v: int(v * alpha))
    rot.putalpha(a)
    page.paste(rot, (int(center[0] - rot.width / 2), int(center[1] - rot.height / 2)), rot)

praxis = ["Dr. med. Anna Beispiel", "Fachärztin für Kinder-", "und Jugendmedizin", "Musterstr. 12 · 12345 Musterstadt", "Tel. 01234 567890"]

variants = {
  # Stempel unten rechts im Unterschriftsfeld, violett, 12° gedreht
  "stempel_violett": [("rect", (118, 52, 160), (560, 330), 12, (870, 1155))],
  # blauer Stempel, ragt über die Werte
  "stempel_blau": [("rect", (30, 70, 170), (560, 330), -8, (620, 360))],
  # roter runder Stempel über der Unterschrift + violetter Praxisstempel
  "stempel_rot_rund": [("round", (190, 30, 40), (330, 330), 25, (700, 1130)),
                       ("rect", (118, 52, 160), (560, 330), -4, (640, 1030))],
}
texts = {
  "stempel_violett": praxis,
  "stempel_blau": praxis,
  "stempel_rot_rund": ["PRAXIS", "DR. BEISPIEL", "KINDERARZT", "12345 MUSTERSTADT"],
}
for name, items in variants.items():
    page = base.copy().convert("RGBA")
    for shape, color, size, angle, center in items:
        lines = texts[name] if shape == "round" or name != "stempel_rot_rund" else praxis
        paste_rot(page, stamp_layer(size, color + (255,), lines, shape), center, angle)
    page.convert("RGB").save(os.path.join(out, f"{name}.png"))

# Aufkleber: weißes Etikett mit Impfangaben, schräg und leicht schattiert, auf Seite 31 geklebt.
def sticker(name, angle, pos, size=(700, 280)):
    page = base.copy().convert("RGBA")
    lab = Image.new("RGBA", size, (252, 252, 250, 255))
    d = ImageDraw.Draw(lab)
    f1 = ImageFont.truetype(arial, 34)
    f2 = ImageFont.truetype(arial, 28)
    d.rectangle([0, 0, size[0] - 1, size[1] - 1], outline=(190, 190, 190, 255), width=2)
    d.text((24, 18), "Infanrix hexa", font=f1, fill=(20, 20, 20, 255))
    d.text((24, 74), "Ch.-B.: A21CB234A", font=f2, fill=(30, 30, 30, 255))
    d.text((24, 118), "Impfdatum: 14.04.2026", font=f2, fill=(30, 30, 30, 255))
    d.text((24, 162), "Rotarix  Ch.-B.: AROLC321AA", font=f2, fill=(30, 30, 30, 255))
    sh = Image.new("RGBA", (size[0] + 30, size[1] + 30), (0, 0, 0, 0))
    ImageDraw.Draw(sh).rectangle([10, 14, size[0] + 12, size[1] + 14], fill=(0, 0, 0, 70))
    sh = sh.filter(ImageFilter.GaussianBlur(5))
    sh.paste(lab, (6, 6), lab)
    rot = sh.rotate(angle, expand=True, resample=Image.BICUBIC)
    page.paste(rot, (pos[0], pos[1]), rot)
    # stempel über den Rand des Aufklebers (Praxis bestätigt)
    paste_rot(page, stamp_layer((520, 250), (118, 52, 160, 255), praxis[:3], "rect"), (pos[0] + 540, pos[1] + 330), -10)
    page.convert("RGB").save(os.path.join(out, f"{name}.png"))

sticker("aufkleber", 4, (80, 560))
sticker("aufkleber_schraeg", -9, (120, 520))
