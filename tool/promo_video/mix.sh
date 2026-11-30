#!/usr/bin/env bash
# Puts audio/voiceover.wav and the ducked music bed onto the silent render -> out/health-journal-preview.mp4
# (voiceover.wav comes from out/health-journal-preview.srt via swoovr-marketing's Kokoro voice.sh; see README.md)
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
MUSIC=audio/paulyudin-minimal-164833.mp3
ffmpeg -hide_banner -nostdin -loglevel error -y -i out/health-journal-preview-silent.mp4 -i audio/voiceover.wav -i "$MUSIC" -filter_complex "\
[1:a]aresample=48000,aformat=channel_layouts=stereo,apad=whole_dur=30.3,asplit=2[vo][sc];\
[2:a]atrim=0:30.3,asetpts=N/SR/TB,aresample=48000,aformat=channel_layouts=stereo,volume=-7dB,afade=t=in:d=0.6,afade=t=out:st=28.3:d=2[mus];\
[mus][sc]sidechaincompress=threshold=0.02:ratio=4:attack=30:release=400:makeup=1[duck];\
[vo][duck]amix=inputs=2:normalize=0:duration=first,volume=2.5dB[a]" \
  -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 192k -ar 48000 -movflags +faststart \
  -metadata comment="music: $(basename "$MUSIC") (Pixabay)" out/health-journal-preview.mp4
echo "Done: $(pwd)/out/health-journal-preview.mp4"
