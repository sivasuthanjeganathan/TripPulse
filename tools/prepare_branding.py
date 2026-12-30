"""Rebuild the four Flutter PNGs and the review sheet from the official RGB PNG."""

from hashlib import sha256
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont, ImageStat


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "logo/TripPulse Blue Gradient Wordmark.png"
SOURCE_SHA256 = "6800d879807e9378de58bd33431b37866cfadd56c3e73ab8919037e5c6713d48"
ASSETS = ROOT / "apps/mobile/assets/branding"
PREVIEW = ROOT / "docs/branding/trippulse_branding_preview.png"


def remove_matte(source):
    # Even the palest cyan has much less red than the near-white background.
    # Include faint coverage only directly beside the lettering. This leaves
    # the near-white texture and detached sharpening echoes off the matte.
    contrast = ImageChops.invert(source.getchannel("R"))
    solid = contrast.point(lambda c: 255 if c >= 32 else 0)
    cross = ImageFilter.Kernel((3, 3), (0, 1, 0, 1, 1, 1, 0, 1, 0), scale=1)
    support = ImageChops.darker(
        solid.filter(cross), contrast.point(lambda c: 255 if c >= 6 else 0)
    )
    box = support.getbbox()
    result = Image.new("RGBA", source.size)
    result.paste(source, mask=support)

    # Only the edge band needs unmatting. Estimate the local foreground
    # contrast from the closest interior sample, preserving light gradients.
    interior = solid.filter(ImageFilter.MinFilter(5))
    offsets = sorted(
        ((dx, dy) for dx in range(-5, 6) for dy in range(-5, 6)),
        key=lambda p: p[0] ** 2 + p[1] ** 2,
    )
    inside = interior.load()
    strength = contrast.load()
    pixels = result.load()
    edge = ImageChops.subtract(support, interior).crop(box)
    for index, covered in enumerate(edge.tobytes()):
        if not covered:
            continue
        y, x = divmod(index, edge.width)
        x += box[0]
        y += box[1]
        reference = next(
            strength[x + dx, y + dy] for dx, dy in offsets if inside[x + dx, y + dy]
        )
        rgb = pixels[x, y][:3]
        alpha = min(255, round(255 * (255 - min(rgb)) / reference))
        if alpha < 255:
            # Invert C = aF + (1 - a)white, so no white is baked into the edge.
            foreground = tuple(255 - round(255 * (255 - c) / alpha) for c in rgb)
            pixels[x, y] = (*foreground, alpha)
    return result.crop(box), box


def split_letters(wordmark):
    # Flood from the leftmost occupied column. Only the T reaches this column.
    mask = wordmark.getchannel("A").point(lambda a: 255 if a else 0)
    top = mask.crop((0, 0, 1, mask.height)).getbbox()[1]
    ImageDraw.floodfill(mask, (0, top), 128)
    mark_mask = mask.point(lambda v: 255 if v == 128 else 0)
    blank = Image.new("RGBA", wordmark.size)
    mark = Image.composite(wordmark, blank, mark_mask)
    remainder = Image.composite(blank, wordmark, mark_mask)
    return mark, remainder


def save_asset(name, image):
    path = ASSETS / f"trippulse_{name}.png"
    image.save(path, optimize=True)
    with Image.open(path) as decoded:
        if decoded.mode != image.mode or decoded.tobytes() != image.tobytes():
            raise ValueError(f"PNG did not round-trip: {path}")
        print(path.name, decoded.mode, decoded.size)
        return decoded.copy()


def check_colors(cropped, transparent):
    # Ignore removed background texture but require every retained pixel,
    # including partially transparent edges, to match the source over white.
    on_white = Image.new("RGB", cropped.size, "white")
    on_white.paste(transparent, mask=transparent)
    delta = ImageChops.difference(cropped, on_white)
    visible = transparent.getchannel("A").point(lambda a: 255 if a else 0)
    stats = ImageStat.Stat(delta, visible)
    if any(high for low, high in stats.extrema):
        raise ValueError("The visible artwork no longer matches the source over white.")
    print(f"Matched {stats.count[0]} foreground pixels over white.")


