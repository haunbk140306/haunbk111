"""Replace only the opening scream and objective-marker script in the verified PCK."""
from pathlib import Path
import hashlib
import struct


def patch_pack(root):
    pack_path = root / 'conan/play.pck'
    original = pack_path.read_bytes()
    expected = '4dbff7e7ab3fa82aa544d50e0e5bc2001a2cded5707cd19fdf030dcaebe40472'
    assert hashlib.sha256(original).hexdigest() == expected, 'Unexpected base game'
    magic, version, major, minor, patch, flags = struct.unpack_from('<6I', original)
    assert (magic, version, flags) == (0x43504447, 4, 2), 'Unsupported pack format'
    base, directory = struct.unpack_from('<QQ', original, 24)
    count = struct.unpack_from('<I', original, directory)[0]
    cursor = directory + 4
    files = {}
    for _ in range(count):
        length = struct.unpack_from('<I', original, cursor)[0]
        cursor += 4
        path = original[cursor:cursor + length].rstrip(b'\0').decode('utf-8')
        cursor += length
        offset, size, digest, file_flags = struct.unpack_from('<QQ16sI', original, cursor)
        cursor += 36
        assert file_flags == 0, 'Encrypted or unsupported resource'
        data = original[base + offset:base + offset + size]
        assert hashlib.md5(data).digest() == digest, path
        files[path] = data
    for script in ['main', 'case_data', 'actor', 'sound']:
        files.pop('scripts/' + script + '.gd.remap')
        files.pop('scripts/' + script + '.gdc')
        files['scripts/' + script + '.gd'] = (root / 'conan/patches' / (script + '.gd')).read_bytes()
    sample = '.godot/imported/scream.wav-9fcd19934a453f87d095f2a7145eb276.sample'
    assert sample in files
    files[sample] = (root / 'conan/patches/scream.sample').read_bytes()
    siren = '.godot/imported/siren.wav-561b954d08b3d0c2c07df59e718b1a09.sample'
    assert siren in files
    files[siren] = (root / 'conan/patches/siren.sample').read_bytes()
    files['assets/ayumi.webp'] = (root / 'conan/patches/ayumi.webp').read_bytes()
    files['assets/town.webp'] = (root / 'conan/patches/town.webp').read_bytes()
    files['assets/yusaku.webp'] = (root / 'conan/patches/yusaku.webp').read_bytes()
    for clip in sorted((root / 'conan/patches/narration').glob('*.mp3')):
        files['assets/narration/' + clip.name] = clip.read_bytes()
    output = bytearray(original[:base])
    entries = []
    for path, data in sorted(files.items()):
        output += b'\0' * (-len(output) % 16)
        offset = len(output) - base
        output += data
        entries.append((path, offset, len(data), hashlib.md5(data).digest()))
    output += b'\0' * (-len(output) % 16)
    struct.pack_into('<Q', output, 32, len(output))
    output += struct.pack('<I', len(entries))
    for path, offset, size, digest in entries:
        name = path.encode('utf-8')
        name += b'\0' * (-len(name) % 4)
        output += struct.pack('<I', len(name)) + name
        output += struct.pack('<QQ16sI', offset, size, digest, 0)
    pack_path.write_bytes(output)
    print('Patched scream and minimap:', len(output), 'bytes')


if __name__ == '__main__':
    patch_pack(Path(__file__).resolve().parents[1])
