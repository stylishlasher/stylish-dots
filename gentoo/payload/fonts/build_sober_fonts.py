#!/usr/bin/env python3
"""Add Cyrillic glyphs to Sober's bundled Builder Sans fonts.

Sober runs the Android build of Roblox.  Roblox's UI font (Builder Sans) has
no Cyrillic glyphs, and Sober's text-input fields do not use the normal font
fallback, so Russian text is shown as "?" while typing.  This script merges
the Cyrillic glyphs from the Roboto font shipped in the same Roblox APK into
Builder Sans and writes the result to Sober's ``asset_overlay`` directory.

Only the local Roblox installation is modified; no font files are shipped by
stylish-dots.  The output files keep the original ``.otf`` names because that
is what Roblox's font manifests reference, even though the merged fonts use
TrueType outlines.
"""

from __future__ import annotations

import argparse
import io
import sys
import tempfile
import zipfile
from pathlib import Path

try:
    from fontTools import subset
    from fontTools.fontBuilder import FontBuilder
    from fontTools.merge import Merger
    from fontTools.pens.cu2quPen import Cu2QuPen
    from fontTools.pens.ttGlyphPen import TTGlyphPen
    from fontTools.ttLib import TTFont
    from fontTools.ttLib.scaleUpem import scale_upem
except ImportError:  # pragma: no cover - handled by the shell action
    sys.exit(
        "fontTools не найден. Установи dev-python/fonttools "
        "(gentoo_multitool.sh --fonts сделает это автоматически)."
    )


APK_FONTS = "assets/content/fonts/"
CYRILLIC_RANGES = ((0x0400, 0x052F), (0x2116, 0x2116))
WEIGHTS = (
    ("BuilderSans-Regular.otf", "Roboto-Regular.ttf"),
    ("BuilderSans-Medium.otf", "Roboto-Regular.ttf"),
    ("BuilderSans-Bold.otf", "Roboto-Bold.ttf"),
    ("BuilderSans-ExtraBold.otf", "Roboto-Bold.ttf"),
)


def log(message: str) -> None:
    print(f"[fonts] {message}")


def otf_to_ttf(font: TTFont, max_err: float = 1.0) -> TTFont:
    """Convert a CFF-flavoured OpenType font to TrueType outlines."""
    glyph_order = font.getGlyphOrder()
    glyph_set = font.getGlyphSet()
    glyf = {}

    for name in glyph_order:
        pen = TTGlyphPen(glyph_set)
        glyph_set[name].draw(Cu2QuPen(pen, max_err, reverse_direction=True))
        glyf[name] = pen.glyph()

    hhea = font["hhea"]
    fb = FontBuilder(font["head"].unitsPerEm, isTTF=True)
    fb.setupGlyphOrder(glyph_order)
    fb.setupCharacterMap(font.getBestCmap())
    fb.setupGlyf(glyf)
    fb.setupHorizontalMetrics({name: font["hmtx"][name] for name in glyph_order})
    fb.setupHorizontalHeader(
        ascent=hhea.ascent,
        descent=hhea.descent,
        lineGap=hhea.lineGap,
        advanceWidthMax=hhea.advanceWidthMax,
        minLeftSideBearing=hhea.minLeftSideBearing,
        minRightSideBearing=hhea.minRightSideBearing,
        xMaxExtent=hhea.xMaxExtent,
        caretSlopeRise=hhea.caretSlopeRise,
        caretSlopeRun=hhea.caretSlopeRun,
        caretOffset=hhea.caretOffset,
        reserved0=hhea.reserved0,
        reserved1=hhea.reserved1,
        reserved2=hhea.reserved2,
        reserved3=hhea.reserved3,
        metricDataFormat=hhea.metricDataFormat,
    )
    fb.setupPost()
    fb.font["head"].macStyle = font["head"].macStyle
    fb.font["name"] = font["name"]
    fb.font["OS/2"] = font["OS/2"]
    return fb.font


def cyrillic_subset(font_bytes: bytes, upem: int) -> TTFont:
    """Return a Roboto font containing only Cyrillic and №, scaled to *upem*."""
    font = TTFont(io.BytesIO(font_bytes))
    options = subset.Options()
    options.layout_features = ["*"]
    options.name_IDs = ["*"]
    options.notdef_outline = True
    subsetter = subset.Subsetter(options=options)
    subsetter.populate(
        unicodes=(
            codepoint
            for start, end in CYRILLIC_RANGES
            for codepoint in range(start, end + 1)
        )
    )
    subsetter.subset(font)
    if font["head"].unitsPerEm != upem:
        scale_upem(font, upem)
    return font


def find_apk(sober_data: Path) -> Path:
    preferred = sober_data / "packages" / "x86_64" / "com.roblox.client" / "base.apk"
    if preferred.is_file():
        return preferred
    matches = sorted(sober_data.glob("packages/**/com.roblox.client/base.apk"))
    if not matches:
        raise FileNotFoundError(
            f"Не найден base.apk Roblox в {sober_data}/packages. "
            "Запусти Sober хотя бы один раз."
        )
    return matches[0]


def read_apk_asset(apk: Path, name: str) -> bytes:
    with zipfile.ZipFile(apk) as archive:
        try:
            return archive.read(APK_FONTS + name)
        except KeyError as exc:
            raise FileNotFoundError(f"В APK нет {APK_FONTS}{name}") from exc


def build_one(builder_bytes: bytes, roboto_bytes: bytes, out_path: Path) -> None:
    builder = TTFont(io.BytesIO(builder_bytes))
    upem = builder["head"].unitsPerEm
    roboto = cyrillic_subset(roboto_bytes, upem)
    builder_ttf = otf_to_ttf(builder)

    with tempfile.TemporaryDirectory(prefix="sober-fonts-") as tmp:
        builder_path = Path(tmp) / "builder.ttf"
        roboto_path = Path(tmp) / "roboto-cyrillic.ttf"
        builder_ttf.save(builder_path)
        roboto.save(roboto_path)
        merged = Merger().merge([str(builder_path), str(roboto_path)])

    # Keep the family used by Roblox's font manifests, but restore the
    # original family/style names from Builder Sans.
    original_family = builder["name"].getDebugName(1) or "Builder Sans"
    merged["name"].setName(original_family, 1, 3, 1, 0x409)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    merged.save(out_path)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--sober-data",
        type=Path,
        default=Path.home() / ".var/app/org.vinegarhq.Sober/data/sober",
        help="Sober data directory (default: %(default)s)",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=None,
        help="Output directory (default: <sober-data>/asset_overlay/content/fonts)",
    )
    args = parser.parse_args()

    sober_data = args.sober_data.expanduser()
    output = args.output or (
        sober_data / "asset_overlay" / "content" / "fonts"
    )
    try:
        apk = find_apk(sober_data)
        log(f"APK: {apk}")
        for builder_name, roboto_name in WEIGHTS:
            builder_bytes = read_apk_asset(apk, builder_name)
            roboto_bytes = read_apk_asset(apk, roboto_name)
            out_path = output / builder_name
            build_one(builder_bytes, roboto_bytes, out_path)
            log(f"готово: {out_path}")
    except (OSError, ValueError, zipfile.BadZipFile) as exc:
        print(f"[fonts] ошибка: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
