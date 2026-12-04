import { bump } from "./store";
import { UpcomingEvents } from "./upcoming-events";

export const upcoming = new UpcomingEvents((message) => {
  if (window.AstaraFilmChannel) window.AstaraFilmChannel.postMessage(JSON.stringify(message));
  else if (message.type === "narration.playUpcoming") upcoming.receiveVoice(message.clipId as number, null);
}, bump);
