#!/usr/bin/env python3
"""Draws keyboard maps of the shortcuts in init.lua as SVG files in docs/.

Run after changing init.lua:  python3 tools/keyboard.py
"""
import html
import pathlib
import re
from urllib.parse import urlparse

ROOT = pathlib.Path(__file__).resolve().parent.parent
INIT = ROOT / "init.lua"
OUT = ROOT / "docs"

# Modifier layers, in README order: (file name, Hammerspoon modifiers, Mac keys, Windows keys, note)
# A key is (symbol, name) or (symbol, name, "optional").
CMD, OPT, SHIFT, CAPS = ("⌘", "command"), ("⌥", "option"), ("⇧", "shift"), ("⇪", "caps lock")
W_ALT, W_SHIFT, W_CTRL, W_CAPS = ("", "Alt"), ("⇧", "Shift"), ("", "Ctrl"), ("⇪", "Caps Lock")
LAYERS = [
    ("option", {"alt"}, [OPT], [W_ALT], ""),
    ("cmd-shift", {"cmd", "shift"}, [CMD, SHIFT], [W_ALT, W_SHIFT], "letters"),
    ("option-shift", {"alt", "shift"}, [OPT, SHIFT], [W_ALT, W_SHIFT], "numbers"),
    ("capslock", {"ctrl", "alt", "shift"}, [CAPS, OPT + ("optional",)], [W_CAPS, W_ALT + ("optional",)],
     "dashed = optional"),
    ("capslock-cmd", {"cmd", "ctrl", "alt", "shift"}, [CAPS, CMD], [W_CTRL, W_ALT], ""),
]

ROWS = [("1234567890", 0.0), ("qwertyuiop", 0.5), ("asdfghjkl", 0.75), ("zxcvbnm", 1.25)]
KEY_W, KEY_H, GAP, PAD, TITLE_H = 70, 62, 6, 14, 66

ENTRY = re.compile(
    r'\{\{([^}]*)\},\s*"(\w)",\s*"([^"]+)"'      # modifiers, key, url
    r'(?:,\s*(?:"[^"]*"|nil))?'                  # optional suffix
    r'(?:,\s*"([^"]+)")?\s*\},?[ \t]*(--[^\n]*)?'  # optional double-tap url, comment
)
SKIP = {"address", "account", "token", "t", "en", "app", "lp", "#", "~", "explorer",
        "pair-explorer", "recent"}


def label(url):
    """Short two-line name for a URL, e.g. ('gmgn', 'eth') or ('photon-sol', 'tinyastro')."""
    u = urlparse(url.replace("#/", "/"))
    parts = [p for p in u.hostname.split(".") if p != "www"]
    if len(parts) > 2:
        return parts[0], parts[-2]
    path = [p for p in u.path.split("/") if p and p not in SKIP]
    return parts[0], (path[0] if path else "")


def load():
    text = INIT.read_text()
    table = text[text.index("local shortcuts = {"):text.index("-- Function to open URL")]
    keys = {}
    for mods, key, url, double, comment in ENTRY.findall(table):
        modset = frozenset(re.findall(r'"(\w+)"', mods))
        keys[(modset, key)] = (url, double, "only" in (comment or "").lower())
    return keys


def text_el(x, y, s, size, weight="normal", fill="#1f2937"):
    return (f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size:.1f}" font-weight="{weight}" '
            f'fill="{fill}" text-anchor="middle">{html.escape(s)}</text>')


def fit(s, base):
    return min(base, (KEY_W - 8) / (0.58 * max(len(s), 1)))


def keycap(x, y, cap):
    """Draws one modifier keycap; returns (svg, width)."""
    sym, name = cap[0], cap[1]
    optional = len(cap) > 2
    w = max(48, int(14 + 6.6 * len(name)))
    dash = ' stroke-dasharray="4 3"' if optional else ""
    parts = [f'<rect x="{x}" y="{y}" width="{w}" height="44" rx="7" fill="#ffffff" stroke="#6b7280" '
             f'stroke-width="1.3"{dash}/>',
             f'<rect x="{x + 2}" y="{y + 38}" width="{w - 4}" height="4" rx="2" fill="#e5e7eb"/>']
    if sym:
        parts.append(text_el(x + w / 2, y + 21, sym, 17, "600", "#111827"))
        parts.append(text_el(x + w / 2, y + 34, name, 9.5, fill="#4b5563"))
    else:
        parts.append(text_el(x + w / 2, y + 27, name, 14, "600", "#111827"))
    return "".join(parts), w


