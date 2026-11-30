import {
  AbsoluteFill,
  Easing,
  Img,
  interpolate,
  OffthreadVideo,
  Sequence,
  spring,
  staticFile,
  useCurrentFrame,
  useVideoConfig,
} from "remotion";

// Health Journal — YouTube / Google Play preview, 1920×1080 @ 30 fps.
// The phone footage is a real screen recording of the production Android build
// (fresh install, fictional entries typed live), captured on a disposable emulator.
//   take-main.mp4      onboarding → medication → schedule → dose → symptom → blood pressure
//   take-timeline.mp4  timeline after those entries

export const FPS = 30;

const INK = "#0a0a0a";
const PAPER = "#f5f5f2";
const MUTED = "#a3a3a3";
const GREEN = "#2f7a52"; // body-map marker green
const FONT = 'system-ui, -apple-system, "SF Pro Display", "Helvetica Neue", Roboto, sans-serif';

type Clip = { src: string; from: number; to: number; rate: number };
type Shot = { title: string; body: string; clips: Clip[] };

const main = "take-main.mp4";
const SHOTS: Shot[] = [
  {
    title: "No account.\nNo sign-up.",
    body: "Start fresh in one tap. Your journal lives on your phone.",
    clips: [{ src: main, from: 8.5, to: 16.5, rate: 3 }],
  },
  {
    title: "Add your\nmedications",
    body: "Search the built-in catalogue for the name and strength.",
    clips: [{ src: main, from: 29.0, to: 38.0, rate: 2.5 }],
  },
  {
    title: "Set a schedule.\nLog each dose.",
    body: "Record what you actually took, when you took it.",
    clips: [
      { src: main, from: 59.5, to: 74.0, rate: 5 },
      { src: main, from: 77.5, to: 86.0, rate: 3.4 },
    ],
  },
  {
    title: "Mark where\nit hurts",
    body: "Log symptoms with severity on front and back body maps.",
    clips: [
      { src: main, from: 105.0, to: 122.0, rate: 6 },
      { src: main, from: 136.0, to: 142.0, rate: 2.4 },
      { src: main, from: 146.5, to: 149.5, rate: 2.5 },
    ],
  },
  {
    title: "Track your\nreadings",
    body: "Blood pressure, heart rate, weight, glucose, sleep and more.",
    clips: [{ src: main, from: 166.0, to: 179.0, rate: 4.5 }],
  },
  {
    title: "Everything in\none timeline",
    body: "Doses, symptoms and measurements in the order they happened.",
    clips: [{ src: "take-timeline.mp4", from: 4.3, to: 13.4, rate: 2.6 }],
  },
];

const clipFrames = (c: Clip) => Math.round(((c.to - c.from) / c.rate) * FPS);
const shotFrames = (s: Shot) => s.clips.reduce((n, c) => n + clipFrames(c), 0);

export const INTRO_FRAMES = 66;
export const OUTRO_FRAMES = 105;
const SHOT_STARTS = SHOTS.reduce<number[]>((a, s, i) => [...a, i === 0 ? INTRO_FRAMES : a[i - 1] + shotFrames(SHOTS[i - 1])], []);
const OUTRO_START = SHOT_STARTS[SHOTS.length - 1] + shotFrames(SHOTS[SHOTS.length - 1]);
export const TOTAL_FRAMES = OUTRO_START + OUTRO_FRAMES;

