#!/usr/bin/env python3
"""Google Play gates for an Android APK or AAB, run before every upload.

Checks, without network access or signing material:
  * every 64-bit native library has LOAD segments aligned to >= 16 KB
    (Google Play 16 KB page-size requirement for targetSdk 35+);
  * for an APK: targetSdkVersion >= MIN_TARGET_SDK (needs aapt2) and 16 KB
    zip alignment of uncompressed libraries (needs zipalign);
  * the bundled RxTerms catalogue matches assets/rxterms/release.json.
Gradle also refuses builds below MIN_TARGET_SDK (android/app/build.gradle.kts),
which covers AABs, whose binary manifest this script does not decode.
"""

import argparse
import os
import re
import shutil
import struct
import subprocess
import sys
from pathlib import Path
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
MIN_TARGET_SDK = 36
PAGE = 16 * 1024


def load_alignments(data: bytes) -> tuple[bool, list[int]]:
    if data[:4] != b"\x7fELF":
        raise ValueError("not an ELF file")
    is64 = data[4] == 2
    endian = "<" if data[5] == 1 else ">"
    if is64:
        (phoff,) = struct.unpack_from(endian + "Q", data, 0x20)
        phentsize, phnum = struct.unpack_from(endian + "HH", data, 0x36)
    else:
        (phoff,) = struct.unpack_from(endian + "I", data, 0x1C)
        phentsize, phnum = struct.unpack_from(endian + "HH", data, 0x2A)
    aligns = []
    for index in range(phnum):
        offset = phoff + index * phentsize
        (kind,) = struct.unpack_from(endian + "I", data, offset)
        if kind != 1:  # PT_LOAD
            continue
        if is64:
            (align,) = struct.unpack_from(endian + "Q", data, offset + 0x30)
        else:
            (align,) = struct.unpack_from(endian + "I", data, offset + 0x1C)
        aligns.append(align)
    return is64, aligns


def check_native_libraries(artifact: Path) -> list[str]:
    failures = []
    with ZipFile(artifact) as archive:
        libraries = [n for n in archive.namelist() if n.endswith(".so")]
        if not libraries:
            failures.append("no native libraries found")
        for name in libraries:
            is64, aligns = load_alignments(archive.read(name))
            if is64 and (not aligns or min(aligns) < PAGE):
                failures.append(f"{name}: LOAD alignment {sorted(set(aligns))} < 16 KB")
    return failures


def build_tool(name: str) -> str | None:
    found = shutil.which(name)
    if found:
        return found
    sdk = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
    properties = ROOT / "android/local.properties"
    if not sdk and properties.exists():
        match = re.search(r"^sdk\.dir=(.+)$", properties.read_text(), re.M)
        sdk = match.group(1).strip() if match else None
    if not sdk:
        return None
    tools = sorted(Path(sdk, "build-tools").glob("*/" + name))
    return str(tools[-1]) if tools else None


def check_apk(apk: Path) -> list[str]:
    failures = []
    aapt2 = build_tool("aapt2")
    zipalign = build_tool("zipalign")
    if aapt2 is None or zipalign is None:
        return ["aapt2 and zipalign are required to check an APK"]
    badging = subprocess.run(
        [aapt2, "dump", "badging", str(apk)], capture_output=True, text=True, check=True
    ).stdout
    match = re.search(r"targetSdkVersion:'(\d+)'", badging)
    if not match or int(match.group(1)) < MIN_TARGET_SDK:
        failures.append(f"targetSdkVersion below {MIN_TARGET_SDK}")
    aligned = subprocess.run(
        [zipalign, "-c", "-P", "16", "4", str(apk)], capture_output=True, text=True
    )
    if aligned.returncode != 0:
        failures.append("zip entries are not 16 KB aligned")
    return failures


def check_catalogue(artifact: Path) -> list[str]:
    result = subprocess.run(
        [sys.executable, str(ROOT / "tool/rxterms/catalogue.py"), "verify-artifact", str(artifact)],
        capture_output=True,
        text=True,
    )
    return [] if result.returncode == 0 else [result.stderr.strip() or "catalogue mismatch"]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("artifact", type=Path, help="APK or AAB")
    args = parser.parse_args()
    if args.artifact.suffix not in {".apk", ".aab"}:
        parser.error("artifact must be an .apk or .aab")
    failures = check_native_libraries(args.artifact) + check_catalogue(args.artifact)
    if args.artifact.suffix == ".apk":
        failures += check_apk(args.artifact)
    for failure in failures:
        print(f"FAIL {failure}", file=sys.stderr)
    if not failures:
        print(f"PASS {args.artifact.name}: 16 KB native alignment, catalogue"
              + (f", targetSdk >= {MIN_TARGET_SDK}, zip alignment" if args.artifact.suffix == ".apk" else ""))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
