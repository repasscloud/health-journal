# Health Journal Google Play assets

Use these files in **Play Console → Grow users → Store presence → Main store
listing**. The listing copy is in [listing.md](listing.md).

| Play Console field | File |
| --- | --- |
| App icon | [app-icon.png](app-icon.png) · 512 × 512 PNG |
| Feature graphic | [feature-graphic.png](feature-graphic.png) · 1024 × 500 PNG |
| Phone screenshots | [Today](phone/phone-01-today.png), [Medications](phone/phone-02-medications.png), [Pain map](phone/phone-03-pain-map.png), [Timeline](phone/phone-04-timeline.png) · 1080 × 1920 |
| Foldable screenshots | [Unfolded square](foldable/01-unfolded-square.png) · 1920 × 1920, [Unfolded 4:3](foldable/02-unfolded-four-three.png) · 1920 × 1440, [Folded outer portrait](foldable/03-folded-outer.png) · 1200 × 1920 |
| 7-inch tablet screenshots | [Today](tablet-7-inch/01-today.png), [Timeline](tablet-7-inch/02-timeline.png) · 1280 × 720 |
| 10-inch tablet screenshots | [Today](tablet-10-inch/01-today.png), [Timeline](tablet-10-inch/02-timeline.png) · 1920 × 1080 |
| Preview video | [health-journal-preview.mp4](health-journal-preview.mp4) · 1920 × 1080, 30 fps, 30 seconds, voiceover and music · captions [health-journal-preview.srt](health-journal-preview.srt) |

## Video

A 30-second YouTube presentation of the production Android build: a fresh
install starts with no account, then adds cetirizine from the catalogue, sets
a daily schedule, logs a dose, records lower back pain on the back body map,
records a blood pressure reading and shows the timeline. All entries are
fictional and were typed live; there is no demo or sample-data banner.
It has a Kokoro voiceover (captions in the SRT) over a Pixabay music bed
(`paulyudin-minimal-164833.mp3`, from swoovr-marketing's music folder).

Upload the MP4 to your YouTube channel as public or unlisted, allow embedding,
upload the SRT as English captions, and leave monetisation off. Paste the
individual video's YouTube URL into Play Console. The MP4 is local and has
not been uploaded. Source, footage and rebuild steps:
[tool/promo_video](../../tool/promo_video/README.md).

## Captures

The phone screenshots and feature graphic show the current production UI
with fictional records from a disposable Android capture build. The tablet
and foldable screenshots show the earlier review build and retain its
sample-data banner. Tablet captures use the 7-inch WSVGA
and Pixel Tablet Android emulator profiles. Foldable captures use the Pixel
9 Pro Fold profile in its open and closed postures. Emulator display sizes
were set before capture to match the requested Play Console ratios. Desktop
and Android XR assets are outside the scope of this listing.

## Screenshot alt text

| Capture | Suggested alt text |
| --- | --- |
| Today, phone | Today dashboard with buttons to log medication, symptoms and measurements, and an upcoming dose schedule. |
| Medications, phone | Searchable medication catalogue with an Add medication button and sample entries. |
| Pain map, phone | Symptom details for a sample shoulder and back ache, with a pain marker on the front body map. |
| Timeline, phone or tablet | Journal timeline with record-type filters and a sample blood pressure entry. |
| Unfolded square | Today dashboard on the inner foldable display, with the schedule and quick record actions. |
| Unfolded 4:3 | Searchable medication catalogue on the unfolded inner display. |
| Folded outer portrait | Sample symptom journal entry on the folded outer display. |
| Today, tablet | Wide Today layout with the schedule and recent activity beside the record-entry buttons. |

[Google Play preview asset requirements](https://support.google.com/googleplay/android-developer/answer/9866151)
