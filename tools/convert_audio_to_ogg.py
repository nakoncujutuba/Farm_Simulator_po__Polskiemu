"""Convert project audio to OGG and optionally remove verified source files.

If a normalized OGG already exists next to a WAV, it is preferred so an
established in-game volume is not changed. Existing OGG files are validated
with ffprobe before a WAV/FLAC source may be removed.
"""

from __future__ import annotations

import argparse
import shutil
import subprocess
from pathlib import Path


PROJECT = Path(__file__).resolve().parents[1]
AUDIO_EXTENSIONS = {".wav", ".flac", ".mp3"}


def run(command: list[str]) -> None:
    subprocess.run(command, check=True)


def valid_ogg(path: Path, ffprobe: str) -> bool:
    if not path.is_file() or path.stat().st_size == 0:
        return False
    result = subprocess.run(
        [
            ffprobe,
            "-v",
            "error",
            "-select_streams",
            "a:0",
            "-show_entries",
            "stream=codec_name",
            "-of",
            "default=noprint_wrappers=1:nokey=1",
            str(path),
        ],
        check=False,
        capture_output=True,
        text=True,
    )
    return result.returncode == 0 and "vorbis" in result.stdout.lower()


def target_for(source: Path) -> Path:
    normalized = source.with_name(f"{source.stem}_normalized.ogg")
    if normalized.exists():
        return normalized
    return source.with_suffix(".ogg")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--delete-source", action="store_true")
    args = parser.parse_args()
    ffmpeg = shutil.which("ffmpeg")
    ffprobe = shutil.which("ffprobe")
    if ffmpeg is None or ffprobe is None:
        raise SystemExit("ffmpeg and ffprobe are required")

    sources = sorted(
        path
        for path in (PROJECT / "assets").rglob("*")
        if path.is_file() and path.suffix.lower() in AUDIO_EXTENSIONS
    )
    converted = 0
    reused = 0
    removed = 0
    for source in sources:
        target = target_for(source)
        if valid_ogg(target, ffprobe):
            reused += 1
        else:
            target.parent.mkdir(parents=True, exist_ok=True)
            run(
                [
                    ffmpeg,
                    "-hide_banner",
                    "-loglevel",
                    "error",
                    "-y",
                    "-i",
                    str(source),
                    "-vn",
                    "-c:a",
                    "libvorbis",
                    "-q:a",
                    "4",
                    str(target),
                ]
            )
            if not valid_ogg(target, ffprobe):
                raise RuntimeError(f"Invalid converted OGG: {target}")
            converted += 1
        if args.delete_source:
            source.unlink()
            import_sidecar = Path(f"{source}.import")
            if import_sidecar.exists():
                import_sidecar.unlink()
            removed += 1
        print(f"{source.relative_to(PROJECT)} -> {target.relative_to(PROJECT)}")

    print(
        "AUDIO_OGG_OK:"
        f" sources={len(sources)} converted={converted}"
        f" reused={reused} removed={removed}"
    )


if __name__ == "__main__":
    main()
