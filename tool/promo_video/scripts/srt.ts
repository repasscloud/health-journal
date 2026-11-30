// Writes out/health-journal-preview.srt from the voiceover cues, so the voice always matches the timeline.
import { writeFileSync, mkdirSync } from "node:fs";
import { FPS, voiceover } from "../src/HealthJournalPreview";
const ts = (f: number) => {
  const ms = Math.round((f / FPS) * 1000);
  const p = (n: number, w = 2) => String(n).padStart(w, "0");
  return `${p(Math.floor(ms / 3600000))}:${p(Math.floor(ms / 60000) % 60)}:${p(Math.floor(ms / 1000) % 60)},${p(ms % 1000, 3)}`;
};
mkdirSync("out", { recursive: true });
writeFileSync("out/health-journal-preview.srt", voiceover.map((c, i) => `${i + 1}\n${ts(c.from)} --> ${ts(c.to)}\n${c.text}\n`).join("\n"));
