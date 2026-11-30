import { AbsoluteFill, Img, staticFile } from "remotion";

// YouTube thumbnail, 1280×720. Phone screens are frames from the real recordings
// (public/thumb-bodymap.png = take-main @ 140.2 s, public/thumb-timeline.png = take-timeline @ 12.8 s).

const FONT = 'system-ui, -apple-system, "SF Pro Display", "Helvetica Neue", Roboto, sans-serif';
const GREEN = "#2f7a52";

const Phone = ({ src, h, style }: { src: string; h: number; style: React.CSSProperties }) => {
  const w = Math.round((h * 1080) / 1920);
  return (
    <div
      style={{
        position: "absolute",
        width: w + 20,
        height: h + 20,
        padding: 10,
        borderRadius: 52,
        background: "#1b1b1b",
        boxShadow: "0 30px 90px rgba(0,0,0,0.7), inset 0 0 0 2px #333",
        ...style,
      }}
    >
      <div style={{ width: w, height: h, borderRadius: 42, overflow: "hidden", background: "#fafafa" }}>
        {/* scale trims the recording's 1px edge artefact */}
        <Img src={staticFile(src)} style={{ width: w, height: h, transform: "scale(1.02)" }} />
      </div>
    </div>
  );
};

export const Thumbnail = () => (
  <AbsoluteFill style={{ background: "#0a0a0a", fontFamily: FONT, overflow: "hidden" }}>
    <AbsoluteFill style={{ background: "radial-gradient(circle at 78% 45%, rgba(47,122,82,0.55), rgba(10,10,10,0) 58%)" }} />
    <Phone src="thumb-timeline.png" h={620} style={{ right: 250, top: 170, transform: "rotate(-8deg)", opacity: 0.9 }} />
    <Phone src="thumb-bodymap.png" h={700} style={{ right: 50, top: 40, transform: "rotate(5deg)" }} />
    <div style={{ position: "absolute", left: 64, top: 0, bottom: 0, width: 640, display: "flex", flexDirection: "column", justifyContent: "center" }}>
      <div style={{ display: "flex", alignItems: "center", gap: 18, marginBottom: 34 }}>
        <Img src={staticFile("hj-monogram.png")} style={{ width: 76, height: 76, borderRadius: 18, boxShadow: "0 0 0 2px rgba(255,255,255,0.18)" }} />
        <div style={{ color: "white", fontSize: 44, fontWeight: 800, letterSpacing: -1 }}>Health Journal</div>
      </div>
      <div style={{ color: "white", fontSize: 92, lineHeight: 1.0, fontWeight: 900, letterSpacing: -3.5 }}>
        Your health.
        <br />
        <span style={{ color: "#5fd497" }}>Your phone.</span>
      </div>
      <div
        style={{
          alignSelf: "flex-start",
          marginTop: 38,
          color: "white",
          fontSize: 34,
          fontWeight: 700,
          padding: "12px 28px",
          borderRadius: 999,
          border: `3px solid ${GREEN}`,
          background: "rgba(47,122,82,0.3)",
        }}
      >
        No account · No cloud · Free
      </div>
    </div>
  </AbsoluteFill>
);
