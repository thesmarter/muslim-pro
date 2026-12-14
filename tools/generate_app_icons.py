#!/usr/bin/env python3
"""Generate in-app/splash icon assets from the current (green book) icon.

Master: tools/splash/app_icon_master.png — the current green-book artwork
with its green square background keyed out (transparent) and the baked-in
wordmark removed, so the in-app icon blends into any background. The
Android launcher icons in mipmap-* keep the original opaque artwork and
are left untouched; iOS icons are flattened back onto the green.

Outputs:
  - assets/images/app_icon.png                  (in-app icon, 512px)
  - ios.../AppIcon.appiconset/*                 (opaque, per Contents.json;
                                                 previously still the default
                                                 Flutter logo)
  - android.../drawable-nodpi/splash_icon.png   (Android 12 splash emblem)
  - tools/splash/splash_{dark,light}.png + native splash copies, when the
    mockups exist (tools/splash/models/ or /tmp/opencode/splash_models/):
    android drawable{,-night}/background.png and iOS LaunchImage set.

The turquoise tasbih-tile artwork was removed entirely; do not re-add it.
"""
import json
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MASTER = os.path.join(ROOT, "tools/splash/app_icon_master.png")
BG_COLOR = (24, 122, 112, 255)  # sampled from the adaptive background


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    print(" ", os.path.relpath(path, ROOT))


def framed(master, px, fill, bg=None):
    """Master artwork (transparent background) centred in a px square,
    scaled so its longest side covers `fill` of the frame."""
    bbox = master.split()[3].getbbox()
    art = master.crop(bbox)
    scale = (px * fill) / max(art.size)
    art = art.resize((round(art.width * scale), round(art.height * scale)), Image.LANCZOS)
    canvas = Image.new("RGBA", (px, px), bg if bg else (0, 0, 0, 0))
    canvas.alpha_composite(art, ((px - art.width) // 2, (px - art.height) // 2))
    return canvas


def main():
    master = Image.open(MASTER).convert("RGBA")
    print("master:", MASTER, master.size)

    # In-app asset (splash screens, app bars, notifications, ...):
    # transparent background so it takes the colour behind it.
    save(framed(master, 512, 0.96),
         os.path.join(ROOT, "assets/images/app_icon.png"))

    # iOS app icons (must be opaque: flatten onto the artwork background).
    iconset = os.path.join(ROOT, "ios/Runner/Assets.xcassets/AppIcon.appiconset")
    with open(os.path.join(iconset, "Contents.json")) as f:
        contents = json.load(f)
    for entry in contents["images"]:
        size_pt = float(entry["size"].split("x")[0])
        scale = int(entry["scale"].rstrip("x"))
        px = int(size_pt * scale)
        save(framed(master, px, 0.96, bg=BG_COLOR).convert("RGB"),
             os.path.join(iconset, entry["filename"]))

    # Android 12 splash emblem (artwork inside the safe zone).
    res = os.path.join(ROOT, "android/app/src/main/res")
    emblem = framed(master, 512, 0.58)
    save(emblem, os.path.join(ROOT, "tools/splash/splash_icon.png"))
    save(emblem, f"{res}/drawable-nodpi/splash_icon.png")

    # Native splash screens from the approved mockups, if available.
    models = next(
        (p for p in (os.path.join(ROOT, "tools/splash/models"),
                     "/tmp/opencode/splash_models")
         if os.path.exists(os.path.join(p, "model_A_night.png"))),
        None,
    )
    if not models:
        print("mockups not found, skipping native splash backgrounds")
        return
    dark = Image.open(os.path.join(models, "model_A_night.png")).convert("RGBA")
    light = Image.open(os.path.join(models, "model_B_light.png")).convert("RGBA")
    dark_big = dark.resize((1080, 2337), Image.LANCZOS)
    light_big = light.resize((1080, 2337), Image.LANCZOS)
    save(dark_big, os.path.join(ROOT, "tools/splash/splash_dark.png"))
    save(light_big, os.path.join(ROOT, "tools/splash/splash_light.png"))
    for d in ("drawable", "drawable-v21"):
        save(light_big, f"{res}/{d}/background.png")
    for d in ("drawable-night", "drawable-night-v21"):
        save(dark_big, f"{res}/{d}/background.png")
    launch = os.path.join(ROOT, "ios/Runner/Assets.xcassets/LaunchImage.imageset")
    save(dark.resize((390, 844), Image.LANCZOS), f"{launch}/LaunchImage.png")
    save(dark.resize((780, 1688), Image.LANCZOS), f"{launch}/LaunchImage@2x.png")
    save(dark.resize((1170, 2532), Image.LANCZOS), f"{launch}/LaunchImage@3x.png")


if __name__ == "__main__":
    sys.exit(main())
