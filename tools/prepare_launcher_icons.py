"""Generate Android launcher PNGs and a review sheet from the approved T."""

from hashlib import sha256
from math import ceil, hypot
from pathlib import Path
from xml.etree import ElementTree

from PIL import Image, ImageChops, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "apps/mobile"
SOURCE = APP / "assets/branding/trippulse_mark.png"
SOURCE_SHA256 = "97734a2d6e08d57c2561284eedc96534c7262203b009553c2f07adca9c8a2226"
RES = APP / "android/app/src/main/res"
PREVIEW = ROOT / "docs/branding/trippulse_launcher_icon_preview.png"
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
LAYER, VIEWPORT, SAFE_DIAMETER = 108, 72, 66
MARK_WIDTH, OFFSET_Y = 48, 4.5


def foreground(source, side, canvas_dp):
    scale = side / canvas_dp
    width = round(MARK_WIDTH * scale)
    height = round(source.height * width / source.width)
    # Round half-pixel ties toward the top to keep the stem clear of the mask.
    left = (side - width) // 2
    top = ceil((side - height) / 2 + OFFSET_Y * scale - 0.5)
    layer = Image.new("RGBA", (side, side))
    layer.paste(source.resize((width, height), Image.Resampling.BICUBIC), (left, top))
    return layer


