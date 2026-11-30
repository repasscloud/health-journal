# Health Journal preview video

Builds `docs/google-play-assets/health-journal-preview.mp4`: a 30-second,
1920 × 1080 YouTube/Google Play presentation with voiceover and music.
Remotion 4 (same setup as swoovr-marketing's `video/`).

| Path | What |
| --- | --- |
| `public/take-main.mp4` | Screen recording: fresh install → add medication → schedule → dose → symptom → blood pressure |
| `public/take-timeline.mp4` | Screen recording: timeline after those entries |
| `src/HealthJournalPreview.tsx` | Shots (source in/out times and speed), captions, voiceover cues |
| `audio/voiceover.wav` | Kokoro voice (`af_heart`), spoken from the SRT at its cue times |
| `audio/paulyudin-minimal-164833.mp3` | Music bed (Pixabay, copied from swoovr-marketing) |
| `mix.sh` | Puts voice + ducked music on the silent render |

## Footage

The recordings are the **production** flavour (`lib/main.dart`, profile
mode), not the review/demo build, on a disposable `HJ_Promo_Video_20261130`
emulator (Pixel 6, display set to 1080 × 1920 @ 420 dpi, clock 8:12 AM,
SystemUI demo status bar, *Show taps* on). Entries are fictional and typed live
by an adb/uiautomator script.

Production sets `FLAG_SECURE`, which blanks captures. The capture APK was built
with the `window.addFlags(...FLAG_SECURE)` line in `MainActivity.kt` commented
out, and the file was restored straight after the build. Never ship that APK.

## Rebuild

```sh
npm install
npx remotion studio                       # preview
npx esbuild scripts/srt.ts --bundle --platform=node --format=esm --outfile=node_modules/.cache/srt.mjs \
  && node node_modules/.cache/srt.mjs     # out/health-journal-preview.srt from the cues
npx remotion render HealthJournalPreview out/health-journal-preview-silent.mp4
./mix.sh                                  # out/health-journal-preview.mp4
cp out/health-journal-preview.mp4 out/health-journal-preview.srt ../../docs/google-play-assets/
```

If you change cue text or timing, re-voice first: copy the SRT to
`out/health-journal-preview-silent.srt` and run
`../../../swoovr-marketing/video/voice.sh out/health-journal-preview-silent.mp4 --no-video`,
then copy its speech into `audio/voiceover.wav`. (Its own music mix hung in
the ffmpeg `alimiter` step here, which is why `mix.sh` does the mix.)
