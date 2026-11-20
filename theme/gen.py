#!/usr/bin/env python3
"""mono — generate a pure-neutral grayscale theme for Alacritty, tmux, lazygit.

Palette, preview, and checks live here; emitters/ holds one module per app.
"""

from __future__ import annotations

import argparse
import sys
import tomllib
from pathlib import Path

import palette as P
from emitters import EMITTERS, OUTPUTS

try:  # Optional: only used to sanity-check the lazygit fragment.
    import yaml
except ImportError:  # pragma: no cover
    yaml = None

ROOT = Path(__file__).resolve().parent
RESET = "\x1b[0m"
ORDER = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]


# --------------------------------------------------------------------------
# Output helpers
# --------------------------------------------------------------------------

def _rgb(hex_color: str) -> tuple[int, int, int]:
    return P.hex_to_rgb(hex_color)


def _fg(hex_color: str) -> str:
    r, g, b = _rgb(hex_color)
    return f"\x1b[38;2;{r};{g};{b}m"


def _bg(hex_color: str) -> str:
    r, g, b = _rgb(hex_color)
    return f"\x1b[48;2;{r};{g};{b}m"


def print_report() -> None:
    print(f"{P.NAME} — slot table (background {P.tone('void')})\n")
    print(f"  {'band':8} {'slot':8} {'hex':8} {'L*':>4}  contrast")
    for row in P.slot_rows():
        print(
            f"  {row.band:8} {row.slot:8} {row.color:8} "
            f"{row.lstar:>4.0f}  {row.contrast:5.1f}:1"
        )

    ansi = [
        row for row in P.slot_rows() if row.band in ("normal", "bright")
    ]
    distinct = len({row.color for row in ansi})
    print(f"\n  {distinct} distinct colours across the 16 ANSI slots (alias by design)")

    dupes = P.duplicates()
    if dupes:
        for color, names in sorted(dupes.items()):
            print(f"    alias {color}: {', '.join(names)}")


def print_preview() -> None:
    t = P.tokens()
    print(f"\n{P.NAME} — preview (background {t['bg']})\n")
    rows = P.slot_rows()
    for band in ("normal", "bright", "dim"):
        print(band)
        for row in (r for r in rows if r.band == band):
            background = _bg(t["bg"])
            paint = _fg(row.color)
            print(
                f"  {row.slot:8} {background}{paint}████ The quick brown fox"
                f"{RESET}  {row.color}  {row.contrast:4.1f}:1"
            )
        print()

    sample = [
        ("# comments sit below every normal slot", t["comment"]),
        ("fn main() -> Result<(), Error> {", t["keyword"]),
        ('    let greeting = "hello, mono";', t["string"]),
        ('    println!("{greeting}");', t["function"]),
        ("    Ok(())", t["constant"]),
        ("}", t["text"]),
    ]
    print("code sample")
    for line, color in sample:
        print(f"  {_bg(t['bg'])}{_fg(color)}{line}{RESET}")

    print("\nANSI slots (apply out/alacritty/mono.toml to verify the mapping)")
    print("  normal  ", end="")
    for code, slot in zip(range(30, 38), ORDER):
        print(f"\x1b[{code}m{slot:<7}{RESET}", end="")
    print("\n  bright  ", end="")
    for code, slot in zip(range(90, 98), ORDER):
        print(f"\x1b[{code}m{slot:<7}{RESET}", end="")
    print(f"\n  dim     \x1b[2;37m{'dim text':<7}{RESET}")
    print()


def validate_artifact(target: str, text: str) -> list[str]:
    try:
        if target == "alacritty":
            tomllib.loads(text)
        elif target == "lazygit" and yaml is not None:
            yaml.safe_load(text)
    except Exception as exc:  # noqa: BLE001 - surface the parser error verbatim
        return [f"{target}: {exc}"]
    return []


# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------

def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        prog="gen.py",
        description="Generate the mono pure-neutral grayscale theme.",
    )
    parser.add_argument(
        "targets",
        nargs="*",
        choices=sorted(EMITTERS),
        help="emitters to run (default: all)",
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="print the slot table and checks, but write nothing",
    )
    parser.add_argument(
        "--preview",
        action="store_true",
        help="render a truecolor preview in the terminal",
    )
    parser.add_argument(
        "--out",
        default=str(ROOT / "out"),
        metavar="DIR",
        help="output directory (default: ./out)",
    )
    args = parser.parse_args(argv)

    errors = P.validate()
    if errors:
        print("checks failed:", file=sys.stderr)
        for error in errors:
            print(f"  - {error}", file=sys.stderr)
        return 1

    out_dir = Path(args.out).expanduser().resolve()
    targets = args.targets or sorted(EMITTERS)
    rendered: dict[str, str] = {}
    for target in targets:
        text = EMITTERS[target]()
        errors += validate_artifact(target, text)
        rendered[target] = text

    if errors:
        print("checks failed:", file=sys.stderr)
        for error in errors:
            print(f"  - {error}", file=sys.stderr)
        return 1

    if args.check:
        print_report()
        if args.preview:
            print_preview()
        print(f"checks passed ({len(targets)} emitters)")
        return 0

    for target, text in rendered.items():
        path = out_dir / OUTPUTS[target]
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")
        shown = (
            path.relative_to(out_dir.parent)
            if path.is_relative_to(out_dir.parent)
            else path
        )
        print(f"wrote {shown}")

    if args.preview:
        print_preview()

    print(f"checks passed ({len(targets)} emitters)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