def mask(shape, side):
    # These masks are for simulations and the pre-26 fallback only.
    size = side * 4
    result = Image.new("L", (size, size))
    draw = ImageDraw.Draw(result)
    bounds = (0, 0, size - 1, size - 1)
    if shape == "Squircle":
        radius = size / 2
        for y in range(size):
            dy = (y + 0.5 - radius) / radius
            inset = round(radius * (1 - (1 - dy**4) ** 0.25))
            draw.line((inset, y, size - 1 - inset, y), fill=255)
    elif shape == "Rounded square":
        draw.rounded_rectangle(bounds, radius=round(size * 0.23), fill=255)
    elif shape in ("Circle", "Teardrop"):
        draw.ellipse(bounds, fill=255)
        if shape == "Teardrop":
            draw.rectangle((size // 2, size // 2, size - 1, size - 1), fill=255)
    else:
        raise ValueError(shape)
    return result.resize((side, side), Image.Resampling.BOX)


def composite(layer, background, shape=None):
    icon = Image.new("RGBA", layer.size, background)
    icon.alpha_composite(layer)
    if shape:
        clip = mask(shape, layer.width)
        visible = layer.getchannel("A").point(lambda a: 255 if a else 0)
        if ImageChops.subtract(visible, clip).getbbox():
            raise ValueError(f"{shape} clips artwork at {layer.width} px")
        icon.putalpha(clip)
    return icon


def save_png(path, image):
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, optimize=True)
    with Image.open(path) as decoded:
        if (
            decoded.size != image.size
            or decoded.mode != image.mode
            or decoded.tobytes() != image.tobytes()
        ):
            raise ValueError(f"PNG failed to round-trip: {path}")
        return decoded.copy()


def generate(source, background, density, scale):
    folder = RES / f"mipmap-{density}"
    side = round(LAYER * scale)
    layer = foreground(source, side, LAYER)
    color = save_png(folder / "ic_launcher_foreground.png", layer)
    alpha = color.getchannel("A")
    silhouette = Image.new("RGBA", color.size, "white")
    silhouette.putalpha(alpha)
    mono = save_png(folder / "ic_launcher_monochrome.png", silhouette)
    if alpha.getextrema() != (0, 255) or mono.getchannel("A").tobytes() != alpha.tobytes():
        raise ValueError(f"Unexpected foreground or monochrome alpha at {density}")

    # Check every covered pixel center, including the faintest edge samples.
    center = (side - 1) / 2
    radius = max(
        hypot(i % side - center, i // side - center)
        for i, a in enumerate(alpha.tobytes()) if a
    ) / scale
    if radius > SAFE_DIAMETER / 2:
        raise ValueError(f"{density} extends outside the safe circle")

    inset = round((LAYER - VIEWPORT) / 2 * scale)
    bounds = (inset, inset, side - inset, side - inset)
    viewport = color.crop(bounds)
    shapes = {
        shape: composite(viewport, background, shape)
        for shape in ("Circle", "Rounded square", "Squircle", "Teardrop")
    }
    # Resample the master directly again to avoid a second resize for legacy.
    small = foreground(source, round(48 * scale), VIEWPORT)
    legacy = save_png(folder / "ic_launcher.png", composite(small, background, "Circle"))
    print(
        f"{density}: {side}px, T {alpha.getbbox()}, "
        f"radius {radius:.3f}dp, legacy {legacy.width}px"
    )
    return color, mono.crop(bounds), shapes, legacy


def wallpaper(dark):
    colors = (
        ("#111835", "#172e59", "#244782", "#2c6796") if dark
        else ("#e0f5ff", "#bee3f8", "#adcff9", "#99bbef")
    )
    surface = Image.new("RGB", (1488, 620), colors[0])
    draw = ImageDraw.Draw(surface)
    for index, color in enumerate(colors[1:]):
        draw.ellipse((140 + index * 380, -280, 2500, 980), fill=color)
    return surface.resize((744, 310), Image.Resampling.LANCZOS)


def preview(source, background, color, mono, shapes, legacy):
    sheet = Image.new("RGB", (1640, 1900), "#eff3f8")
    draw = ImageDraw.Draw(sheet)
    ink, muted, blue = "#101f36", "#455b78", "#1056ce"
    title = ImageFont.truetype("DejaVuSans-Bold.ttf", 46)
    label = ImageFont.truetype("DejaVuSans-Bold.ttf", 23)
    detail = ImageFont.truetype("DejaVuSans.ttf", 20)

    def place(image, x, y, width):
        size = width, round(width * image.height / image.width)
        item = image.resize(size, Image.Resampling.LANCZOS)
        sheet.paste(item, (x - width // 2, y - size[1] // 2), item)

    def heading(x, y, text, right, note):
        draw.text((x, y), text, ink, label, anchor="ls")
        draw.text((right, y), note, muted, detail, anchor="rs")

    draw.text((64, 91), "Android launcher icon", ink, title, anchor="ls")
    draw.text((1576, 90), "TRIPPULSE    /    PHASE 2.2", blue, label, anchor="rs")
    for x, dark in ((64, False), (832, True)):
        heading(x, 162, "Dark wallpaper" if dark else "Light wallpaper", x + 744, "")
        sheet.paste(wallpaper(dark), (x, 186))
        tint, base = ("#bdece7", "#193f47") if dark else ("#17396c", "#d8e6ff")
        themed = Image.new("RGBA", mono.size, tint)
        themed.putalpha(mono.getchannel("A"))
        place(shapes["Circle"], x + 201, 321, 164)
        place(composite(themed, base, "Circle"), x + 543, 321, 164)
        for dx, name in ((201, "Full color"), (543, "Themed")):
            draw.text((x + dx, 448), name, "white" if dark else ink, label, anchor="ms")

    heading(64, 566, "Launcher masks", 1576, "72 dp viewport")
    draw.rectangle((64, 590, 1575, 902), fill="#dce6f6")
    for i, (name, icon) in enumerate(shapes.items()):
        x = 244 + 384 * i
        place(icon, x, 728, 212)
        draw.text((x, 878), name, ink, detail, anchor="ms")

    heading(64, 974, "Source and adaptive layers", 1576, "108 × 108 dp canvas")
    combined = composite(color, background)
    for i, (name, item) in enumerate((
        ("Approved T", source), ("Foreground", color),
        ("Background  /  #FFFFFF", None), ("Combined layers", combined),
    )):
        x = 64 + i * 384
        draw.rectangle((x, 998, x + 359, 1357), fill=background)
        if i == 1:
            for row in range(20):
                for col in range(row % 2, 20, 2):
                    a, b = x + 18 * col, 998 + 18 * row
                    draw.rectangle((a, b, a + 17, b + 17), fill="#e4eaf2")
        if item:
            place(item, x + 180, 1178, source.width if i == 0 else 360)
        draw.text((x + 180, 1396), name, ink, detail, anchor="ms")

    heading(64, 1467, "Adaptive safe zone", 808, "3 px per dp")
    heading(832, 1467, "Legacy launcher sizes", 1576, "Actual pixels")
    draw.rectangle((64, 1491, 807, 1835), fill="white")
    place(combined, 236, 1663, 324)
    draw.rectangle((74, 1501, 397, 1824), outline="#9aaac0", width=2)
    draw.rectangle((128, 1555, 343, 1770), outline=blue, width=2)
    draw.ellipse((137, 1564, 334, 1761), outline="#008373", width=2)
    for i, (color_key, text) in enumerate((
        ("#9aaac0", "108 dp layer"), (blue, "72 dp viewport"),
        ("#008373", "66 dp safe circle"),
    )):
        y = 1592 + i * 56
        draw.rectangle((441, y - 5, 465, y), fill=color_key)
        draw.text((481, y), text, ink, detail, anchor="ls")
    draw.text((441, 1777), "Optical offset   +4.5 dp down", muted, detail, anchor="ls")
    draw.rectangle((832, 1491, 1575, 1835), fill="#dce6f6")
    for x, item in zip((888, 980, 1096, 1248, 1448), legacy):
        place(item, x, 1640, item.width)
        draw.text((x, 1787), str(item.width), ink, detail, anchor="ms")
    save_png(PREVIEW, sheet)


def main():
    if sha256(SOURCE.read_bytes()).hexdigest() != SOURCE_SHA256:
        raise ValueError("Expected the approved Phase 2.1 TripPulse mark.")
    colors = ElementTree.parse(RES / "values/ic_launcher_background.xml")
    background = colors.findtext("color[@name='ic_launcher_background']")
    if background != "#FFFFFF":
        raise ValueError("The launcher background must be pure white.")
    with Image.open(SOURCE) as source:
        outputs = {
            name: generate(source, background, name, scale)
            for name, scale in DENSITIES.items()
        }
        color, mono, shapes, _ = outputs["xxxhdpi"]
        legacy = [icon for _, _, _, icon in outputs.values()]
        preview(source, background, color, mono, shapes, legacy)
    print(PREVIEW)


if __name__ == "__main__":
    main()