// Voiceover cues, in frames on this timeline (scripts/srt.ts turns them into the SRT the voice is made from).
export type Cue = { from: number; to: number; text: string };
export const voiceover: Cue[] = [
  { from: 8, to: INTRO_FRAMES, text: "Meet Health Journal." },
  { from: SHOT_STARTS[0] + 4, to: SHOT_STARTS[1] - 2, text: "No account. No sign-up. Just start." },
  { from: SHOT_STARTS[1] + 4, to: SHOT_STARTS[2] - 2, text: "Add medications from the built-in catalogue," },
  { from: SHOT_STARTS[2] + 4, to: SHOT_STARTS[3] - 2, text: "set a schedule, and record each dose you take." },
  { from: SHOT_STARTS[3] + 4, to: SHOT_STARTS[4] - 2, text: "Log symptoms, and mark exactly where it hurts." },
  { from: SHOT_STARTS[4] + 4, to: SHOT_STARTS[5] - 2, text: "Track readings like blood pressure," },
  { from: SHOT_STARTS[5] + 4, to: OUTRO_START - 2, text: "and see it all in one timeline." },
  { from: OUTRO_START + 6, to: TOTAL_FRAMES - 8, text: "Private, encrypted and offline. Health Journal." },
];

const Backdrop = () => {
  const frame = useCurrentFrame();
  const drift = interpolate(frame, [0, TOTAL_FRAMES], [0, 60]);
  return (
    <AbsoluteFill style={{ background: INK }}>
      <AbsoluteFill
        style={{
          background: `radial-gradient(circle at ${72 + drift / 20}% ${40 + drift / 30}%, rgba(47,122,82,0.30), rgba(10,10,10,0) 55%)`,
        }}
      />
      <AbsoluteFill
        style={{
          background: "radial-gradient(circle at 8% 100%, rgba(255,255,255,0.05), rgba(10,10,10,0) 40%)",
        }}
      />
    </AbsoluteFill>
  );
};

const Phone = ({ shot }: { shot: Shot }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const enter = spring({ frame, fps, config: { damping: 200 }, durationInFrames: 14 });
  const H = 940;
  const W = Math.round((H * 1080) / 1920);
  let at = 0;
  return (
    <div
      style={{
        position: "absolute",
        right: 230,
        top: (1080 - H - 28) / 2,
        width: W + 28,
        height: H + 28,
        borderRadius: 64,
        background: "#1b1b1b",
        boxShadow: "0 40px 120px rgba(0,0,0,0.65), inset 0 0 0 2px #333",
        padding: 14,
        transform: `translateY(${(1 - enter) * 24}px)`,
      }}
    >
      <div style={{ width: W, height: H, borderRadius: 50, overflow: "hidden", background: PAPER, position: "relative" }}>
        {shot.clips.map((c, i) => {
          const start = at;
          at += clipFrames(c);
          return (
            <Sequence key={i} from={start} durationInFrames={clipFrames(c)} layout="none">
              <OffthreadVideo
                src={staticFile(c.src)}
                trimBefore={Math.round(c.from * FPS)}
                playbackRate={c.rate}
                muted
                style={{ position: "absolute", inset: 0, width: W, height: H, transform: "scale(1.016)" }}
              />
            </Sequence>
          );
        })}
      </div>
    </div>
  );
};

const Caption = ({ shot, index }: { shot: Shot; index: number }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const a = spring({ frame, fps, config: { damping: 200 }, durationInFrames: 16 });
  const b = spring({ frame: frame - 5, fps, config: { damping: 200 }, durationInFrames: 16 });
  return (
    <div style={{ position: "absolute", left: 150, top: 0, bottom: 0, width: 780, display: "flex", flexDirection: "column", justifyContent: "center", fontFamily: FONT }}>
      <div style={{ color: GREEN, fontSize: 26, fontWeight: 700, letterSpacing: 3, marginBottom: 26, opacity: a, filter: "brightness(1.5)" }}>
        {String(index + 1).padStart(2, "0")} / {String(SHOTS.length).padStart(2, "0")}
      </div>
      <div style={{ color: "white", fontSize: 92, lineHeight: 1.02, fontWeight: 800, letterSpacing: -2.5, whiteSpace: "pre-line", opacity: a, transform: `translateY(${(1 - a) * 30}px)` }}>
        {shot.title}
      </div>
      <div style={{ color: MUTED, fontSize: 36, lineHeight: 1.4, marginTop: 34, maxWidth: 640, opacity: b, transform: `translateY(${(1 - b) * 20}px)` }}>
        {shot.body}
      </div>
    </div>
  );
};

