import struct
import sys
import tempfile
import unittest
from pathlib import Path
from zipfile import ZipFile

sys.path.insert(0, str(Path(__file__).resolve().parent))
import android_release_check as check  # noqa: E402


def elf64(*aligns: int) -> bytes:
    """A minimal little-endian ELF64 header with one PT_LOAD per alignment."""
    header = bytearray(64)
    header[:4] = b"\x7fELF"
    header[4], header[5] = 2, 1
    struct.pack_into("<Q", header, 0x20, 64)  # e_phoff
    struct.pack_into("<HH", header, 0x36, 56, len(aligns))
    program = bytearray()
    for align in aligns:
        entry = bytearray(56)
        struct.pack_into("<I", entry, 0, 1)  # PT_LOAD
        struct.pack_into("<Q", entry, 0x30, align)
        program += entry
    return bytes(header + program)


class NativeAlignmentTest(unittest.TestCase):
    def archive(self, name: str, data: bytes) -> Path:
        directory = Path(tempfile.mkdtemp())
        path = directory / "fictional.aab"
        with ZipFile(path, "w") as bundle:
            bundle.writestr(name, data)
        return path

    def test_reads_load_alignment(self):
        self.assertEqual(check.load_alignments(elf64(16384, 65536)), (True, [16384, 65536]))

    def test_4kb_aligned_64_bit_library_fails(self):
        failures = check.check_native_libraries(
            self.archive("base/lib/arm64-v8a/libfictional.so", elf64(4096))
        )
        self.assertEqual(len(failures), 1)
        self.assertIn("< 16 KB", failures[0])

    def test_16kb_aligned_library_passes(self):
        self.assertEqual(
            check.check_native_libraries(
                self.archive("base/lib/arm64-v8a/libfictional.so", elf64(16384))
            ),
            [],
        )

    def test_artifact_without_libraries_fails(self):
        self.assertEqual(
            check.check_native_libraries(self.archive("base/fictional.txt", b"x")),
            ["no native libraries found"],
        )

    def test_bundled_catalogue_is_read_from_an_app_bundle(self):
        catalogue = check.ROOT / "assets/rxterms/catalogue.sqlite"
        good = self.archive(
            "base/assets/flutter_assets/assets/rxterms/catalogue.sqlite",
            catalogue.read_bytes(),
        )
        self.assertEqual(check.check_catalogue(good), [])
        bad = self.archive(
            "base/assets/flutter_assets/assets/rxterms/catalogue.sqlite", b"stale"
        )
        self.assertEqual(len(check.check_catalogue(bad)), 1)


if __name__ == "__main__":
    unittest.main()