def keycaps(x, y, label, caps):
    """Platform label followed by keycaps joined with '+'; returns (svg, end x)."""
    out = [f'<rect x="{x}" y="{y + 12}" width="68" height="20" rx="10" fill="#111827"/>',
           text_el(x + 34, y + 26, label, 11, "600", "#ffffff")]
    x += 78
    for i, cap in enumerate(caps):
        if i:
            out.append(text_el(x + 7, y + 28, "+", 15, "600", "#6b7280"))
            x += 14
        svg, w = keycap(x, y, cap)
        out.append(svg)
        x += w + 2
    return "".join(out), x


def draw(mods, mac_caps, win_caps, note, keys):
    width = int(PAD * 2 + max(ind * KEY_W + len(r) * (KEY_W + GAP) - GAP for r, ind in ROWS))
    height = PAD * 2 + TITLE_H + 4 * KEY_H + 3 * GAP
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
           f'viewBox="0 0 {width} {height}" font-family="-apple-system, Segoe UI, Helvetica, Arial, sans-serif">',
           f'<rect width="{width}" height="{height}" rx="12" fill="#ffffff" stroke="#d1d5db"/>']
    svg, x = keycaps(PAD, PAD, "Mac", mac_caps)
    out.append(svg)
    svg, x = keycaps(x + 30, PAD, "Windows", win_caps)
    out.append(svg)
    if note:
        out.append(f'<text x="{width - PAD}" y="{PAD + 27}" font-size="12" fill="#6b7280" '
                   f'text-anchor="end" font-style="italic">{html.escape(note)}</text>')
    for r, (row, indent) in enumerate(ROWS):
        y = PAD + TITLE_H + r * (KEY_H + GAP)
        for c, k in enumerate(row):
            x = PAD + indent * KEY_W + c * (KEY_W + GAP)
            hit = keys.get((frozenset(mods), k))
            if not hit:
                out.append(f'<rect x="{x}" y="{y}" width="{KEY_W}" height="{KEY_H}" rx="7" fill="#f3f4f6" stroke="#e5e7eb"/>')
                out.append(text_el(x + KEY_W / 2, y + KEY_H / 2 + 5, k.upper(), 14, fill="#9ca3af"))
                continue
            url, double, mac_only = hit
            fill, stroke = ("#fef3c7", "#d97706") if mac_only else ("#dbeafe", "#2563eb")
            dash = ' stroke-dasharray="5 3"' if mac_only else ""
            out.append(f'<rect x="{x}" y="{y}" width="{KEY_W}" height="{KEY_H}" rx="7" fill="{fill}" '
                       f'stroke="{stroke}" stroke-width="1.5"{dash}/>')
            out.append(f'<text x="{x + 7}" y="{y + 15}" font-size="12" font-weight="700" fill="{stroke}">{k.upper()}</text>')
            l1, l2 = label(url)
            cx = x + KEY_W / 2
            if double:
                one = "1× " + l1
                two = "2× " + label(double)[0]
                out.append(text_el(cx, y + 36, one, fit(one, 10), "600"))
                out.append(text_el(cx, y + 51, two, fit(two, 10), fill="#7c3aed"))
            else:
                out.append(text_el(cx, y + 36, l1, fit(l1, 11), "600"))
                if l2:
                    out.append(text_el(cx, y + 50, l2, fit(l2, 10), fill="#4b5563"))
    out.append("</svg>")
    return "\n".join(out) + "\n"


def main():
    keys = load()
    OUT.mkdir(exist_ok=True)
    used = 0
    for name, mods, mac_caps, win_caps, note in LAYERS:
        (OUT / f"keys-{name}.svg").write_text(draw(mods, mac_caps, win_caps, note, keys))
        used += sum(1 for (m, _) in keys if m == frozenset(mods))
    missing = len(keys) - used
    print(f"{len(keys)} shortcuts drawn in {len(LAYERS)} layers -> {OUT}")
    if missing:
        print(f"warning: {missing} shortcut(s) use a modifier combination with no layer in LAYERS")


if __name__ == "__main__":
    main()
