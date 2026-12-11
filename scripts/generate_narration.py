"""Generate the fictional Vietnamese case narration recorded in manifest.json.

Install edge-tts==7.4.2, then run this script from the repository.
Existing clips with the recorded SHA-256 are reused. Generation is not part of
publishing: the game plays committed MP3 files without a TTS service at runtime.
"""
import asyncio
import hashlib
import json
from pathlib import Path

import edge_tts

ROOT = Path(__file__).resolve().parents[1] / 'conan/patches/narration'


async def main():
    path = ROOT / 'manifest.json'
    manifest = json.loads(path.read_text(encoding='utf-8'))
    for track, text in manifest['tracks'].items():
        output = ROOT / (track + '.mp3')
        if output.exists() and hashlib.sha256(output.read_bytes()).hexdigest() == manifest['sha256'].get(track):
            continue
        await edge_tts.Communicate(text, manifest['voice'], rate=manifest['rate']).save(str(output))
        manifest['sha256'][track] = hashlib.sha256(output.read_bytes()).hexdigest()
        path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding='utf-8')


if __name__ == '__main__':
    asyncio.run(main())
