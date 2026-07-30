"""Convert the stable Windows DrinkQuotes.java arrays to Godot JSON.

The source file is read-only. The generated JSON lives only in the Godot port.
"""

from __future__ import annotations

import json
import re
from pathlib import Path


PROJECT = Path(__file__).resolve().parents[1]
SOURCE = PROJECT.parent / "DrinkQuotes.java"
OUTPUT = PROJECT / "data" / "drink_quotes.json"
POOLS = ("WINE", "SPIRIT_WINE", "BENCH_VODKA", "MOONSHINE", "SALICYLIC_SPIRIT")


def java_string(value: str) -> str:
    return (
        value.replace(r"\"", '"')
        .replace(r"\\", "\\")
        .replace(r"\n", "\n")
        .replace(r"\t", "\t")
    )


def main() -> None:
    source = SOURCE.read_text(encoding="utf-8")
    result: dict[str, list[dict[str, str]]] = {}
    pair_pattern = re.compile(
        r'\{\s*"((?:\\.|[^"])*)"\s*,\s*"((?:\\.|[^"])*)"\s*\}',
        re.DOTALL,
    )
    for pool in POOLS:
        block_match = re.search(
            rf"static\s+final\s+String\[\]\[\]\s+{pool}\s*=\s*\{{(.*?)\n\s*\}};",
            source,
            re.DOTALL,
        )
        if block_match is None:
            raise RuntimeError(f"Missing quote pool: {pool}")
        result[pool] = [
            {"pl": java_string(pl), "en": java_string(en)}
            for pl, en in pair_pattern.findall(block_match.group(1))
        ]
        if not result[pool]:
            raise RuntimeError(f"Empty quote pool: {pool}")

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(
        json.dumps(result, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(
        "DRINK_QUOTES_OK:",
        ", ".join(f"{name}={len(entries)}" for name, entries in result.items()),
    )


if __name__ == "__main__":
    main()
