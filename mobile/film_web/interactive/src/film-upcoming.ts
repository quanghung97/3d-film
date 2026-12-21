import { bump } from "./store";
import { UpcomingEvents } from "./upcoming-events";
import { filmReadingSeconds, spokenFilmText } from "./film-manifest";

export const upcoming = new UpcomingEvents((message) => {
  if (window.AstaraFilmChannel) window.AstaraFilmChannel.postMessage(JSON.stringify(message));
  else if (message.type === "narration.playUpcoming") upcoming.receiveVoice(message.clipId as number, null);
}, bump);

upcoming.speechFor = (narrative, language) => {
  const text = spokenFilmText(narrative);
  return { text, duration: filmReadingSeconds(text, language) };
};
