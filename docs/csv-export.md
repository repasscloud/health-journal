# CSV export columns

Settings → Reports and exports → Export CSV writes one UTF-8 file with a
byte-order mark (so Excel shows °C, µg and accented text correctly), CRLF
line endings and every cell quoted. A cell that starts with `=`, `+`, `-`,
`@`, a tab or a line break gets a leading `'` so spreadsheets treat it as
text rather than a formula.

Times are ISO 8601 in UTC (`2026-12-10T08:30:00.000Z`). Units are the stored
canonical units (kg, °C, mmol/L), whatever display units are chosen in
Settings. Revisions are exported as separate rows, so nothing is lost.

When reading the file in code, strip the byte-order mark (for example,
Python's `encoding="utf-8-sig"`).

| Column | Meaning |
|---|---|
| `record_type` | `medication`, `medication_revision`, `regimen`, `administration`, `administration_correction`, `legacy_administration`, `symptom`, `symptom_revision`, `pain_marker`, `pain_marker_revision`, `measurement` |
| `id` | Stable identifier of the row's record |
| `related_id` | Medication of a regimen; corrected entry, regimen or medication of a dose; symptom of a pain marker |
| `occurred_utc` | When it happened: medication start date (blank if not given), regimen effective start, dose time, symptom onset, measurement time |
| `recorded_utc` | When it was entered or last revised |
| `original_time_zone` | Doses: the device time zone when recorded (regimens: the zone policy) |
| `original_offset_minutes` | Doses: UTC offset in minutes when recorded |
| `label` | Medication name, symptom title, body region, or measurement kind |
| `status` | Medication `listed`/`archived`; regimen kind (`fixed`, `course`, `prn`); dose `taken`, `skipped`, `missed`, `unknown` (shown as "Unconfirmed" in the app); pain type; measurement source |
| `value` | Dose or regimen amount; measurement value (systolic for blood pressure) |
| `secondary_value` | Diastolic for blood pressure |
| `unit` | Unit of `value` |
| `map_version`, `map_view` | Body-map asset version and view of a pain marker |
| `normalized_x`, `normalized_y`, `normalized_radius` | Marker position and area, 0–1 of the map |
| `severity` | 0–10 |
| `notes` | Free text. Medication rows list labelled details, one per line: Strength, Form, Generic name, Brand, Reason, Prescribed by, Directions, Paused, Stopped, Added to journal, Notes |