const Brand = ({ size = 1 }: { size?: number }) => (
  <div style={{ display: "flex", alignItems: "center", gap: 28 * size }}>
    <Img src={staticFile("hj-monogram.png")} style={{ width: 120 * size, height: 120 * size, borderRadius: 28 * size, boxShadow: "0 0 0 2px rgba(255,255,255,0.12)" }} />
    <div style={{ color: "white", fontFamily: FONT, fontSize: 88 * size, fontWeight: 800, letterSpacing: -2.5 * size }}>Health Journal</div>
  </div>
);

const Intro = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const s = spring({ frame, fps, config: { damping: 200 }, durationInFrames: 20 });
  const t = spring({ frame: frame - 10, fps, config: { damping: 200 }, durationInFrames: 20 });
  const out = interpolate(frame, [INTRO_FRAMES - 8, INTRO_FRAMES], [1, 0], { extrapolateLeft: "clamp", extrapolateRight: "clamp" });
  return (
    <AbsoluteFill style={{ alignItems: "center", justifyContent: "center", opacity: out }}>
      <div style={{ transform: `scale(${0.94 + s * 0.06})`, opacity: s }}>
        <Brand />
      </div>
      <div style={{ color: MUTED, fontFamily: FONT, fontSize: 40, marginTop: 36, opacity: t, transform: `translateY(${(1 - t) * 16}px)` }}>
        Your private health journal, on your phone.
      </div>
    </AbsoluteFill>
  );
};

const Outro = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const s = spring({ frame, fps, config: { damping: 200 }, durationInFrames: 20 });
  const items = ["Private", "Encrypted", "Offline"];
  return (
    <AbsoluteFill style={{ alignItems: "center", justifyContent: "center", fontFamily: FONT }}>
      <div style={{ opacity: s, transform: `scale(${0.95 + s * 0.05})` }}>
        <Brand />
      </div>
      <div style={{ display: "flex", gap: 22, marginTop: 52 }}>
        {items.map((label, i) => {
          const p = spring({ frame: frame - 10 - i * 6, fps, config: { damping: 200 }, durationInFrames: 16 });
          return (
            <div
              key={label}
              style={{ color: "white", fontSize: 34, fontWeight: 600, padding: "14px 34px", borderRadius: 999, border: `2px solid ${GREEN}`, background: "rgba(47,122,82,0.18)", opacity: p, transform: `translateY(${(1 - p) * 18}px)` }}
            >
              {label}
            </div>
          );
        })}
      </div>
      <div style={{ color: MUTED, fontSize: 32, marginTop: 44, opacity: spring({ frame: frame - 30, fps, config: { damping: 200 }, durationInFrames: 16 }) }}>
        Free. No accounts, ads or cloud sync.
      </div>
    </AbsoluteFill>
  );
};

export const HealthJournalPreview = () => {
  const frame = useCurrentFrame();
  const fadeOut = interpolate(frame, [TOTAL_FRAMES - 10, TOTAL_FRAMES], [1, 0], { extrapolateLeft: "clamp", easing: Easing.in(Easing.quad) });
  return (
    <AbsoluteFill style={{ background: INK }}>
      <AbsoluteFill style={{ opacity: fadeOut }}>
        <Backdrop />
        <Sequence durationInFrames={INTRO_FRAMES}>
          <Intro />
        </Sequence>
        {SHOTS.map((shot, i) => (
          <Sequence key={i} from={SHOT_STARTS[i]} durationInFrames={shotFrames(shot)}>
            <Caption shot={shot} index={i} />
            <Phone shot={shot} />
          </Sequence>
        ))}
        <Sequence from={OUTRO_START} durationInFrames={OUTRO_FRAMES}>
          <Outro />
        </Sequence>
      </AbsoluteFill>
    </AbsoluteFill>
  );
};
