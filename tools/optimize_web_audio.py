"""Zmniejsza radio do rozsądnego rozmiaru dla Web bez utraty oryginałów.

Pierwsze uruchomienie kopiuje źródłowe OGG do assets/audio/radio/source.
Folder source jest wykluczony z eksportu Godot. Pliki używane przez grę
pozostają pod tymi samymi ścieżkami i są kodowane jako Vorbis q2.
"""

from __future__ import annotations

import shutil
import subprocess
from pathlib import Path


PROJECT = Path(__file__).resolve().parents[1]
RADIO = PROJECT / "assets" / "audio" / "radio"
SOURCE = RADIO / "source"


def probe_codec(path: Path, ffprobe: str) -> str:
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
        check=True,
        capture_output=True,
        text=True,
    )
    return result.stdout.strip().lower()


def main() -> None:
    ffmpeg = shutil.which("ffmpeg")
    ffprobe = shutil.which("ffprobe")
    if ffmpeg is None or ffprobe is None:
        raise SystemExit("ffmpeg i ffprobe są wymagane")

    SOURCE.mkdir(parents=True, exist_ok=True)
    tracks = sorted(path for path in RADIO.glob("*.ogg") if path.is_file())
    before = 0
    after = 0
    for target in tracks:
        source = SOURCE / target.name
        if not source.exists():
            shutil.copy2(target, source)
        if probe_codec(source, ffprobe) != "vorbis":
            raise RuntimeError(f"Nieprawidłowe źródło OGG: {source}")

        temporary = target.with_name(f"{target.stem}.optimized.ogg")
        subprocess.run(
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
                "2",
                str(temporary),
            ],
            check=True,
        )
        if probe_codec(temporary, ffprobe) != "vorbis":
            raise RuntimeError(f"Nieprawidłowy wynik OGG: {temporary}")
        before += source.stat().st_size
        after += temporary.stat().st_size
        temporary.replace(target)
        print(
            f"{target.name}: "
            f"{source.stat().st_size / 1024 / 1024:.2f} MB -> "
            f"{target.stat().st_size / 1024 / 1024:.2f} MB"
        )

    print(
        "WEB_AUDIO_OK: "
        f"{before / 1024 / 1024:.2f} MB -> "
        f"{after / 1024 / 1024:.2f} MB"
    )


if __name__ == "__main__":
    main()
