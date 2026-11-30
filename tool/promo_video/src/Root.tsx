import { Composition, Still } from "remotion";
import { Thumbnail } from "./Thumbnail";
import { FPS, HealthJournalPreview, TOTAL_FRAMES } from "./HealthJournalPreview";

export const Root = () => (
  <>
    <Composition
      id="HealthJournalPreview"
      component={HealthJournalPreview}
      durationInFrames={TOTAL_FRAMES}
      fps={FPS}
      width={1920}
      height={1080}
    />
    <Still id="Thumbnail" component={Thumbnail} width={1280} height={720} />
  </>
);