def make_preview(source, cropped, transparent, mark, rest, rebuilt):
    sheet = Image.new("RGB", (1640, 1890), "#eff3f8")
    draw = ImageDraw.Draw(sheet)
    ink, muted, dark = "#101f36", "#455b78", "#0d1525"
    title = ImageFont.truetype("DejaVuSans-Bold.ttf", 46)
    label = ImageFont.truetype("DejaVuSans-Bold.ttf", 23)
    detail = ImageFont.truetype("DejaVuSans.ttf", 20)

    def panel(x, y, w, h, caption, note="", color="white"):
        draw.text((x, y), caption, ink, label, anchor="ls")
        draw.text((x + w, y), note, muted, detail, anchor="rs")
        draw.rectangle((x, y + 20, x + w - 1, y + 19 + h), fill=color)
        return x + w // 2, y + 20 + h // 2

    def place(image, center, width):
        size = width, round(image.height * width / image.width)
        scaled = image.resize(size, Image.Resampling.LANCZOS)
        corner = center[0] - width // 2, center[1] - scaled.height // 2
        sheet.paste(scaled, corner, scaled if scaled.mode == "RGBA" else None)

    def dimensions(image):
        return f"{image.width} × {image.height} px"

    draw.text((64, 91), "Branding assets", ink, title, anchor="ls")
    draw.text((1576, 90), "TRIPPULSE    /    PHASE 2.1", "#1056ce", label, anchor="rs")
    place(source, panel(64, 160, 744, 419, "Original source", dimensions(source)), 744)
    crop_panel = panel(832, 160, 744, 172, "Cropped wordmark", dimensions(cropped))
    place(cropped, crop_panel, 650)
    place(rest, panel(832, 407, 744, 172, "Remaining letters", dimensions(rest)), 572)

    light_panel = panel(64, 660, 744, 230, "Transparent on white", "#FFFFFF")
    dark_panel = panel(832, 660, 744, 230, "Transparent on dark", dark.upper(), dark)
    place(transparent, light_panel, 648)
    place(transparent, dark_panel, 648)
    light_mark = panel(64, 976, 330, 334, "T on white", dimensions(mark))
    dark_mark = panel(418, 976, 330, 334, "T on dark", dimensions(mark), dark)
    place(mark, light_mark, mark.width)
    place(mark, dark_mark, mark.width)
    panel(772, 976, 804, 334, "Launcher size study", "Mark height in pixels")
    for x, height in zip((850, 970, 1106, 1274, 1460), (48, 72, 96, 144, 192)):
        place(mark, (x, 1140), round(mark.width * height / mark.height))
        draw.text((x, 1280), str(height), muted, detail, anchor="ms")

    note = f"{dimensions(rebuilt)}    /    0 differing pixels"
    center = panel(64, 1396, 1512, 410, "Reconstructed wordmark", note, "#e0eaff")
    place(rebuilt, center, rebuilt.width)
    PREVIEW.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(PREVIEW, optimize=True)


def main():
    if sha256(SOURCE.read_bytes()).hexdigest() != SOURCE_SHA256:
        raise ValueError("Source changed. Review the matte settings before regenerating.")
    with Image.open(SOURCE) as source:
        wordmark, box = remove_matte(source)
        print("Source crop (left, top, right, bottom):", box)
        cropped = save_asset("wordmark", source.crop(box))
        transparent = save_asset("wordmark_transparent", wordmark)
        check_colors(cropped, transparent)
        mark_layer, rest_layer = split_letters(transparent)
        mark_box, rest_box = mark_layer.getbbox(), rest_layer.getbbox()
        print("Cropped coordinates:", mark_box, rest_box)
        mark = save_asset("mark", mark_layer.crop(mark_box))
        rest = save_asset("wordmark_remainder", rest_layer.crop(rest_box))

        rebuilt = Image.new("RGBA", transparent.size)
        rebuilt.alpha_composite(mark, mark_box[:2])
        rebuilt.alpha_composite(rest, rest_box[:2])
        if rebuilt.tobytes() != transparent.tobytes():
            raise ValueError("Layer reconstruction differs from the transparent wordmark.")
        make_preview(source, cropped, transparent, mark, rest, rebuilt)
        print("Reconstruction matched every RGBA pixel.", PREVIEW)


if __name__ == "__main__":
    main()
